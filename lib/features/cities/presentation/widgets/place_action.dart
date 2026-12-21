import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:rain/core/utils/debug_log.dart';
import 'package:rain/core/utils/place_form_helpers.dart';
import 'package:rain/core/widgets/place_form_fields.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/features/cities/application/cities_notifier.dart';
import 'package:rain/i18n/tr.dart';
import 'package:rain/core/widgets/confirmation_dialog.dart';
import 'package:rain/core/utils/navigation_helper.dart';
import 'package:rain/core/utils/show_snack_bar.dart';
import 'package:rain/features/cities/presentation/widgets/place_action_editing_controller.dart';
import 'package:rain/features/cities/presentation/widgets/place_action_chrome.dart';
import 'package:rain/features/cities/presentation/widgets/place_action_form_sections.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/domain/entities/entities.dart';

/// Bottom sheet for creating or editing a saved city card.
class PlaceAction extends ConsumerStatefulWidget {
  const PlaceAction({
    super.key,
    this.latitude,
    this.longitude,
    required this.edit,
    this.card,
  });

  /// Edit sheet for a saved card that is already known to exist.
  const PlaceAction.edit({super.key, required SavedPlace this.card})
    : edit = true,
      latitude = null,
      longitude = null;

  final String? latitude;
  final String? longitude;
  final bool edit;
  final SavedPlace? card;

  @override
  ConsumerState<PlaceAction> createState() => _PlaceActionState();
}

/// State for [PlaceAction], managing form fields, validation, and save flow.
class _PlaceActionState extends ConsumerState<PlaceAction>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _focusNode = FocusNode();

  bool _isSaving = false;

  static const kTextFieldElevation = 0.0;

  late final TextEditingController _searchController;
  late final TextEditingController _latController;
  late final TextEditingController _lonController;
  late final TextEditingController _cityController;
  late final TextEditingController _districtController;

  late final AnimationController _animationController;
  late final CurvedAnimation _fadeAnimation;
  late final CurvedAnimation _slideCurve;
  late final Animation<Offset> _slideAnimation;

  late final PlaceActionEditingController _editingController;

  /// Initializes controllers, edit mode, animations, and editing state.
  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _initializeEditMode();
    _initAnimations();
    _setupEditingController();
  }

  /// Creates text editing controllers with optional initial coordinates.
  void _initializeControllers() {
    _searchController = TextEditingController();
    _latController = TextEditingController(text: widget.latitude);
    _lonController = TextEditingController(text: widget.longitude);
    _cityController = TextEditingController();
    _districtController = TextEditingController();
  }

  /// Pre-fills form fields when editing an existing [SavedPlace].
  void _initializeEditMode() {
    if (widget.edit && widget.card != null) {
      _latController.text = '${widget.card!.lat}';
      _lonController.text = '${widget.card!.lon}';
      _cityController.text = widget.card!.city ?? '';
      _districtController.text = widget.card!.district ?? '';
    }
  }

  /// Sets up fade and slide entrance animations for the form.
  void _initAnimations() {
    _animationController = AnimationController(
      vsync: this,
      duration: AppConstants.shortAnimation,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _slideCurve = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(_slideCurve);

    _animationController.forward();
  }

  /// Wires the [_EditingController] to the current field values.
  void _setupEditingController() {
    _editingController = PlaceActionEditingController(
      _latController.text,
      _lonController.text,
      _cityController.text,
      _districtController.text,
    );
  }

  /// Disposes controllers, focus node, editing state, and animations.
  @override
  void dispose() {
    _searchController.dispose();
    _latController.dispose();
    _lonController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    _focusNode.dispose();
    _editingController.dispose();
    _fadeAnimation.dispose();
    _slideCurve.dispose();
    _animationController.dispose();
    super.dispose();
  }

  /// Handles back navigation, prompting when all fields are filled and values differ from initial.
  Future<void> _onPopInvoked(bool didPop, dynamic result) async {
    if (didPop) return;

    if (!_editingController.canCompose.value) {
      NavigationHelper.back(context);
      return;
    }

    final shouldPop = await showConfirmationDialog(
      context: context,
      title: 'unsavedChanges',
      message: 'discardChanges',
      icon: IconsaxPlusBold.warning_2,
      confirmText: 'discard',
      isDestructive: true,
    );

    if (shouldPop == true && mounted) {
      NavigationHelper.back(context);
    }
  }

  /// Validates the form and triggers create or update submission.
  Future<void> _onSavePressed() async {
    if (!_formKey.currentState!.validate()) return;

    trimPlaceController(_latController);
    trimPlaceController(_lonController);
    trimPlaceController(_cityController);
    trimPlaceController(_districtController);

    setState(() => _isSaving = true);
    try {
      await _handleSubmit();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  /// Fills location fields from a [CitySearchResult] autocomplete selection.
  void fillController(CitySearchResult selection) {
    fillPlaceControllers(
      selection: selection,
      latitude: _latController,
      longitude: _lonController,
      city: _cityController,
      district: _districtController,
      search: _searchController,
      focusNode: _focusNode,
    );

    _editingController.lat.value = _latController.text;
    _editingController.lon.value = _lonController.text;
    _editingController.city.value = _cityController.text;
    _editingController.district.value = _districtController.text;

    setState(() {});
  }

  /// Builds the bottom sheet layout with header, form, and pop handling.
  @override
  Widget build(BuildContext context) {
    final padding = ResponsiveUtils.getResponsivePadding(context);
    final isMobile = ResponsiveUtils.isMobile(context);
    final colorScheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: _onPopInvoked,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: isMobile ? double.infinity : AppConstants.maxModalWidth,
          maxHeight:
              MediaQuery.sizeOf(context).height * (isMobile ? 0.95 : 0.90),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PlaceActionDragHandle(colorScheme: colorScheme, isMobile: isMobile),
            PlaceActionHeader(
              colorScheme: colorScheme,
              padding: padding,
              edit: widget.edit,
              saveButton: _buildSaveButton(colorScheme),
            ),
            Divider(
              height: 1,
              thickness: 1,
              color: colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
            Flexible(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: _buildForm(context, padding),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the save/done button, enabled when the form is complete and changed.
  Widget _buildSaveButton(ColorScheme colorScheme) {
    return ValueListenableBuilder<bool>(
      valueListenable: _editingController.canCompose,
      builder: (context, canCompose, _) {
        return PlaceActionSaveButton(
          colorScheme: colorScheme,
          canCompose: canCompose,
          isSaving: _isSaving,
          edit: widget.edit,
          onPressed: _onSavePressed,
        );
      },
    );
  }

  /// Builds the scrollable form with search, location, and info sections.
  Widget _buildForm(BuildContext context, double padding) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(padding * 1.5),
          child: PlaceActionFormSections(
            padding: padding,
            textFieldElevation: kTextFieldElevation,
            searchController: _searchController,
            focusNode: _focusNode,
            latController: _latController,
            lonController: _lonController,
            cityController: _cityController,
            districtController: _districtController,
            editingController: _editingController,
            onCitySelected: fillController,
          ),
        ),
      ),
    );
  }

  /// Persists a new or updated [SavedPlace] via [citiesNotifierProvider].
  Future<void> _handleSubmit() async {
    if (_formKey.currentState!.validate()) {
      try {
        final lat = double.tryParse(_latController.text);
        final lon = double.tryParse(_lonController.text);
        if (lat == null || lon == null || !lat.isFinite || !lon.isFinite) {
          if (mounted) showSnackBar('error_occurred'.tr, isError: true);
          return;
        }
        if (widget.edit) {
          final card = widget.card;
          if (card == null) {
            if (mounted) showSnackBar('error_occurred'.tr, isError: true);
            return;
          }
          await ref
              .read(citiesNotifierProvider.notifier)
              .editCard(
                card,
                lat,
                lon,
                _cityController.text,
                _districtController.text,
              );
        } else {
          await ref
              .read(citiesNotifierProvider.notifier)
              .addCard(
                lat,
                lon,
                _cityController.text,
                _districtController.text,
              );
        }
        if (mounted) NavigationHelper.back(context);
      } catch (e, st) {
        debugLogError('PlaceAction.submit', e, st);
        if (mounted) {
          showSnackBar('error_occurred'.tr, isError: true);
        }
      }
    }
  }
}

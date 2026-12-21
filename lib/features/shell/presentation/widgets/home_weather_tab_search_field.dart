import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/features/weather/application/main_cities_sync.dart';
import 'package:rain/features/cities/application/cities_notifier.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/core/utils/show_snack_bar.dart';
import 'package:rain/core/widgets/city_search_field.dart';
import 'package:rain/domain/entities/city_search_result.dart';
import 'package:rain/domain/services/weather_card_validator.dart';
import 'package:rain/i18n/tr.dart';

/// Inline city search field shown in the weather tab app bar.
class HomeWeatherTabSearchField extends ConsumerStatefulWidget {
  const HomeWeatherTabSearchField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onClose,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onClose;

  @override
  ConsumerState<HomeWeatherTabSearchField> createState() =>
      _HomeWeatherTabSearchFieldState();
}

class _HomeWeatherTabSearchFieldState
    extends ConsumerState<HomeWeatherTabSearchField> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  Iterable<CitySearchResult> _savedCityOptions() {
    final cards = WeatherCardValidator.filterComplete(
      ref.read(citiesNotifierProvider).cards,
    );
    return [
      for (final card in cards)
        if (card.lat != null && card.lon != null)
          CitySearchResult(
            name: card.city,
            admin1: card.district,
            latitude: card.lat,
            longitude: card.lon,
          ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final wide = ResponsiveUtils.preferWeatherSplit(context);
    final optionsWidth = wide ? 360.0 : 280.0;
    final hasText = widget.controller.text.trim().isNotEmpty;

    return CitySearchAutocomplete(
      controller: widget.controller,
      focusNode: widget.focusNode,
      optionsStyle: CitySearchOptionsStyle.fixedWidth,
      optionsWidth: optionsWidth,
      optionsMaxHeight: wide ? 320 : 240,
      emptyQueryOptions: _savedCityOptions,
      onSelected: (selection) async {
        if (!selection.hasCoordinates) return;
        final saved = await ref
            .read(mainCitiesSyncProvider)
            .setMainLocation(
              latitude: selection.latitude!,
              longitude: selection.longitude!,
              district: selection.admin1 ?? '',
              city: selection.name ?? '',
            );
        if (!saved) {
          if (mounted) showSnackBar('error_occurred'.tr, isError: true);
          return;
        }
        widget.onClose();
      },
      fieldViewBuilder: (context, _, _, _) => Material(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusXLarge),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              Icon(
                IconsaxPlusLinear.search_normal_1,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: widget.focusNode,
                  textInputAction: TextInputAction.search,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    hintText: 'searchCity'.tr,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                  ),
                ),
              ),
              if (hasText)
                IconButton(
                  onPressed: () {
                    widget.controller.clear();
                    widget.focusNode.requestFocus();
                  },
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  icon: Icon(
                    IconsaxPlusLinear.close_circle,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

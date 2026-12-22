import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:rain/core/navigation/app_router.dart';
import 'package:rain/core/navigation/app_routes.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/settings/settings_persistence.dart';
import 'package:rain/i18n/tr.dart';
import 'package:rain/core/utils/image_cache_size.dart';
import 'package:rain/core/utils/responsive_utils.dart';

class OnboardingData {
  final String image;
  final String title;
  final String description;

  const OnboardingData({
    required this.image,
    required this.title,
    required this.description,
  });
}

class OnboardingConstants {
  static const String imagesPath = 'assets/icons/';

  static List<OnboardingData> getData() => [
    OnboardingData(
      image: '${imagesPath}Rain.png',
      title: 'name'.tr,
      description: 'description'.tr,
    ),
    OnboardingData(
      image: '${imagesPath}Design.png',
      title: 'name2'.tr,
      description: 'description2'.tr,
    ),
    OnboardingData(
      image: '${imagesPath}Team.png',
      title: 'name3'.tr,
      description: 'description3'.tr,
    ),
  ];
}

class OnBoarding extends ConsumerStatefulWidget {
  const OnBoarding({super.key});

  @override
  ConsumerState<OnBoarding> createState() => _OnBoardingState();
}

class _OnBoardingState extends ConsumerState<OnBoarding> {
  late final PageController _pageController;
  late final List<OnboardingData> _data;

  int _pageIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _data = OnboardingConstants.getData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool get _isLastPage => _pageIndex == _data.length - 1;

  Future<void> _completeOnboarding() async {
    await ref.persistSettings((s) => s.copyWith(onboard: true));
    refreshAppRouter(ref);
    if (!mounted) return;
    context.go(AppRoutes.geolocationStart);
  }

  void _goToNextPage() {
    _pageController.nextPage(
      duration: AppConstants.longAnimation,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final padding = ResponsiveUtils.getResponsivePadding(context);
    final compact = ResponsiveUtils.preferCompactNow(context);
    final gap = compact ? padding : padding * 2;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(padding),
      body: SafeArea(
        child: ResponsiveCenter(
          maxWidth: ResponsiveUtils.getOnboardingMaxWidth(context),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: padding),
            child: Column(
              children: [
                _buildPageView(),
                SizedBox(height: gap),
                _buildDotIndicators(),
                SizedBox(height: gap),
                _buildActionButton(),
                SizedBox(height: padding),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(double padding) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      scrolledUnderElevation: 0,
      actions: [
        if (!_isLastPage)
          TextButton.icon(
            onPressed: _completeOnboarding,
            icon: Icon(
              Icons.arrow_forward_ios_rounded,
              size: AppConstants.iconSizeSmall,
              color: Theme.of(context).colorScheme.primary,
            ),
            label: Text(
              'skip'.tr,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
                fontSize: ResponsiveUtils.getResponsiveFontSize(context, 14),
              ),
            ),
          ),
        SizedBox(width: padding),
      ],
    );
  }

  Widget _buildPageView() {
    return Expanded(
      child: PageView.builder(
        controller: _pageController,
        itemCount: _data.length,
        onPageChanged: (index) => setState(() => _pageIndex = index),
        itemBuilder: (context, index) => OnboardingContent(data: _data[index]),
      ),
    );
  }

  Widget _buildDotIndicators() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        _data.length,
        (index) => Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingXS,
          ),
          child: DotIndicator(
            isActive: index == _pageIndex,
            isCompleted: index < _pageIndex,
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton() {
    return Align(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _isLastPage ? _completeOnboarding : _goToNextPage,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(
                  Radius.circular(AppConstants.borderRadiusLarge),
                ),
              ),
            ),
            child: Text(
              _isLastPage ? 'start'.tr : 'next'.tr,
              style: TextStyle(
                fontSize: ResponsiveUtils.getResponsiveFontSize(context, 16),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class DotIndicator extends StatelessWidget {
  const DotIndicator({
    super.key,
    this.isActive = false,
    this.isCompleted = false,
  });

  final bool isActive;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: AppConstants.longAnimation,
      curve: Curves.easeInOutCubic,
      height: 8.0,
      width: isActive ? 24.0 : 8.0,
      decoration: BoxDecoration(
        color: _getDotColor(colorScheme),
        borderRadius: const BorderRadius.all(Radius.circular(4)),
      ),
    );
  }

  Color _getDotColor(ColorScheme colorScheme) {
    if (isActive) return colorScheme.primary;
    if (isCompleted) return colorScheme.primaryContainer;
    return colorScheme.surfaceContainerHighest;
  }
}

class OnboardingContent extends StatelessWidget {
  const OnboardingContent({super.key, required this.data});

  final OnboardingData data;

  @override
  Widget build(BuildContext context) {
    final padding = ResponsiveUtils.getResponsivePadding(context);
    final split = ResponsiveUtils.preferLandscapeSplit(context);
    final compact = ResponsiveUtils.preferCompactNow(context);

    final copy = _OnboardingCopy(data: data, padding: padding);

    if (split) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: padding),
        child: Row(
          children: [
            Expanded(child: _OnboardingImage(data: data, expand: true)),
            SizedBox(width: padding * 2),
            Expanded(child: copy),
          ],
        ),
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(child: _OnboardingImage(data: data, expand: false)),
        SizedBox(height: compact ? padding : padding * 2),
        copy,
      ],
    );
  }
}

class _OnboardingImage extends StatelessWidget {
  const _OnboardingImage({required this.data, required this.expand});

  final OnboardingData data;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveUtils.isMobile(context);
    final displayHeight = isMobile ? 240.0 : 280.0;
    final image = Image.asset(
      data.image,
      height: expand ? null : displayHeight,
      fit: BoxFit.contain,
      cacheWidth: expand
          ? imageCachePixels(context, MediaQuery.sizeOf(context).width)
          : null,
      cacheHeight: expand ? null : imageCachePixels(context, displayHeight),
    );

    if (!expand) return image;

    return Center(child: image);
  }
}

class _OnboardingCopy extends StatelessWidget {
  const _OnboardingCopy({required this.data, required this.padding});

  final OnboardingData data;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final isMobile = ResponsiveUtils.isMobile(context);
    final split = ResponsiveUtils.preferLandscapeSplit(context);

    final column = Column(
      mainAxisAlignment: split
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          data.title,
          style: textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: padding * 1.6),
        ConstrainedBox(
          constraints: isMobile
              ? const BoxConstraints(maxWidth: 320)
              : const BoxConstraints(maxWidth: 400),
          child: Text(
            data.description,
            style: textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );

    if (split) return column;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: padding),
      child: column,
    );
  }
}

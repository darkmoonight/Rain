import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:iconsax_plus/iconsax_plus.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/utils/image_cache_size.dart';
import 'package:rain/core/di/provider_refs.dart';
import 'package:rain/core/utils/navigation_helper.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/core/widgets/defer_until_route_transition.dart';
import 'package:rain/features/settings/application/package_licenses.dart';
import 'package:rain/features/settings/presentation/widgets/app_license_page_shimmer.dart';
import 'package:rain/core/widgets/settings_card_shape.dart';
import 'package:rain/core/widgets/settings_list_dialog_shell.dart';
import 'package:rain/features/settings/presentation/widgets/settings_secondary_app_bar.dart';
import 'package:rain/features/settings/presentation/widgets/settings_tile.dart';
import 'package:rain/i18n/tr.dart';

class AppLicensePage extends ConsumerWidget {
  const AppLicensePage({super.key});

  void _showLicenseDetail(BuildContext context, PackageLicenseInfo license) {
    NavigationHelper.showAppDialog<void>(
      context: context,
      child: _LicenseDetailDialog(license: license),
    );
  }

  Widget _constrainedLicenseShimmer(BuildContext context) => ResponsiveCenter(
    maxWidth: ResponsiveUtils.getFormMaxWidth(context),
    child: const AppLicensePageShimmer(),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final licensesAsync = ref.watch(packageLicensesProvider);
    final appVersion = ref
        .watch(appVersionProvider)
        .maybeWhen(data: (version) => version, orElse: () => null);

    return Scaffold(
      appBar: SettingsSecondaryAppBar(title: 'license'.tr),
      body: licensesAsync.when(
        loading: () => _constrainedLicenseShimmer(context),
        error: (_, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('error_occurred'.tr),
              TextButton(
                onPressed: () => ref.invalidate(packageLicensesProvider),
                child: Text('retry'.tr),
              ),
            ],
          ),
        ),
        data: (licenses) => DeferUntilRouteTransition(
          placeholder: _constrainedLicenseShimmer(context),
          child: _LicensePackageList(
            licenses: licenses,
            appVersion: appVersion,
            onLicenseTap: (license) => _showLicenseDetail(context, license),
          ),
        ),
      ),
    );
  }
}

class _LicensePackageList extends ConsumerWidget {
  const _LicensePackageList({
    required this.licenses,
    required this.appVersion,
    required this.onLicenseTap,
  });

  final List<PackageLicenseInfo> licenses;
  final String? appVersion;
  final ValueChanged<PackageLicenseInfo> onLicenseTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inset = ResponsiveUtils.isMobile(context)
        ? AppConstants.spacingL
        : ResponsiveUtils.getResponsivePadding(context);
    final amoledTheme = ref.watch(
      settingsProvider.select((s) => s.amoledTheme),
    );
    final colorScheme = Theme.of(context).colorScheme;
    final dividerColor = SettingsCardShape.settingsDividerColor(colorScheme);
    return ResponsiveCenter(
      maxWidth: ResponsiveUtils.getFormMaxWidth(context),
      child: ListView.builder(
        padding: EdgeInsets.symmetric(
          horizontal: inset,
          vertical: AppConstants.spacingM,
        ),
        itemCount: licenses.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _LicenseAppHeader(
                  appVersion: appVersion,
                  packageCount: licenses.length,
                ),
                Padding(
                  padding: const EdgeInsets.only(
                    left: AppConstants.spacingL,
                    bottom: AppConstants.spacingM,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        IconsaxPlusBold.document_text,
                        size: 20,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: AppConstants.spacingS),
                      Text(
                        'licenseDependencies'.tr,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }
          final license = licenses[index - 1];
          final isLast = index == licenses.length;
          return Card(
            margin: EdgeInsets.zero,
            shape: SettingsCardShape.cardShape(
              amoledTheme: amoledTheme,
              colorScheme: colorScheme,
            ),
            child: Column(
              children: [
                SettingsTile(
                  leading: const Icon(IconsaxPlusLinear.document),
                  titleText: license.packageName,
                  value: license.paragraphCount == 1
                      ? '1'
                      : '${license.paragraphCount}',
                  onTap: () => onLicenseTap(license),
                ),
                if (!isLast) Divider(height: 1, color: dividerColor),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LicenseDetailDialog extends StatefulWidget {
  const _LicenseDetailDialog({required this.license});

  final PackageLicenseInfo license;

  @override
  State<_LicenseDetailDialog> createState() => _LicenseDetailDialogState();
}

class _LicenseDetailDialogState extends State<_LicenseDetailDialog> {
  late final Future<String> _licenseText = loadPackageLicenseText(
    widget.license.packageName,
  );

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SettingsListDialogShell(
      maxHeightFraction: 0.85,
      header: SettingsListDialogHeader(
        title: widget.license.packageName,
        icon: IconsaxPlusLinear.document_text,
      ),
      body: FutureBuilder<String>(
        future: _licenseText,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Padding(
              padding: EdgeInsets.all(AppConstants.spacingXXL),
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final text = snapshot.data;
          if (text == null || text.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(AppConstants.spacingXXL),
              child: Text(
                'error_occurred'.tr,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.spacingXXL,
              0,
              AppConstants.spacingXXL,
              AppConstants.spacingL,
            ),
            child: SelectableText(
              text,
              style: _licenseBodyStyle(context, colorScheme),
            ),
          );
        },
      ),
      footer: const SettingsListDialogDismissAction(),
    );
  }
}

TextStyle _licenseBodyStyle(BuildContext context, ColorScheme colorScheme) =>
    Theme.of(context).textTheme.bodyMedium!.copyWith(
      color: colorScheme.onSurfaceVariant,
      fontSize: ResponsiveUtils.getResponsiveFontSize(context, 14),
      height: 1.5,
    );

class _LicenseAppHeader extends ConsumerWidget {
  const _LicenseAppHeader({
    required this.appVersion,
    required this.packageCount,
  });

  final String? appVersion;
  final int packageCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final amoledTheme = ref.watch(
      settingsProvider.select((s) => s.amoledTheme),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.spacingL),
      child: Card(
        margin: EdgeInsets.zero,
        shape: SettingsCardShape.cardShape(
          amoledTheme: amoledTheme,
          colorScheme: colorScheme,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingXL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(
                      AppConstants.borderRadiusLarge,
                    ),
                    child: Image.asset(
                      'assets/icons/icon.png',
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      cacheWidth: imageCachePixels(context, 64),
                      cacheHeight: imageCachePixels(context, 64),
                    ),
                  ),
                  const Gap(AppConstants.spacingL),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'rain'.tr,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface,
                                fontSize: ResponsiveUtils.getResponsiveFontSize(
                                  context,
                                  20,
                                ),
                                height: 1.2,
                              ),
                        ),
                        if (appVersion != null) ...[
                          const Gap(AppConstants.spacingS),
                          _AppVersionChip(version: appVersion!),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const Gap(AppConstants.spacingL),
              Text(
                'licenseAppSummary'.tr,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: ResponsiveUtils.getResponsiveFontSize(context, 14),
                  height: 1.4,
                ),
              ),
              const Gap(AppConstants.spacingS),
              Row(
                children: [
                  Icon(
                    IconsaxPlusLinear.box,
                    size: AppConstants.iconSizeSmall,
                    color: colorScheme.primary,
                  ),
                  const Gap(AppConstants.spacingXS),
                  Text(
                    '$packageCount ${'licensePackages'.tr}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: ResponsiveUtils.getResponsiveFontSize(
                        context,
                        13,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppVersionChip extends StatelessWidget {
  const _AppVersionChip({required this.version});

  final String version;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingM,
            vertical: AppConstants.spacingXS,
          ),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
          ),
          child: Text(
            'v$version',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              fontSize: ResponsiveUtils.getResponsiveFontSize(context, 12),
              height: 1.0,
            ),
            textHeightBehavior: const TextHeightBehavior(
              applyHeightToFirstAscent: false,
              applyHeightToLastDescent: false,
            ),
          ),
        ),
      ],
    );
  }
}

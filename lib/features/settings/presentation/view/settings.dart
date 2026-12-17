import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/utils/responsive_utils.dart';
import 'package:rain/features/settings/presentation/widgets/settings_about_section.dart';
import 'package:rain/features/settings/presentation/widgets/settings_appearance_section.dart';
import 'package:rain/features/settings/presentation/widgets/settings_data_section.dart';
import 'package:rain/features/settings/presentation/widgets/settings_functions_section.dart';
import 'package:rain/features/settings/presentation/widgets/settings_misc_sections.dart';

/// Root settings screen composing feature-specific sections.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inset = ResponsiveUtils.isMobile(context)
        ? AppConstants.spacingL
        : ResponsiveUtils.getResponsivePadding(context);
    return ResponsiveCenter(
      maxWidth: ResponsiveUtils.getFormMaxWidth(context),
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: inset,
            vertical: AppConstants.spacingM,
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SettingsAppearanceSection(),
              Gap(AppConstants.spacingXXL),
              SettingsFunctionsSection(),
              Gap(AppConstants.spacingXXL),
              SettingsDataSection(),
              Gap(AppConstants.spacingXXL),
              SettingsMiscSections(),
              Gap(AppConstants.spacingXXL),
              SettingsAboutSection(),
              Gap(AppConstants.spacingL),
            ],
          ),
        ),
      ),
    );
  }
}

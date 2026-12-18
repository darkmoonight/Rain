import 'package:material_ui/material_ui.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:rain/core/constants/app_constants.dart';
import 'package:rain/core/utils/url_launcher_util.dart';
import 'package:rain/core/widgets/button.dart';
import 'package:rain/data/models/librewxr_weather_maps.dart';
import 'package:rain/i18n/tr.dart';

/// Compact alert card matching the reference layout in Rain theme colors.
class RadarAlertSheet extends StatefulWidget {
  const RadarAlertSheet({super.key, required this.alert});

  final LibreWxrAlertFeature alert;

  static Future<void> show(BuildContext context, LibreWxrAlertFeature alert) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => RadarAlertSheet(alert: alert),
    );
  }

  @override
  State<RadarAlertSheet> createState() => _RadarAlertSheetState();
}

class _RadarAlertSheetState extends State<RadarAlertSheet> {
  bool _detailsExpanded = false;

  LibreWxrAlertFeature get alert => widget.alert;

  void _onViewFullAlert() {
    // Expand in-sheet first (reference UX). External link is a secondary action.
    if (alert.description.isNotEmpty) {
      setState(() => _detailsExpanded = !_detailsExpanded);
      return;
    }
    if (alert.hasOpenableUri) openUrl(alert.uri!);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.7;
    final shortTitle = alert.shortTitle.isEmpty
        ? 'radarAlerts'.tr
        : alert.shortTitle;
    final summary = alert.title.trim().isNotEmpty ? alert.title : null;
    final expires = alert.expires == null
        ? null
        : DateFormat.yMMMd().add_jm().format(
            DateTime.fromMillisecondsSinceEpoch(
              alert.expires! * 1000,
              isUtc: true,
            ).toLocal(),
          );
    final status = alert.statusAt();
    final hazards = alert.hazardTags;

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spacingL,
            AppConstants.spacingS,
            AppConstants.spacingL,
            AppConstants.spacingL,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              shortTitle,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: scheme.primary,
                              ),
                            ),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            tooltip: MaterialLocalizations.of(
                              context,
                            ).closeButtonTooltip,
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: Icon(
                              Icons.close_rounded,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const Gap(AppConstants.spacingS),
                      Wrap(
                        spacing: AppConstants.spacingS,
                        runSpacing: AppConstants.spacingS,
                        children: [
                          if (alert.severity.isNotEmpty)
                            _AlertChip(
                              label: alert.severity.toUpperCase(),
                              background: scheme.primary,
                              foreground: scheme.onPrimary,
                            ),
                          _AlertChip(
                            label: _statusLabel(status).toUpperCase(),
                            background: scheme.onSurface,
                            foreground: scheme.surface,
                          ),
                        ],
                      ),
                      if (summary != null) ...[
                        const Gap(AppConstants.spacingM),
                        Text(
                          summary,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.35,
                          ),
                        ),
                      ],
                      if (expires != null) ...[
                        const Gap(AppConstants.spacingM),
                        Text(
                          '${'radarAlertExpires'.tr}: $expires',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      if (hazards.isNotEmpty) ...[
                        const Gap(AppConstants.spacingM),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '${'radarAlertHazards'.tr}:',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Gap(AppConstants.spacingS),
                        Wrap(
                          spacing: AppConstants.spacingS,
                          runSpacing: AppConstants.spacingS,
                          children: [
                            for (final label in hazards)
                              _AlertChip(
                                label: label,
                                background: scheme.surfaceContainerHighest,
                                foreground: scheme.onSurface,
                                pill: true,
                              ),
                          ],
                        ),
                      ],
                        if (_detailsExpanded && alert.description.isNotEmpty) ...[
                          const Gap(AppConstants.spacingM),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppConstants.spacingM),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHighest.withValues(
                                alpha: 0.55,
                              ),
                              borderRadius: BorderRadius.circular(
                                AppConstants.borderRadiusSmall,
                              ),
                            ),
                            child: Text(
                              alert.description,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                                height: 1.35,
                              ),
                            ),
                          ),
                          if (alert.hasOpenableUri) ...[
                            const Gap(AppConstants.spacingS),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton.icon(
                                onPressed: () => openUrl(alert.uri!),
                                icon: const Icon(Icons.open_in_new_rounded, size: 18),
                                label: Text('radarAlertOpenSource'.tr),
                              ),
                            ),
                          ],
                        ],
                        const Gap(AppConstants.spacingM),
                        Text(
                          'radarAlertDisclaimer'.tr,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const Gap(AppConstants.spacingL),
              MyTextButton(
                text: 'radarAlertOpen'.tr,
                icon: _detailsExpanded
                    ? Icons.expand_less_rounded
                    : Icons.play_arrow_rounded,
                onPressed: _onViewFullAlert,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _statusLabel(LibreWxrAlertStatus status) => switch (status) {
    LibreWxrAlertStatus.expected => 'radarAlertStatusExpected'.tr,
    LibreWxrAlertStatus.active => 'radarAlertStatusActive'.tr,
    LibreWxrAlertStatus.expired => 'radarAlertStatusExpired'.tr,
  };
}

class _AlertChip extends StatelessWidget {
  const _AlertChip({
    required this.label,
    required this.background,
    required this.foreground,
    this.pill = false,
  });

  final String label;
  final Color background;
  final Color foreground;
  final bool pill;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppConstants.spacingM,
        vertical: pill ? AppConstants.spacingXS + 2 : AppConstants.spacingXS,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(
          pill ? 999 : AppConstants.borderRadiusSmall,
        ),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

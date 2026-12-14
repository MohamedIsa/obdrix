import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/dtc_code.dart';
import '../state/obd_controller.dart';

/// Diagnostics (DTC) screen for scanning stored (Mode `03`) and pending
/// (Mode `07`) fault codes and clearing them via Mode `04` behind a
/// confirmation dialog.
class DiagnosticsScreen extends StatelessWidget {
  const DiagnosticsScreen({
    super.key,
    required this.controller,
    this.onNavigateToConnect,
  });

  final ObdController controller;
  final VoidCallback? onNavigateToConnect;

  Future<void> _confirmAndClearDtcs(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final dialogL10n = AppLocalizations.of(dialogContext)!;
        return AlertDialog(
          icon: Icon(
            Icons.warning_amber_rounded,
            color: Theme.of(dialogContext).colorScheme.error,
            size: 32,
          ),
          title: Text(dialogL10n.clearDtcsDialogTitle),
          content: Text(dialogL10n.clearDtcsDialogBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(dialogL10n.cancelButton),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(dialogL10n.clearCodesConfirmButton),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;
    final cleared = await controller.clearDtcs();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            cleared
                ? l10n.dtcsClearedSnackbar
                : controller.dtcError ?? l10n.dtcsClearFailedSnackbar,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (!controller.isConnected) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.car_crash_outlined,
                    size: 64,
                    color: colors.primary.withValues(alpha: 0.75),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l10n.diagnosticsConnectTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.diagnosticsConnectBody,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  if (onNavigateToConnect != null) ...[
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: onNavigateToConnect,
                      icon: const Icon(Icons.bluetooth_searching_rounded),
                      label: Text(l10n.goToConnect),
                    ),
                  ],
                ],
              ),
            ),
          );
        }

        final isBusy = controller.isScanningDtcs || controller.isClearingDtcs;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            // Action Bar Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: isBusy ? null : controller.scanDtcs,
                            icon: controller.isScanningDtcs
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.manage_search_rounded),
                            label: Text(
                              controller.isScanningDtcs
                                  ? l10n.scanning
                                  : l10n.scanFaultCodes,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colors.error,
                              side: BorderSide(
                                color: colors.error.withValues(alpha: 0.6),
                              ),
                            ),
                            onPressed: isBusy
                                ? null
                                : () => _confirmAndClearDtcs(context),
                            icon: const Icon(Icons.delete_sweep_rounded),
                            label: Text(
                              l10n.clearFaultCodes,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _CountBadge(
                          label: l10n.storedCountBadge(
                            controller.storedDtcs.length,
                          ),
                          color: controller.storedDtcs.isEmpty
                              ? const Color(0xFF34D399)
                              : colors.error,
                        ),
                        _CountBadge(
                          label: l10n.pendingCountBadge(
                            controller.pendingDtcs.length,
                          ),
                          color: controller.pendingDtcs.isEmpty
                              ? const Color(0xFF34D399)
                              : const Color(0xFFFBBF24),
                        ),
                      ],
                    ),
                    if (controller.dtcError != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        controller.dtcError!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            if (controller.lastDtcScanTime == null && !controller.isScanningDtcs)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.playlist_add_check_circle_outlined,
                        size: 44,
                        color: colors.primary,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.readyToScanTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.readyToScanBody,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else if (controller.totalDtcCount == 0 &&
                !controller.isScanningDtcs)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.verified_rounded,
                        size: 48,
                        color: Color(0xFF34D399),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.noFaultCodesTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF34D399),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.noFaultCodesBody,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              if (controller.storedDtcs.isNotEmpty)
                _DtcSection(
                  title: l10n.storedFaultCodesHeader,
                  dtcs: controller.storedDtcs,
                  badgeColor: colors.error,
                ),
              if (controller.pendingDtcs.isNotEmpty) ...[
                const SizedBox(height: 12),
                _DtcSection(
                  title: l10n.pendingFaultCodesHeader,
                  dtcs: controller.pendingDtcs,
                  badgeColor: const Color(0xFFFBBF24),
                ),
              ],
            ],
          ],
        );
      },
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _DtcSection extends StatelessWidget {
  const _DtcSection({
    required this.title,
    required this.dtcs,
    required this.badgeColor,
  });

  final String title;
  final List<DtcCode> dtcs;
  final Color badgeColor;

  String _categoryLabel(DtcSystemCategory category, AppLocalizations l10n) {
    switch (category) {
      case DtcSystemCategory.powertrain:
        return l10n.dtcCategoryPowertrain;
      case DtcSystemCategory.chassis:
        return l10n.dtcCategoryChassis;
      case DtcSystemCategory.body:
        return l10n.dtcCategoryBody;
      case DtcSystemCategory.network:
        return l10n.dtcCategoryNetwork;
    }
  }

  String _categorySubtitle(
    DtcSystemCategory category,
    AppLocalizations l10n,
  ) {
    switch (category) {
      case DtcSystemCategory.powertrain:
        return l10n.dtcCategoryPowertrainSub;
      case DtcSystemCategory.chassis:
        return l10n.dtcCategoryChassisSub;
      case DtcSystemCategory.body:
        return l10n.dtcCategoryBodySub;
      case DtcSystemCategory.network:
        return l10n.dtcCategoryNetworkSub;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        ...dtcs.map(
          (dtc) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: badgeColor.withValues(alpha: 0.5),
                      ),
                    ),
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        dtc.code,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontFamily: 'monospace',
                          fontWeight: FontWeight.w800,
                          color: badgeColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                _categoryLabel(dtc.category, l10n),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                '0x${dtc.rawHex}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontFamily: 'monospace',
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          dtc.description,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _categorySubtitle(dtc.category, l10n),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/obd_protocol.dart';
import '../models/obd_telemetry.dart';
import '../state/obd_controller.dart';

/// Live automotive telemetry dashboard running sequential Mode 01 & ATRV
/// polling while active on screen.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    this.onNavigateToConnect,
  });

  final ObdController controller;
  final VoidCallback? onNavigateToConnect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (!controller.isConnected) {
          return _DisconnectedDashboardView(
            onNavigateToConnect: onNavigateToConnect,
            onEnableDemoAndConnect: () async {
              await controller.setDemoMode(true);
              if (controller.pairedDevices.isNotEmpty) {
                await controller.connectToDevice(controller.pairedDevices.first);
                controller.startPolling();
              }
            },
          );
        }

        final telemetry = controller.telemetry;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            _PollingStatusHeader(controller: controller, telemetry: telemetry),
            const SizedBox(height: 12),

            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 700 ? 3 : 2;
                const spacing = 12.0;
                final cardWidth =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    SizedBox(
                      width: cardWidth,
                      child: _TelemetryCard(
                        title: l10n.pidEngineRpm,
                        pidCode: '010C',
                        icon: Icons.speed_rounded,
                        value: telemetry.rpm != null
                            ? telemetry.rpm!.round().toString()
                            : '--',
                        unit: l10n.unitRpm,
                        accentColor: _rpmColor(telemetry.rpm, colors.primary),
                        progress: telemetry.rpm != null
                            ? (telemetry.rpm! / 7000.0).clamp(0.0, 1.0)
                            : null,
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _TelemetryCard(
                        title: l10n.pidVehicleSpeed,
                        pidCode: '010D',
                        icon: Icons.directions_car_rounded,
                        value: telemetry.speedKmh != null
                            ? telemetry.speedKmh!.round().toString()
                            : '--',
                        unit: l10n.unitKmh,
                        accentColor: colors.primary,
                        progress: telemetry.speedKmh != null
                            ? (telemetry.speedKmh! / 220.0).clamp(0.0, 1.0)
                            : null,
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _TelemetryCard(
                        title: l10n.pidCoolantTemp,
                        pidCode: '0105',
                        icon: Icons.thermostat_rounded,
                        value: telemetry.coolantTempC != null
                            ? telemetry.coolantTempC!.round().toString()
                            : '--',
                        unit: l10n.unitCelsius,
                        accentColor: _coolantColor(
                          telemetry.coolantTempC,
                          colors.primary,
                        ),
                        subtitle: _coolantLabel(telemetry.coolantTempC, l10n),
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _TelemetryCard(
                        title: l10n.pidBatteryVoltage,
                        pidCode: 'ATRV',
                        icon: Icons.battery_charging_full_rounded,
                        value: telemetry.batteryVoltage != null
                            ? telemetry.batteryVoltage!.toStringAsFixed(1)
                            : '--',
                        unit: l10n.unitVolts,
                        accentColor: _voltageColor(
                          telemetry.batteryVoltage,
                          colors.primary,
                        ),
                        subtitle: _voltageLabel(telemetry.batteryVoltage, l10n),
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _TelemetryCard(
                        title: l10n.pidEngineLoad,
                        pidCode: '0104',
                        icon: Icons.settings_input_component_rounded,
                        value: telemetry.engineLoadPercent != null
                            ? telemetry.engineLoadPercent!.toStringAsFixed(0)
                            : '--',
                        unit: l10n.unitPercent,
                        accentColor: const Color(0xFFA78BFA),
                        progress: telemetry.engineLoadPercent != null
                            ? (telemetry.engineLoadPercent! / 100.0)
                                .clamp(0.0, 1.0)
                            : null,
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _TelemetryCard(
                        title: l10n.pidThrottlePosition,
                        pidCode: '0111',
                        icon: Icons.gas_meter_rounded,
                        value: telemetry.throttlePositionPercent != null
                            ? telemetry.throttlePositionPercent!
                                .toStringAsFixed(0)
                            : '--',
                        unit: l10n.unitPercent,
                        accentColor: const Color(0xFFFBBF24),
                        progress: telemetry.throttlePositionPercent != null
                            ? (telemetry.throttlePositionPercent! / 100.0)
                                .clamp(0.0, 1.0)
                            : null,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),

            // Secondary Extended PIDs Card (IAT, STFT, LTFT)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.intakeAndFuelTrimTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _CompactPidTile(
                            label: l10n.pidIntakeAirLabel,
                            value: telemetry.intakeAirTempC != null
                                ? '${telemetry.intakeAirTempC!.round()} ${l10n.unitCelsius}'
                                : '--',
                          ),
                        ),
                        Expanded(
                          child: _CompactPidTile(
                            label: l10n.pidStftLabel,
                            value: telemetry.shortTermFuelTrimPercent != null
                                ? _formatSignedPercent(
                                    telemetry.shortTermFuelTrimPercent!,
                                  )
                                : '--',
                          ),
                        ),
                        Expanded(
                          child: _CompactPidTile(
                            label: l10n.pidLtftLabel,
                            value: telemetry.longTermFuelTrimPercent != null
                                ? _formatSignedPercent(
                                    telemetry.longTermFuelTrimPercent!,
                                  )
                                : '--',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  static String _formatSignedPercent(double val) {
    final prefix = val > 0 ? '+' : '';
    return '$prefix${val.toStringAsFixed(1)}%';
  }

  static Color _rpmColor(double? rpm, Color defaultColor) {
    if (rpm == null) return defaultColor;
    if (rpm >= 5500) return const Color(0xFFF87171);
    if (rpm >= 3800) return const Color(0xFFFBBF24);
    return defaultColor;
  }

  static Color _coolantColor(double? temp, Color defaultColor) {
    if (temp == null) return defaultColor;
    if (temp >= 105) return const Color(0xFFF87171);
    if (temp >= 65) return const Color(0xFF34D399);
    return const Color(0xFF60A5FA);
  }

  static String _coolantLabel(double? temp, AppLocalizations l10n) {
    if (temp == null) return l10n.waitingForEcu;
    if (temp >= 105) return l10n.coolantOverheating;
    if (temp >= 65) return l10n.coolantNormal;
    return l10n.coolantWarmingUp;
  }

  static Color _voltageColor(double? voltage, Color defaultColor) {
    if (voltage == null) return defaultColor;
    if (voltage < 12.1) return const Color(0xFFF87171);
    if (voltage >= 13.4) return const Color(0xFF34D399);
    return const Color(0xFFFBBF24);
  }

  static String _voltageLabel(double? voltage, AppLocalizations l10n) {
    if (voltage == null) return l10n.readingAtrv;
    if (voltage < 12.1) return l10n.voltageLow;
    if (voltage >= 13.4) return l10n.voltageCharging;
    return l10n.voltageKoeo;
  }
}

class _PollingStatusHeader extends StatelessWidget {
  const _PollingStatusHeader({
    required this.controller,
    required this.telemetry,
  });

  final ObdController controller;
  final ObdLiveTelemetry telemetry;

  String _protocolShortLabel(ObdProtocol protocol, AppLocalizations l10n) {
    switch (protocol) {
      case ObdProtocol.auto:
        return l10n.protocolAutoShort;
      case ObdProtocol.can11Bit500k:
        return l10n.protocolCanShort;
      case ObdProtocol.kwpFastInit:
        return l10n.protocolKwpShort;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final polling = controller.isPolling;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Icon(
            polling
                ? Icons.sensors_rounded
                : Icons.pause_circle_outline_rounded,
            size: 18,
            color: polling ? const Color(0xFF34D399) : colors.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              polling
                  ? l10n.pollingActive(
                      _protocolShortLabel(controller.selectedProtocol, l10n),
                    )
                  : l10n.pollingPaused,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (controller.demoMode)
            TextButton.icon(
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              onPressed: () =>
                  controller.setMockEngineRunning(!controller.mockEngineRunning),
              icon: Icon(
                controller.mockEngineRunning
                    ? Icons.power_settings_new_rounded
                    : Icons.key_rounded,
                size: 16,
              ),
              label: Text(
                controller.mockEngineRunning
                    ? l10n.engineOnButton
                    : l10n.koeoButton,
              ),
            ),
        ],
      ),
    );
  }
}

class _TelemetryCard extends StatelessWidget {
  const _TelemetryCard({
    required this.title,
    required this.pidCode,
    required this.icon,
    required this.value,
    required this.unit,
    required this.accentColor,
    this.progress,
    this.subtitle,
  });

  final String title;
  final String pidCode;
  final IconData icon;
  final String value;
  final String unit;
  final Color accentColor;
  final double? progress;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: accentColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    pidCode,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontFamily: 'monospace',
                      color: colors.onSurfaceVariant.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      value,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.onSurface,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  unit,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (progress != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  backgroundColor: colors.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                ),
              )
            else if (subtitle != null)
              Text(
                subtitle!,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CompactPidTile extends StatelessWidget {
  const _CompactPidTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _DisconnectedDashboardView extends StatelessWidget {
  const _DisconnectedDashboardView({
    required this.onNavigateToConnect,
    required this.onEnableDemoAndConnect,
  });

  final VoidCallback? onNavigateToConnect;
  final Future<void> Function() onEnableDemoAndConnect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.speed_rounded,
              size: 64,
              color: colors.primary.withValues(alpha: 0.75),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.dashboardNoAdapterTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.dashboardNoAdapterBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                if (onNavigateToConnect != null)
                  FilledButton.icon(
                    onPressed: onNavigateToConnect,
                    icon: const Icon(Icons.bluetooth_searching_rounded),
                    label: Text(l10n.goToConnect),
                  ),
                FilledButton.tonalIcon(
                  onPressed: onEnableDemoAndConnect,
                  icon: const Icon(Icons.play_circle_outline_rounded),
                  label: Text(l10n.tryDemoSimulator),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

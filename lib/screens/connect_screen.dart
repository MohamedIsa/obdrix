import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/bluetooth_device_info.dart';
import '../models/obd_protocol.dart';
import '../state/obd_controller.dart';

/// Screen for pairing/connecting to an ELM327 Classic Bluetooth adapter,
/// choosing the OBD-II protocol, toggling Demo Simulator Mode, and sending raw
/// AT/OBD commands via a collapsible terminal console.
class ConnectScreen extends StatefulWidget {
  const ConnectScreen({
    super.key,
    required this.controller,
  });

  final ObdController controller;

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  final TextEditingController _cmdController = TextEditingController();
  bool _consoleExpanded = false;

  @override
  void dispose() {
    _cmdController.dispose();
    super.dispose();
  }

  void _sendConsoleCommand([String? preset]) {
    final cmd = preset ?? _cmdController.text;
    if (cmd.trim().isEmpty) return;
    widget.controller.sendRawConsoleCommand(cmd);
    if (preset == null) {
      _cmdController.clear();
    }
  }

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

  String _protocolDescription(ObdProtocol protocol, AppLocalizations l10n) {
    switch (protocol) {
      case ObdProtocol.auto:
        return l10n.protocolAutoDescription;
      case ObdProtocol.can11Bit500k:
        return l10n.protocolCanDescription;
      case ObdProtocol.kwpFastInit:
        return l10n.protocolKwpDescription;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            _ConnectionStatusBanner(controller: controller),
            const SizedBox(height: 12),

            // Demo Simulator Mode Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        l10n.demoSimulatorMode,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(l10n.demoSimulatorSubtitle),
                      secondary: Icon(
                        Icons.memory_rounded,
                        color: controller.demoMode
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      ),
                      value: controller.demoMode,
                      onChanged: controller.isBusyConnecting
                          ? null
                          : (value) => controller.setDemoMode(value),
                    ),
                    if (controller.demoMode) ...[
                      const Divider(height: 16),
                      Text(
                        l10n.simulatedVehicleState,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<bool>(
                          showSelectedIcon: false,
                          segments: [
                            ButtonSegment<bool>(
                              value: false,
                              label: Text(l10n.koeoVoltage),
                            ),
                            ButtonSegment<bool>(
                              value: true,
                              label: Text(l10n.runningVoltage),
                            ),
                          ],
                          selected: {controller.mockEngineRunning},
                          onSelectionChanged: (selection) {
                            controller.setMockEngineRunning(selection.first);
                          },
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Protocol Selector Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.tune_rounded, size: 18, color: colors.primary),
                        const SizedBox(width: 8),
                        Text(
                          l10n.obdBusProtocol,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ObdProtocol>(
                        showSelectedIcon: false,
                        segments: ObdProtocol.values
                            .map(
                              (p) => ButtonSegment<ObdProtocol>(
                                value: p,
                                label: Text(
                                  _protocolShortLabel(p, l10n),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        selected: {controller.selectedProtocol},
                        onSelectionChanged: controller.isBusyConnecting
                            ? null
                            : (selection) =>
                                controller.setProtocol(selection.first),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _protocolDescription(controller.selectedProtocol, l10n),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Permission Warning (if needed)
            if (!controller.permissionsGranted && !controller.demoMode) ...[
              Card(
                color: colors.errorContainer.withValues(alpha: 0.35),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.security_rounded, color: colors.error),
                          const SizedBox(width: 8),
                          Text(
                            l10n.btPermissionsRequired,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: colors.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        controller.errorMessage ?? l10n.btPermissionsFallback,
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: [
                          FilledButton.tonalIcon(
                            onPressed: () => controller.loadPairedDevices(),
                            icon: const Icon(
                              Icons.verified_user_outlined,
                              size: 18,
                            ),
                            label: Text(l10n.grantPermissions),
                          ),
                          if (controller.permissionsPermanentlyDenied)
                            OutlinedButton.icon(
                              onPressed: controller.openPermissionSettings,
                              icon: const Icon(Icons.settings_outlined, size: 18),
                              label: Text(l10n.openAppSettings),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Paired Bluetooth Devices Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.bluetooth_rounded,
                          size: 20,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            controller.demoMode
                                ? l10n.simulatedPairedAdapters
                                : l10n.pairedBtDevices,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: l10n.refreshPairedDevicesTooltip,
                          onPressed: controller.isLoadingDevices
                              ? null
                              : () => controller.loadPairedDevices(),
                          icon: controller.isLoadingDevices
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.refresh_rounded),
                        ),
                      ],
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        'SPP / RFCOMM UUID 00001101-0000-1000-8000-00805F9B34FB',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (controller.pairedDevices.isEmpty &&
                        !controller.isLoadingDevices)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: Text(
                            l10n.noPairedDevicesMessage,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    else
                      Column(
                        children: controller.pairedDevices
                            .map(
                              (device) => _DeviceTile(
                                device: device,
                                isConnected: controller.isConnected &&
                                    controller.connectedDevice?.address ==
                                        device.address,
                                isBusyConnecting: controller.isBusyConnecting,
                                onConnect: () =>
                                    controller.connectToDevice(device),
                                onDisconnect: controller.disconnect,
                              ),
                            )
                            .toList(),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Collapsible Raw AT Console
            Card(
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                initiallyExpanded: _consoleExpanded,
                onExpansionChanged: (expanded) {
                  setState(() => _consoleExpanded = expanded);
                },
                leading: Icon(
                  Icons.terminal_rounded,
                  color: colors.primary,
                ),
                title: Text(
                  l10n.rawAtConsole,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(l10n.rawAtConsoleSubtitle),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: ['ATI', 'ATRV', '0100', 'ATDP', 'ATZ']
                                .map(
                                  (cmd) => ActionChip(
                                    label: Text(
                                      cmd,
                                      style: const TextStyle(
                                        fontFamily: 'monospace',
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    onPressed: controller.isConnected
                                        ? () => _sendConsoleCommand(cmd)
                                        : null,
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _cmdController,
                                textDirection: TextDirection.ltr,
                                textCapitalization:
                                    TextCapitalization.characters,
                                style: const TextStyle(fontFamily: 'monospace'),
                                decoration: InputDecoration(
                                  hintText: l10n.consoleHint,
                                  isDense: true,
                                  border: const OutlineInputBorder(),
                                ),
                                onSubmitted: (_) => _sendConsoleCommand(),
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              onPressed: controller.isSendingConsoleCommand
                                  ? null
                                  : () => _sendConsoleCommand(),
                              child: Text(l10n.sendButton),
                            ),
                            if (controller.consoleHistory.isNotEmpty) ...[
                              const SizedBox(width: 4),
                              IconButton(
                                tooltip: l10n.clearConsoleTooltip,
                                onPressed: controller.clearConsole,
                                icon: const Icon(Icons.delete_outline_rounded),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(
                            minHeight: 110,
                            maxHeight: 240,
                          ),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF070A0E),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color:
                                  colors.outlineVariant.withValues(alpha: 0.4),
                            ),
                          ),
                          child: controller.consoleHistory.isEmpty
                              ? Center(
                                  child: Text(
                                    controller.isConnected
                                        ? l10n.consoleReadyConnected
                                        : l10n.consoleConnectPrompt,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                )
                              : Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: ListView.separated(
                                    shrinkWrap: true,
                                    itemCount: controller.consoleHistory.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 8),
                                    itemBuilder: (context, index) {
                                      final entry =
                                          controller.consoleHistory[index];
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '> ${entry.command}',
                                            style: TextStyle(
                                              fontFamily: 'monospace',
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: colors.primary,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            entry.response,
                                            style: TextStyle(
                                              fontFamily: 'monospace',
                                              fontSize: 12,
                                              color: entry.isError
                                                  ? colors.error
                                                  : const Color(0xFF34D399),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ConnectionStatusBanner extends StatelessWidget {
  const _ConnectionStatusBanner({required this.controller});

  final ObdController controller;

  String _protocolLabel(ObdProtocol protocol, AppLocalizations l10n) {
    switch (protocol) {
      case ObdProtocol.auto:
        return l10n.protocolAutoLabel;
      case ObdProtocol.can11Bit500k:
        return l10n.protocolCanLabel;
      case ObdProtocol.kwpFastInit:
        return l10n.protocolKwpLabel;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    final Color accent;
    final IconData icon;
    final String headline;
    final String subtitle;

    switch (controller.connectionStatus) {
      case ObdConnectionStatus.connected:
        accent = const Color(0xFF34D399);
        icon = Icons.check_circle_rounded;
        headline = l10n.bannerConnected(
          controller.connectedDevice?.name ?? 'OBDII',
        );
        final proto = _protocolLabel(controller.selectedProtocol, l10n);
        subtitle = controller.adapterVersion != null
            ? '${controller.adapterVersion} • $proto'
            : proto;
      case ObdConnectionStatus.connecting:
      case ObdConnectionStatus.initializing:
        accent = colors.primary;
        icon = Icons.sync_rounded;
        headline = controller.connectionStatus == ObdConnectionStatus.connecting
            ? l10n.bannerOpeningSpp
            : l10n.bannerInitializing;
        subtitle = controller.statusMessage ?? l10n.pleaseWait;
      case ObdConnectionStatus.error:
        accent = colors.error;
        icon = Icons.error_outline_rounded;
        headline = l10n.bannerConnectionFailed;
        subtitle = controller.errorMessage ?? l10n.bannerUnableToReach;
      case ObdConnectionStatus.disconnected:
        accent = colors.onSurfaceVariant;
        icon = Icons.bluetooth_disabled_rounded;
        headline = l10n.bannerDisconnected;
        subtitle = l10n.bannerDisconnectedSubtitle;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          if (controller.isBusyConnecting)
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: accent),
            )
          else
            Icon(icon, color: accent, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  headline,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurface,
                  ),
                ),
              ],
            ),
          ),
          if (controller.isConnected)
            TextButton(
              onPressed: controller.disconnect,
              child: Text(l10n.disconnectButton),
            ),
        ],
      ),
    );
  }
}

class _DeviceTile extends StatelessWidget {
  const _DeviceTile({
    required this.device,
    required this.isConnected,
    required this.isBusyConnecting,
    required this.onConnect,
    required this.onDisconnect,
  });

  final BluetoothDeviceInfo device;
  final bool isConnected;
  final bool isBusyConnecting;
  final VoidCallback onConnect;
  final Future<void> Function() onDisconnect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final highlighted = device.isExactObdii || device.isLikelyObdAdapter;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isConnected
            ? const Color(0xFF34D399).withValues(alpha: 0.12)
            : highlighted
                ? colors.primary.withValues(alpha: 0.08)
                : colors.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isConnected
              ? const Color(0xFF34D399)
              : highlighted
                  ? colors.primary.withValues(alpha: 0.55)
                  : colors.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isConnected
              ? const Color(0xFF34D399).withValues(alpha: 0.2)
              : highlighted
                  ? colors.primary.withValues(alpha: 0.2)
                  : colors.surfaceContainerHighest,
          child: Icon(
            device.isExactObdii
                ? Icons.directions_car_filled_rounded
                : Icons.bluetooth_rounded,
            color: isConnected
                ? const Color(0xFF34D399)
                : highlighted
                    ? colors.primary
                    : colors.onSurfaceVariant,
          ),
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                device.name.isEmpty ? l10n.unknownDevice : device.name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (device.isExactObdii) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  l10n.elm327ObdiiBadge,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
        subtitle: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              device.address,
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
        trailing: isConnected
            ? OutlinedButton(
                onPressed: onDisconnect,
                child: Text(l10n.disconnectButton),
              )
            : FilledButton(
                onPressed: isBusyConnecting ? null : onConnect,
                child: Text(l10n.connectButton),
              ),
      ),
    );
  }
}

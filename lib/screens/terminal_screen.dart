import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../state/obd_controller.dart';

/// Dedicated raw ELM327 AT & OBD-II serial terminal tab.
class TerminalScreen extends StatefulWidget {
  const TerminalScreen({
    super.key,
    required this.controller,
    this.onNavigateToConnect,
  });

  final ObdController controller;
  final VoidCallback? onNavigateToConnect;

  @override
  State<TerminalScreen> createState() => _TerminalScreenState();
}

class _TerminalScreenState extends State<TerminalScreen> {
  final TextEditingController _cmdController = TextEditingController();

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

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header + Quick Commands Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.terminal_rounded,
                            size: 20,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.rawAtConsole,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  l10n.rawAtConsoleSubtitle,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (controller.consoleHistory.isNotEmpty)
                            IconButton(
                              tooltip: l10n.clearConsoleTooltip,
                              onPressed: controller.clearConsole,
                              icon: const Icon(Icons.delete_outline_rounded),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            'ATI',
                            'ATRV',
                            '0100',
                            'ATDP',
                            'ATZ',
                            '010C',
                            '03',
                            '07',
                          ]
                              .map(
                                (cmd) => ActionChip(
                                  visualDensity: VisualDensity.compact,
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
                      if (!controller.isConnected) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surfaceContainerHighest.withValues(
                              alpha: 0.45,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: 18,
                                color: colors.onSurfaceVariant,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  l10n.terminalConnectPrompt,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              if (widget.onNavigateToConnect != null)
                                TextButton(
                                  onPressed: widget.onNavigateToConnect,
                                  child: Text(l10n.goToConnect),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Full-height Terminal Output Buffer
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF070A0E),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: colors.outlineVariant.withValues(alpha: 0.4),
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
                            itemCount: controller.consoleHistory.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final entry = controller.consoleHistory[index];
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '> ${entry.command}',
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: colors.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  SelectableText(
                                    entry.response,
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 13,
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
              ),
              const SizedBox(height: 10),

              // Command Input Row
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _cmdController,
                      enabled: controller.isConnected,
                      textDirection: TextDirection.ltr,
                      textCapitalization: TextCapitalization.characters,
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
                  FilledButton.icon(
                    onPressed: !controller.isConnected ||
                            controller.isSendingConsoleCommand
                        ? null
                        : () => _sendConsoleCommand(),
                    icon: const Icon(Icons.send_rounded, size: 18),
                    label: Text(l10n.sendButton),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../state/obd_controller.dart';
import 'connect_screen.dart';
import 'dashboard_screen.dart';
import 'diagnostics_screen.dart';
import 'terminal_screen.dart';
import 'tutorial_screen.dart';

/// Top-level navigation shell coordinating the Connect, Live Dashboard, and
/// Diagnostics screens while managing sequential dashboard polling lifecycle
/// and runtime language switching.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.controller,
  });

  final ObdController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.controller.loadPairedDevices(requestPermissions: false);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      widget.controller.stopPolling();
    } else if (state == AppLifecycleState.resumed && _selectedIndex == 1) {
      widget.controller.startPolling();
    }
  }

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);

    if (index == 1) {
      widget.controller.startPolling();
    } else {
      widget.controller.stopPolling();
    }
  }

  void _handleLanguageSelection(String value) {
    switch (value) {
      case 'en':
        widget.controller.setLocale(const Locale('en'));
      case 'ar':
        widget.controller.setLocale(const Locale('ar'));
      default:
        widget.controller.setLocale(null);
    }
  }

  void _openTutorial() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TutorialScreen(
          onLaunchDemo: () async {
            await widget.controller.setDemoMode(true);
            if (widget.controller.pairedDevices.isNotEmpty) {
              await widget.controller.connectToDevice(
                widget.controller.pairedDevices.first,
              );
              _selectTab(1);
            }
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.controller.stopPolling();
    super.dispose();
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
        final selectedLangKey =
            controller.localeOverride?.languageCode ?? 'system';

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                const Icon(Icons.directions_car_filled_rounded, size: 22),
                const SizedBox(width: 8),
                Text(
                  l10n.appTitle,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: l10n.tutorialTooltip,
                icon: const Icon(Icons.help_outline_rounded),
                onPressed: _openTutorial,
              ),
              PopupMenuButton<String>(
                tooltip: l10n.languageTooltip,
                icon: const Icon(Icons.translate_rounded),
                initialValue: selectedLangKey,
                onSelected: _handleLanguageSelection,
                itemBuilder: (context) => [
                  PopupMenuItem<String>(
                    value: 'system',
                    child: _LanguageMenuItem(
                      label: l10n.languageSystem,
                      selected: selectedLangKey == 'system',
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'en',
                    child: _LanguageMenuItem(
                      label: l10n.languageEnglish,
                      selected: selectedLangKey == 'en',
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'ar',
                    child: _LanguageMenuItem(
                      label: l10n.languageArabic,
                      selected: selectedLangKey == 'ar',
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: Chip(
                  visualDensity: VisualDensity.compact,
                  avatar: Icon(
                    controller.isConnected
                        ? Icons.circle
                        : Icons.circle_outlined,
                    size: 12,
                    color: controller.isConnected
                        ? const Color(0xFF34D399)
                        : colors.onSurfaceVariant,
                  ),
                  label: Text(
                    controller.isConnected
                        ? (controller.demoMode
                            ? l10n.statusDemoActive
                            : controller.connectedDevice?.name ??
                                l10n.statusConnected)
                        : l10n.statusOffline,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: IndexedStack(
            index: _selectedIndex,
            children: [
              ConnectScreen(controller: controller),
              DashboardScreen(
                controller: controller,
                onNavigateToConnect: () => _selectTab(0),
              ),
              DiagnosticsScreen(
                controller: controller,
                onNavigateToConnect: () => _selectTab(0),
              ),
              TerminalScreen(
                controller: controller,
                onNavigateToConnect: () => _selectTab(0),
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _selectTab,
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.bluetooth_searching_rounded),
                selectedIcon: const Icon(Icons.bluetooth_connected_rounded),
                label: l10n.navConnect,
              ),
              NavigationDestination(
                icon: const Icon(Icons.speed_outlined),
                selectedIcon: const Icon(Icons.speed_rounded),
                label: l10n.navDashboard,
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: controller.totalDtcCount > 0,
                  label: Text('${controller.totalDtcCount}'),
                  child: const Icon(Icons.warning_amber_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: controller.totalDtcCount > 0,
                  label: Text('${controller.totalDtcCount}'),
                  child: const Icon(Icons.warning_amber_rounded),
                ),
                label: l10n.navDiagnostics,
              ),
              NavigationDestination(
                icon: const Icon(Icons.terminal_outlined),
                selectedIcon: const Icon(Icons.terminal_rounded),
                label: l10n.navTerminal,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LanguageMenuItem extends StatelessWidget {
  const _LanguageMenuItem({
    required this.label,
    required this.selected,
  });

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          selected ? Icons.check_rounded : Icons.circle_outlined,
          size: 16,
          color: selected ? Theme.of(context).colorScheme.primary : null,
        ),
        const SizedBox(width: 10),
        Text(label),
      ],
    );
  }
}

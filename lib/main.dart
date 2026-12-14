import 'package:flutter/material.dart';

import 'l10n/app_localizations.dart';
import 'screens/home_shell.dart';
import 'state/obd_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ObdrixApp());
}

/// Root Material 3 dark-themed OBD-II car diagnostic application supporting
/// English and Arabic (RTL) localization.
class ObdrixApp extends StatefulWidget {
  const ObdrixApp({
    super.key,
    this.controller,
  });

  final ObdController? controller;

  @override
  State<ObdrixApp> createState() => _ObdrixAppState();
}

class _ObdrixAppState extends State<ObdrixApp> {
  late final ObdController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? ObdController();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF22D3EE),
      brightness: Brightness.dark,
      surface: const Color(0xFF0B0F14),
    );

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
          debugShowCheckedModeBanner: false,
          locale: _controller.localeOverride,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          themeMode: ThemeMode.dark,
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: colorScheme,
            scaffoldBackgroundColor: const Color(0xFF0B0F14),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF0F151D),
              surfaceTintColor: Colors.transparent,
              elevation: 0,
            ),
            cardTheme: CardThemeData(
              color: const Color(0xFF131B24),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.28),
                ),
              ),
            ),
            navigationBarTheme: const NavigationBarThemeData(
              backgroundColor: Color(0xFF0F151D),
              surfaceTintColor: Colors.transparent,
            ),
          ),
          home: HomeShell(controller: _controller),
        );
      },
    );
  }
}

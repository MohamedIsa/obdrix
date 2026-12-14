import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// Beginner-friendly step-by-step guide explaining how to pair an ELM327
/// adapter, interpret live gauges, scan/clear DTCs, and use Demo Simulator Mode.
class TutorialScreen extends StatelessWidget {
  const TutorialScreen({
    super.key,
    this.onLaunchDemo,
  });

  final Future<void> Function()? onLaunchDemo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;

    final steps = [
      (
        icon: Icons.usb_rounded,
        color: colors.primary,
        title: l10n.tutorialStep1Title,
        body: l10n.tutorialStep1Body,
      ),
      (
        icon: Icons.bluetooth_connected_rounded,
        color: const Color(0xFF60A5FA),
        title: l10n.tutorialStep2Title,
        body: l10n.tutorialStep2Body,
      ),
      (
        icon: Icons.speed_rounded,
        color: const Color(0xFF34D399),
        title: l10n.tutorialStep3Title,
        body: l10n.tutorialStep3Body,
      ),
      (
        icon: Icons.warning_amber_rounded,
        color: const Color(0xFFFBBF24),
        title: l10n.tutorialStep4Title,
        body: l10n.tutorialStep4Body,
      ),
      (
        icon: Icons.memory_rounded,
        color: const Color(0xFFA78BFA),
        title: l10n.tutorialStep5Title,
        body: l10n.tutorialStep5Body,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.tutorialTitle,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: colors.primary.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.school_rounded, color: colors.primary, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.tutorialIntro,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ...steps.map(
            (step) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: step.color.withValues(alpha: 0.16),
                      child: Icon(step.icon, color: step.color, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            step.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            step.body,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.45,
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
          const SizedBox(height: 8),
          if (onLaunchDemo != null)
            FilledButton.icon(
              onPressed: () async {
                Navigator.of(context).pop();
                await onLaunchDemo!();
              },
              icon: const Icon(Icons.play_circle_outline_rounded),
              label: Text(l10n.tutorialTryDemoButton),
            ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.tutorialGotItButton),
          ),
        ],
      ),
    );
  }
}

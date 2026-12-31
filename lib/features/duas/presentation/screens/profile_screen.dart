import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/aera_pill_badge.dart';
import '../controllers/duas_controller.dart';
import '../controllers/favourites_controller.dart';
import '../controllers/preferences_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(preferencesControllerProvider);
    final prefsCtrl = ref.read(preferencesControllerProvider.notifier);
    final duasCount = ref.watch(duasControllerProvider).value?.length ?? 0;
    final savedCount = ref.watch(favouritesControllerProvider).value?.length ?? 0;

    return Scaffold(
      backgroundColor: AppColors.porcelain,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Text('Profile', style: AppTypography.headlineLg()),
            const SizedBox(height: 2),
            Text(
              'Reading preferences and library info.',
              style: AppTypography.bodySm(),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'DUAS LOADED',
                    value: duasCount.toString().padLeft(2, '0'),
                    accent: AppColors.emeraldMint,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: 'SAVED',
                    value: savedCount.toString().padLeft(2, '0'),
                    accent: AppColors.marigold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text('READING LAYERS', style: AppTypography.monoXs()),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.deepInk, width: 1),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text('Arabic Script', style: AppTypography.bodyMd(fontWeight: FontWeight.w600)),
                    subtitle: Text('Original RTL with full diacritics', style: AppTypography.bodySm()),
                    value: prefs.showArabic,
                    activeThumbColor: AppColors.electricCobalt,
                    onChanged: (_) => prefsCtrl.toggleArabic(),
                  ),
                  const Divider(),
                  SwitchListTile(
                    title: Text('Transliteration', style: AppTypography.bodyMd(fontWeight: FontWeight.w600)),
                    subtitle: Text('Phonetic pronunciation guide', style: AppTypography.bodySm()),
                    value: prefs.showTransliteration,
                    activeThumbColor: AppColors.electricCobalt,
                    onChanged: (_) => prefsCtrl.toggleTransliteration(),
                  ),
                  const Divider(),
                  SwitchListTile(
                    title: Text('English Translation', style: AppTypography.bodyMd(fontWeight: FontWeight.w600)),
                    subtitle: Text('Clear everyday meaning', style: AppTypography.bodySm()),
                    value: prefs.showTranslation,
                    activeThumbColor: AppColors.electricCobalt,
                    onChanged: (_) => prefsCtrl.toggleTranslation(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Text('TEXT SIZE', style: AppTypography.monoXs()),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.deepInk, width: 1),
              ),
              child: Row(
                children: [
                  Text('A-', style: AppTypography.monoSm()),
                  Expanded(
                    child: Slider(
                      value: prefs.textScale,
                      min: 0.85,
                      max: 1.35,
                      divisions: 5,
                      activeColor: AppColors.electricCobalt,
                      onChanged: prefsCtrl.setTextScale,
                    ),
                  ),
                  Text('A+', style: AppTypography.monoSm()),
                ],
              ),
            ),
            const SizedBox(height: 22),
            OutlinedButton.icon(
              onPressed: () async {
                await prefsCtrl.resetOnboarding();
                if (!context.mounted) return;
                context.go(AppRoutes.onboardingPath);
              },
              icon: const Icon(Icons.replay_rounded, size: 18),
              label: const Text('Replay Onboarding'),
            ),
            const SizedBox(height: 18),
            const Center(
              child: AeraPillBadge(
                label: 'DUA · AERA NEO-SWISS v1.0',
                backgroundColor: AppColors.surfaceLow,
                mono: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accent,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.deepInk, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.monoXs(color: AppColors.deepInk)),
          const SizedBox(height: 6),
          Text(value, style: AppTypography.headlineLg()),
        ],
      ),
    );
  }
}

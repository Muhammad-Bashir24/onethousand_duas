import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/aera_pill_badge.dart';
import '../controllers/preferences_controller.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _pageIndex = 0;

  static const int _totalPages = 5;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(preferencesControllerProvider.notifier).completeOnboarding();
    if (!mounted) return;
    context.go(AppRoutes.homePath);
  }

  void _next() {
    if (_pageIndex < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: const Cubic(0.22, 1, 0.36, 1),
      );
    } else {
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isFinal = _pageIndex == _totalPages - 1;

    return Scaffold(
      backgroundColor: AppColors.porcelain,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              if (!isFinal)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: List.generate(4, (i) {
                        final active = i == _pageIndex;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.only(right: 6),
                          width: active ? 28 : 10,
                          height: 5,
                          decoration: BoxDecoration(
                            color: active || i < _pageIndex
                                ? AppColors.deepInk
                                : AppColors.subtleBorder,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        );
                      }),
                    ),
                    TextButton(
                      onPressed: _finish,
                      child: Text(
                        'Skip',
                        style: AppTypography.labelMd(color: AppColors.mutedSlate),
                      ),
                    ),
                  ],
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('DUA', style: AppTypography.headlineMd()),
                    Text(
                      'READY TO BEGIN',
                      style: AppTypography.monoXs(color: AppColors.mutedSlate),
                    ),
                  ],
                ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (index) => setState(() => _pageIndex = index),
                  children: const [
                    _OnboardingScrollWrap(child: _DiscoverStep()),
                    _OnboardingScrollWrap(child: _SwipeStep()),
                    _OnboardingScrollWrap(child: _UnderstandStep()),
                    _OnboardingScrollWrap(child: _LanguageStep()),
                    _OnboardingScrollWrap(child: _FinalWelcomeStep()),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (!isFinal)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '0${_pageIndex + 1} / 04',
                      style: AppTypography.monoSm(color: AppColors.mutedSlate),
                    ),
                    ElevatedButton(
                      onPressed: _next,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_pageIndex == 3 ? 'Continue' : 'Next'),
                          const SizedBox(width: 6),
                          const Icon(Icons.arrow_forward_rounded, size: 16),
                        ],
                      ),
                    ),
                  ],
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _finish,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Start exploring'),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded, size: 18),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingScrollWrap extends StatelessWidget {
  const _OnboardingScrollWrap({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: child,
      ),
    );
  }
}

class _DiscoverStep extends StatelessWidget {
  const _DiscoverStep();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.emeraldMint,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.deepInk, width: 1),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const AeraPillBadge(
                    label: '1,000+ DUAS',
                    backgroundColor: AppColors.white,
                    mono: true,
                  ),
                  Text(
                    'CURATED LIBRARY',
                    style: AppTypography.monoXs(color: AppColors.deepInk),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1.5,
                children: const [
                  _MiniCategoryTile(icon: Icons.wb_sunny_outlined, label: 'Morning'),
                  _MiniCategoryTile(icon: Icons.shield_outlined, label: 'Protection'),
                  _MiniCategoryTile(icon: Icons.favorite_border_rounded, label: 'Gratitude'),
                  _MiniCategoryTile(icon: Icons.nights_stay_outlined, label: 'Evening'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text(
          'Words that\nbring you closer.',
          style: AppTypography.headlineLg().copyWith(fontSize: 30, height: 1.15),
        ),
        const SizedBox(height: 10),
        Text(
          'Discover meaningful Duas for every moment of your life.',
          style: AppTypography.bodyLg(color: AppColors.mutedSlate),
        ),
      ],
    );
  }
}

class _MiniCategoryTile extends StatelessWidget {
  const _MiniCategoryTile({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.deepInk, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, size: 20, color: AppColors.deepInk),
          Text(label, style: AppTypography.headlineSm()),
        ],
      ),
    );
  }
}

class _SwipeStep extends StatelessWidget {
  const _SwipeStep();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 270,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              Positioned(
                top: 22,
                left: 16,
                right: 16,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.emeraldMint,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.deepInk, width: 1),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                left: 8,
                right: 8,
                bottom: 10,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.marigold,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.deepInk, width: 1),
                  ),
                ),
              ),
              Positioned.fill(
                bottom: 22,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.deepInk, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const AeraPillBadge(
                            label: 'Morning Duas',
                            backgroundColor: AppColors.marigold,
                          ),
                          Text('01 / 1000', style: AppTypography.monoXs()),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text('Words Heavy on the Scale', style: AppTypography.headlineSm()),
                      const Divider(height: 20),
                      Expanded(
                        child: Center(
                          child: Directionality(
                            textDirection: TextDirection.rtl,
                            child: Text(
                              'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
                              textAlign: TextAlign.right,
                              style: AppTypography.arabicLg(),
                            ),
                          ),
                        ),
                      ),
                      const Divider(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('← PREVIOUS', style: AppTypography.monoXs()),
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: AppColors.marigold,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.deepInk, width: 1),
                            ),
                            child: const Icon(Icons.swipe_rounded, size: 16, color: AppColors.deepInk),
                          ),
                          Text('NEXT →', style: AppTypography.monoXs()),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text(
          'A new Dua, one\nswipe away.',
          style: AppTypography.headlineLg().copyWith(fontSize: 30, height: 1.15),
        ),
        const SizedBox(height: 10),
        Text(
          'Explore a beautiful collection of supplications, one card at a time.',
          style: AppTypography.bodyLg(color: AppColors.mutedSlate),
        ),
      ],
    );
  }
}

class _UnderstandStep extends StatelessWidget {
  const _UnderstandStep();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.deepInk, width: 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: const BoxDecoration(
                  color: AppColors.vermilionCoral,
                  border: Border(bottom: BorderSide(color: AppColors.deepInk, width: 1)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Good in Both Worlds', style: AppTypography.labelMd()),
                    Text('QURAN 2:201', style: AppTypography.monoXs(color: AppColors.deepInk)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('01 · ARABIC', style: AppTypography.monoXs()),
                    const SizedBox(height: 6),
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
                          textAlign: TextAlign.right,
                          style: AppTypography.arabicLg(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Container(
                color: AppColors.porcelain,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('02 · TRANSLITERATION', style: AppTypography.monoXs()),
                    const SizedBox(height: 4),
                    Text(
                      "Rabbana atina fid-dunya hasanatan wa fil-akhirati hasanatan wa qina 'adhaban-nar.",
                      style: AppTypography.bodySm(
                        color: AppColors.deepInk,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('03 · ENGLISH MEANING', style: AppTypography.monoXs()),
                    const SizedBox(height: 4),
                    Text(
                      'Our Lord, give us in this world that which is good and in the Hereafter that which is good.',
                      style: AppTypography.bodySm(color: AppColors.mutedSlate),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text(
          'Understand every word.',
          style: AppTypography.headlineLg().copyWith(fontSize: 30, height: 1.15),
        ),
        const SizedBox(height: 10),
        Text(
          'Read the original Arabic, follow the transliteration and understand the English meaning.',
          style: AppTypography.bodyLg(color: AppColors.mutedSlate),
        ),
      ],
    );
  }
}

class _LanguageStep extends ConsumerWidget {
  const _LanguageStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(preferencesControllerProvider);
    final controller = ref.read(preferencesControllerProvider.notifier);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose your\nreading language.',
          style: AppTypography.headlineLg().copyWith(fontSize: 30, height: 1.15),
        ),
        const SizedBox(height: 10),
        Text(
          'Select how you would like to experience your Duas.',
          style: AppTypography.bodyLg(color: AppColors.mutedSlate),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.electricCobalt, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const AeraPillBadge(
                    label: 'Recommended · Selected',
                    backgroundColor: AppColors.white,
                    borderColor: AppColors.electricCobalt,
                    textColor: AppColors.electricCobalt,
                  ),
                  const Icon(Icons.check_circle_outline_rounded, color: AppColors.electricCobalt),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Arabic + English + Transliteration',
                style: AppTypography.headlineMd(),
              ),
              const Divider(height: 24),
              _LayerToggleRow(
                title: 'Arabic Script',
                subtitle: 'Original RTL with full diacritics',
                trailing: 'العربية',
                value: prefs.showArabic,
                onChanged: (_) => controller.toggleArabic(),
              ),
              const SizedBox(height: 10),
              _LayerToggleRow(
                title: 'Transliteration',
                subtitle: 'Phonetic pronunciation guide',
                trailing: 'Aa',
                value: prefs.showTransliteration,
                onChanged: (_) => controller.toggleTransliteration(),
              ),
              const SizedBox(height: 10),
              _LayerToggleRow(
                title: 'English Translation',
                subtitle: 'Clear everyday meaning',
                trailing: 'EN',
                value: prefs.showTranslation,
                onChanged: (_) => controller.toggleTranslation(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'You can adjust display layers anytime in Profile.',
          style: AppTypography.bodySm(),
        ),
      ],
    );
  }
}

class _LayerToggleRow extends StatelessWidget {
  const _LayerToggleRow({
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final String trailing;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: value ? AppColors.porcelain : AppColors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: value ? AppColors.subtleBorder : AppColors.subtleBorder,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.labelMd()),
                  Text(subtitle, style: AppTypography.bodySm()),
                ],
              ),
            ),
            Text(
              trailing,
              style: AppTypography.labelMd(
                color: value ? AppColors.deepInk : AppColors.mutedSlate,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              value ? Icons.check_circle_rounded : Icons.circle_outlined,
              size: 18,
              color: value ? AppColors.electricCobalt : AppColors.mutedSlate,
            ),
          ],
        ),
      ),
    );
  }
}

class _FinalWelcomeStep extends StatelessWidget {
  const _FinalWelcomeStep();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 170,
          child: Stack(
            children: [
              Positioned(
                left: 20,
                right: 0,
                top: 24,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.vermilionCoral,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.deepInk, width: 1),
                  ),
                ),
              ),
              Positioned(
                left: 10,
                right: 10,
                top: 12,
                bottom: 12,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.marigold,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.deepInk, width: 1),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 20,
                top: 0,
                bottom: 24,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.emeraldMint,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.deepInk, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const AeraPillBadge(
                            label: '1,000+ DUAS',
                            backgroundColor: AppColors.white,
                            mono: true,
                          ),
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: AppColors.deepInk,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Directionality(
                          textDirection: TextDirection.rtl,
                          child: Text(
                            'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                            style: AppTypography.arabicLg(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text(
          'Make remembrance\npart of your day.',
          style: AppTypography.headlineLg().copyWith(fontSize: 30, height: 1.15),
        ),
        const SizedBox(height: 10),
        Text(
          'Your collection of meaningful Duas is ready whenever you need it.',
          style: AppTypography.bodyLg(color: AppColors.mutedSlate),
        ),
      ],
    );
  }
}

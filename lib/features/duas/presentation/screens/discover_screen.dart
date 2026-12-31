import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/aera_icon_button.dart';
import '../../../../core/widgets/aera_pill_badge.dart';
import '../../domain/entities/dua.dart';
import '../controllers/deck_controller.dart';
import '../controllers/duas_controller.dart';

class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  static const _browseCategories = [
    (label: 'Morning Duas', icon: Icons.wb_sunny_outlined, color: AppColors.marigold),
    (label: 'Evening Duas', icon: Icons.nights_stay_outlined, color: AppColors.white),
    (label: 'Protection', icon: Icons.shield_outlined, color: AppColors.emeraldMint),
    (label: 'Forgiveness', icon: Icons.volunteer_activism_outlined, color: AppColors.vermilionCoral),
    (label: 'Trust', icon: Icons.favorite_border_rounded, color: AppColors.white),
    (label: 'Sleep & Waking', icon: Icons.bedtime_outlined, color: AppColors.primaryContainer),
    (label: 'Guidance', icon: Icons.explore_outlined, color: AppColors.emeraldMint),
    (label: 'Remembrance', icon: Icons.auto_awesome_outlined, color: AppColors.marigold),
  ];

  static const _collections = [
    (title: 'Duas for Everyday Life', subtitle: 'Essential supplications from waking to sleep.', badge: '32 DUAS', color: AppColors.emeraldMint),
    (title: 'Duas for Difficult Moments', subtitle: 'Comfort, patience, and relief in hardship.', badge: '18 DUAS', color: AppColors.vermilionCoral),
    (title: 'Daily Remembrance', subtitle: 'Short, consistent adhkar for the tongue.', badge: '24 DUAS', color: AppColors.marigold),
    (title: 'Duas for Protection', subtitle: 'Seeking refuge and safety morning and night.', badge: '20 DUAS', color: AppColors.emeraldMint),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final duasAsync = ref.watch(duasControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.porcelain,
      body: SafeArea(
        bottom: false,
        child: duasAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.electricCobalt),
          ),
          error: (error, _) => Center(child: Text(error.toString())),
          data: (duas) {
            final featured = duas.length > 1 ? duas[1] : (duas.isNotEmpty ? duas.first : null);
            final recommended = duas.length > 4
                ? [duas[2], duas[4]]
                : duas.take(2).toList(growable: false);

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Discover', style: AppTypography.headlineLg()),
                                const SizedBox(height: 2),
                                Text(
                                  'Find the right Dua for every moment.',
                                  style: AppTypography.bodySm(),
                                ),
                              ],
                            ),
                          ),
                          AeraIconButton(
                            icon: Icons.search_rounded,
                            onPressed: () => context.push(AppRoutes.searchPath),
                            borderColor: AppColors.subtleBorder,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Search bar trigger
                      InkWell(
                        onTap: () => context.push(AppRoutes.searchPath),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AppColors.deepInk, width: 1),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.search_rounded, size: 18, color: AppColors.deepInk),
                              const SizedBox(width: 10),
                              Text(
                                'Search Duas, topics or occasions.',
                                style: AppTypography.bodyMd(color: AppColors.mutedSlate),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (featured != null) ...[
                        const SizedBox(height: 22),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('FEATURED DUA', style: AppTypography.monoXs()),
                            Text('DAILY PICK', style: AppTypography.monoXs()),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _FeaturedDuaCard(
                          dua: featured,
                          onExplore: () {
                            final idx = duas.indexOf(featured);
                            ref.read(deckControllerProvider.notifier)
                              ..selectCategory(DeckState.allCategories)
                              ..jumpToIndex(idx < 0 ? 0 : idx);
                            context.go(AppRoutes.homePath);
                          },
                          onTap: () => context.push(AppRoutes.readingLocation(featured.id)),
                        ),
                      ],
                      const SizedBox(height: 26),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Browse Categories', style: AppTypography.headlineMd()),
                          TextButton(
                            onPressed: () => context.push(AppRoutes.categoriesPath),
                            child: Text(
                              'View all',
                              style: AppTypography.labelMd(color: AppColors.electricCobalt),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 1.65,
                        children: _browseCategories.map((cat) {
                          return InkWell(
                            onTap: () {
                              ref.read(deckControllerProvider.notifier).selectCategory(cat.label);
                              context.go(AppRoutes.homePath);
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: cat.color,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.deepInk, width: 1),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Icon(cat.icon, size: 20, color: AppColors.deepInk),
                                  Text(
                                    cat.label,
                                    style: AppTypography.headlineSm(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 26),
                      Text('Popular Collections', style: AppTypography.headlineMd()),
                      const SizedBox(height: 12),
                      ..._collections.map(
                        (col) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InkWell(
                            onTap: () => context.push(AppRoutes.searchPath),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.deepInk, width: 1),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(col.title, style: AppTypography.headlineSm()),
                                        const SizedBox(height: 4),
                                        Text(col.subtitle, style: AppTypography.bodySm()),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  AeraPillBadge(
                                    label: col.badge,
                                    backgroundColor: col.color,
                                    mono: true,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (recommended.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        Text('Recommended Duas', style: AppTypography.headlineMd()),
                        const SizedBox(height: 12),
                        ...recommended.map(
                          (dua) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _RecommendedCard(
                              dua: dua,
                              onTap: () => context.push(AppRoutes.readingLocation(dua.id)),
                            ),
                          ),
                        ),
                      ],
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _FeaturedDuaCard extends StatelessWidget {
  const _FeaturedDuaCard({
    required this.dua,
    required this.onExplore,
    required this.onTap,
  });

  final Dua dua;
  final VoidCallback onExplore;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.deepInk, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AeraPillBadge(
                  label: dua.category ?? 'Featured',
                  backgroundColor: AppColors.accentForCategory(dua.category),
                ),
                Text(dua.reference ?? '', style: AppTypography.monoXs()),
              ],
            ),
            const SizedBox(height: 14),
            Text(dua.displayTitle, style: AppTypography.headlineMd()),
            const Divider(height: 22),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                dua.arabic,
                textAlign: TextAlign.right,
                style: AppTypography.arabicLg(),
              ),
            ),
            const Divider(height: 22),
            Text(dua.translation, style: AppTypography.bodySm()),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onExplore,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Explore in Deck'),
                    SizedBox(width: 6),
                    Icon(Icons.arrow_forward_rounded, size: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecommendedCard extends StatelessWidget {
  const _RecommendedCard({required this.dua, required this.onTap});

  final Dua dua;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.deepInk, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AeraPillBadge(
                  label: dua.category ?? 'Dua',
                  backgroundColor: AppColors.accentForCategory(dua.category),
                ),
                Text(dua.reference ?? '', style: AppTypography.monoXs()),
              ],
            ),
            const SizedBox(height: 12),
            Text(dua.displayTitle, style: AppTypography.headlineSm()),
            const SizedBox(height: 10),
            Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                dua.arabic,
                textAlign: TextAlign.right,
                style: AppTypography.arabicLg(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

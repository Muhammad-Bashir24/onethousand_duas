import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/aera_icon_button.dart';
import '../../../../core/widgets/aera_pill_badge.dart';
import '../../domain/entities/dua.dart';
import '../controllers/duas_controller.dart';
import '../controllers/favourites_controller.dart';

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final duas = ref.watch(duasControllerProvider).value ?? const <Dua>[];
    final favourites = ref.watch(favouritesControllerProvider).value ?? const <String>{};
    final savedDuas = duas.where((d) => favourites.contains(d.id)).toList(growable: false);

    return Scaffold(
      backgroundColor: AppColors.porcelain,
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Saved', style: AppTypography.headlineLg()),
              const SizedBox(height: 2),
              Text(
                '${savedDuas.length.toString().padLeft(2, '0')} BOOKMARKED DUAS',
                style: AppTypography.monoXs(),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: savedDuas.isEmpty
                    ? Center(
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.deepInk, width: 1),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const AeraPillBadge(
                                label: 'NO SAVED DUAS',
                                backgroundColor: AppColors.surfaceLow,
                                mono: true,
                              ),
                              const SizedBox(height: 14),
                              Text('Your bookmarks appear here',
                                  style: AppTypography.headlineMd(),
                                  textAlign: TextAlign.center),
                              const SizedBox(height: 8),
                              Text(
                                'Tap the bookmark icon on any Dua card to save it for quick access.',
                                style: AppTypography.bodySm(),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 18),
                              ElevatedButton(
                                onPressed: () => context.go(AppRoutes.homePath),
                                child: const Text('Explore Deck'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 24),
                        itemCount: savedDuas.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final dua = savedDuas[index];
                          return InkWell(
                            onTap: () => context.push(AppRoutes.readingLocation(dua.id)),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.all(16),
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
                                        label: dua.category ?? 'Dua',
                                        backgroundColor:
                                            AppColors.accentForCategory(dua.category),
                                      ),
                                      AeraIconButton(
                                        icon: Icons.bookmark_rounded,
                                        size: 36,
                                        iconSize: 18,
                                        backgroundColor: AppColors.primaryContainer,
                                        borderColor: AppColors.electricCobalt,
                                        iconColor: AppColors.electricCobalt,
                                        onPressed: () => ref
                                            .read(favouritesControllerProvider.notifier)
                                            .toggle(dua.id),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(dua.displayTitle, style: AppTypography.headlineSm()),
                                  const Divider(height: 20),
                                  Directionality(
                                    textDirection: TextDirection.rtl,
                                    child: Text(
                                      dua.arabic,
                                      textAlign: TextAlign.right,
                                      style: AppTypography.arabicLg(),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(dua.translation, style: AppTypography.bodySm()),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

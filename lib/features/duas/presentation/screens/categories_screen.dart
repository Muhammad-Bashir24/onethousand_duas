import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/aera_icon_button.dart';
import '../controllers/deck_controller.dart';
import '../controllers/duas_controller.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final duas = ref.watch(duasControllerProvider).value ?? const [];
    final counts = <String, int>{};
    for (final dua in duas) {
      final key = dua.category ?? 'General';
      counts[key] = (counts[key] ?? 0) + 1;
    }
    final entries = counts.entries.toList();

    return Scaffold(
      backgroundColor: AppColors.porcelain,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AeraIconButton(
                    icon: Icons.arrow_back_rounded,
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('All Categories', style: AppTypography.headlineMd()),
                        Text(
                          '${entries.length} CATEGORIES',
                          style: AppTypography.monoXs(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.35,
                  ),
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    final bg = AppColors.accentForCategory(entry.key);
                    return InkWell(
                      onTap: () {
                        ref.read(deckControllerProvider.notifier).selectCategory(entry.key);
                        context.go(AppRoutes.homePath);
                      },
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.deepInk, width: 1),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${entry.value.toString().padLeft(2, '0')} DUAS',
                              style: AppTypography.monoXs(color: AppColors.deepInk),
                            ),
                            Text(
                              entry.key,
                              style: AppTypography.headlineSm(),
                            ),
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

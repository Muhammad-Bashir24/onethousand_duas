import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/aera_icon_button.dart';
import '../../../../core/widgets/aera_pill_badge.dart';
import '../controllers/deck_controller.dart';
import '../controllers/duas_controller.dart';
import '../controllers/favourites_controller.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _queryController = TextEditingController();
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final duasAsync = ref.watch(duasControllerProvider);
    final favourites = ref.watch(favouritesControllerProvider).value ?? const <String>{};
    final query = _queryController.text.trim().toLowerCase();

    return Scaffold(
      backgroundColor: AppColors.porcelain,
      body: SafeArea(
        child: duasAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.electricCobalt),
          ),
          error: (error, _) => Center(child: Text(error.toString())),
          data: (allDuas) {
            final matches = allDuas.where((dua) {
              final catOk = _selectedCategory == 'All' || dua.category == _selectedCategory;
              if (!catOk) return false;
              if (query.isEmpty) return true;
              return (dua.title?.toLowerCase().contains(query) ?? false) ||
                  dua.arabic.toLowerCase().contains(query) ||
                  dua.translation.toLowerCase().contains(query) ||
                  (dua.transliteration?.toLowerCase().contains(query) ?? false) ||
                  (dua.reference?.toLowerCase().contains(query) ?? false) ||
                  (dua.category?.toLowerCase().contains(query) ?? false) ||
                  dua.tags.any((t) => t.toLowerCase().contains(query));
            }).toList(growable: false);

            final categories = <String>{
              'All',
              ...allDuas.map((d) => d.category).whereType<String>(),
            }.toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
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
                                Text('Search Duas', style: AppTypography.headlineMd()),
                                Text(
                                  '${matches.length.toString().padLeft(2, '0')} RESULTS',
                                  style: AppTypography.monoXs(),
                                ),
                              ],
                            ),
                          ),
                          AeraPillBadge(
                            label: 'Categories',
                            backgroundColor: AppColors.white,
                            onTap: () => context.push(AppRoutes.categoriesPath),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _queryController,
                        onChanged: (_) => setState(() {}),
                        autofocus: false,
                        style: AppTypography.bodyMd(),
                        decoration: InputDecoration(
                          hintText: 'Search titles, Arabic, translation, source…',
                          hintStyle: AppTypography.bodyMd(color: AppColors.mutedSlate),
                          filled: true,
                          fillColor: AppColors.white,
                          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.deepInk),
                          suffixIcon: _queryController.text.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.close_rounded, color: AppColors.deepInk),
                                  onPressed: () => setState(() => _queryController.clear()),
                                ),
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(999),
                            borderSide: const BorderSide(color: AppColors.deepInk, width: 1),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(999),
                            borderSide: const BorderSide(color: AppColors.deepInk, width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(999),
                            borderSide: const BorderSide(color: AppColors.electricCobalt, width: 1.5),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: categories.map((cat) {
                            final selected = cat == _selectedCategory;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: AeraPillBadge(
                                label: cat == 'All' ? 'All (${matches.length})' : cat,
                                backgroundColor: selected
                                    ? AppColors.electricCobalt
                                    : AppColors.white,
                                borderColor: selected
                                    ? AppColors.electricCobalt
                                    : AppColors.deepInk,
                                textColor: selected ? AppColors.white : AppColors.deepInk,
                                onTap: () => setState(() => _selectedCategory = cat),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Expanded(
                  child: matches.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('No matching duas', style: AppTypography.headlineMd()),
                                const SizedBox(height: 6),
                                Text(
                                  'Try another keyword or clear your category filter.',
                                  style: AppTypography.bodySm(),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                OutlinedButton(
                                  onPressed: () {
                                    setState(() {
                                      _queryController.clear();
                                      _selectedCategory = 'All';
                                    });
                                  },
                                  child: const Text('Clear Filters'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(20),
                          itemCount: matches.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final dua = matches[index];
                            final saved = favourites.contains(dua.id);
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
                                        Text(dua.reference ?? '', style: AppTypography.monoXs()),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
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
                                    const SizedBox(height: 10),
                                    if (dua.transliteration != null)
                                      Text(
                                        dua.transliteration!,
                                        style: AppTypography.bodySm(
                                          color: AppColors.mutedSlate,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    const SizedBox(height: 6),
                                    Text(dua.translation, style: AppTypography.bodySm()),
                                    const SizedBox(height: 12),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        InkWell(
                                          onTap: () {
                                            final deckIdx = allDuas.indexOf(dua);
                                            ref.read(deckControllerProvider.notifier)
                                              ..selectCategory(DeckState.allCategories)
                                              ..jumpToIndex(deckIdx < 0 ? 0 : deckIdx);
                                            context.go(AppRoutes.homePath);
                                          },
                                          child: Text(
                                            'Open in Deck →',
                                            style: AppTypography.labelMd(
                                              color: AppColors.electricCobalt,
                                            ),
                                          ),
                                        ),
                                        AeraIconButton(
                                          icon: saved
                                              ? Icons.bookmark_rounded
                                              : Icons.bookmark_border_rounded,
                                          size: 36,
                                          iconSize: 18,
                                          backgroundColor: saved
                                              ? AppColors.primaryContainer
                                              : AppColors.white,
                                          borderColor: saved
                                              ? AppColors.electricCobalt
                                              : AppColors.subtleBorder,
                                          iconColor: saved
                                              ? AppColors.electricCobalt
                                              : AppColors.deepInk,
                                          onPressed: () => ref
                                              .read(favouritesControllerProvider.notifier)
                                              .toggle(dua.id),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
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

import 'dart:math' as math;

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
import '../controllers/favourites_controller.dart';
import '../controllers/preferences_controller.dart';
import '../widgets/dua_deck_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with SingleTickerProviderStateMixin {
  Offset _dragOffset = Offset.zero;
  bool _isDragging = false;
  late final AnimationController _snapController;
  Animation<Offset>? _snapAnimation;

  @override
  void initState() {
    super.initState();
    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    )..addListener(() {
        final anim = _snapAnimation;
        if (anim != null) {
          setState(() => _dragOffset = anim.value);
        }
      });
  }

  @override
  void dispose() {
    _snapController.dispose();
    super.dispose();
  }

  void _animateOffsetTo(Offset target, {VoidCallback? onComplete}) {
    _snapController.stop();
    _snapAnimation = Tween<Offset>(
      begin: _dragOffset,
      end: target,
    ).animate(
      CurvedAnimation(
        parent: _snapController,
        curve: const Cubic(0.22, 1, 0.36, 1),
      ),
    );
    _snapController.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      onComplete?.call();
    });
  }

  void _onPanStart(DragStartDetails details) {
    _snapController.stop();
    setState(() => _isDragging = true);
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += Offset(details.delta.dx, details.delta.dy * 0.15);
    });
  }

  void _onPanEnd(DragEndDetails details, int deckLength, int currentIndex) {
    setState(() => _isDragging = false);
    const threshold = 95.0;
    final velocity = details.velocity.pixelsPerSecond.dx;
    final deck = ref.read(deckControllerProvider.notifier);

    if (_dragOffset.dx > threshold || velocity > 650) {
      // Swipe right -> Next dua
      _animateOffsetTo(
        const Offset(460, 24),
        onComplete: () {
          deck.next(deckLength);
          setState(() => _dragOffset = Offset.zero);
        },
      );
    } else if ((_dragOffset.dx < -threshold || velocity < -650) &&
        currentIndex > 0) {
      // Swipe left -> Previous dua
      _animateOffsetTo(
        const Offset(-460, 24),
        onComplete: () {
          deck.previous();
          setState(() => _dragOffset = Offset.zero);
        },
      );
    } else {
      // Snap back to center
      _animateOffsetTo(Offset.zero);
    }
  }

  void _showCategoryPicker(List<Dua> allDuas, String currentCategory) {
    final categories = <String>{
      DeckState.allCategories,
      ...allDuas.map((d) => d.category).whereType<String>(),
    }.toList();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.porcelain,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        side: BorderSide(color: AppColors.deepInk, width: 1),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Select Category', style: AppTypography.headlineMd()),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 10,
                  children: categories.map((category) {
                    final selected = category == currentCategory;
                    return AeraPillBadge(
                      label: category,
                      backgroundColor: selected
                          ? AppColors.electricCobalt
                          : category == DeckState.allCategories
                              ? AppColors.white
                              : AppColors.accentForCategory(category),
                      borderColor:
                          selected ? AppColors.electricCobalt : AppColors.deepInk,
                      textColor: selected ? AppColors.white : AppColors.deepInk,
                      onTap: () {
                        ref.read(deckControllerProvider.notifier).selectCategory(category);
                        Navigator.pop(context);
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final duasAsync = ref.watch(duasControllerProvider);
    final deckState = ref.watch(deckControllerProvider);
    final favourites = ref.watch(favouritesControllerProvider).value ?? const <String>{};
    final prefs = ref.watch(preferencesControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.porcelain,
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top bar
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('DUA', style: AppTypography.headlineLg()),
                        const SizedBox(height: 2),
                        Text(
                          'A moment of remembrance.',
                          style: AppTypography.bodySm(),
                        ),
                      ],
                    ),
                  ),
                  AeraIconButton(
                    icon: Icons.search_rounded,
                    onPressed: () => context.push(AppRoutes.searchPath),
                    borderColor: AppColors.subtleBorder,
                    tooltip: 'Search duas',
                  ),
                  const SizedBox(width: 8),
                  AeraIconButton(
                    icon: Icons.person_outline_rounded,
                    onPressed: () => context.go(AppRoutes.profilePath),
                    borderColor: AppColors.subtleBorder,
                    tooltip: 'Profile & settings',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Content
              Expanded(
                child: duasAsync.when(
                  loading: () => const _LoadingDeckCard(),
                  error: (error, _) => _ErrorDeckState(
                    message: error.toString(),
                    onRetry: () => ref.read(duasControllerProvider.notifier).refresh(),
                  ),
                  data: (allDuas) {
                    final filtered = deckState.selectedCategory == DeckState.allCategories
                        ? allDuas
                        : allDuas
                            .where((d) => d.category == deckState.selectedCategory)
                            .toList(growable: false);

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Filter pill row
                        Row(
                          children: [
                            AeraPillBadge(
                              label: deckState.selectedCategory,
                              backgroundColor: AppColors.white,
                              dotColor: AppColors.emeraldMint,
                              trailingIcon: Icons.keyboard_arrow_down_rounded,
                              onTap: () => _showCategoryPicker(
                                allDuas,
                                deckState.selectedCategory,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'CATEGORY',
                              style: AppTypography.monoXs(color: AppColors.mutedSlate),
                            ),
                            const Spacer(),
                            InkWell(
                              onTap: () => context.push(AppRoutes.searchPath),
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceLow,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.search_rounded,
                                      size: 14,
                                      color: AppColors.mutedSlate,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Find',
                                      style: AppTypography.labelMd(
                                        color: AppColors.mutedSlate,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Stacked card deck
                        Expanded(
                          child: filtered.isEmpty || deckState.currentIndex >= filtered.length
                              ? _EmptyDeckState(
                                  isFinished: filtered.isNotEmpty,
                                  onReset: () {
                                    if (filtered.isEmpty) {
                                      ref
                                          .read(deckControllerProvider.notifier)
                                          .selectCategory(DeckState.allCategories);
                                    } else {
                                      ref.read(deckControllerProvider.notifier).reset();
                                    }
                                  },
                                )
                              : _buildCardDeck(
                                  duas: filtered,
                                  currentIndex: deckState.currentIndex,
                                  favourites: favourites,
                                  prefs: prefs,
                                ),
                        ),
                        const SizedBox(height: 14),
                        Center(
                          child: Text(
                            'SWIPE RIGHT FOR NEXT · SWIPE LEFT FOR PREVIOUS',
                            style: AppTypography.monoXs(color: AppColors.mutedSlate),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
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

  Widget _buildCardDeck({
    required List<Dua> duas,
    required int currentIndex,
    required Set<String> favourites,
    required AppPreferences prefs,
  }) {
    final current = duas[currentIndex];
    final angle = (_dragOffset.dx / 400).clamp(-1.0, 1.0) * (6 * math.pi / 180);
    final counter =
        '${(currentIndex + 1).toString().padLeft(2, '0')} / ${duas.length.toString().padLeft(2, '0')}';

    String? swipeHint;
    if (_isDragging && _dragOffset.dx > 40) {
      swipeHint = 'NEXT →';
    } else if (_isDragging && _dragOffset.dx < -40 && currentIndex > 0) {
      swipeHint = '← PREVIOUS';
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Stack(
        alignment: Alignment.topCenter,
        clipBehavior: Clip.none,
        children: [
          // Rear coral edge
          Positioned(
            left: 16,
            right: 16,
            top: 18,
            bottom: -14,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.vermilionCoral,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.deepInk, width: 1),
              ),
            ),
          ),
          // Rear marigold edge
          Positioned(
            left: 8,
            right: 8,
            top: 10,
            bottom: -7,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.marigold,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.deepInk, width: 1),
              ),
            ),
          ),
          // Front draggable card
          Transform.translate(
            offset: _dragOffset,
            child: Transform.rotate(
              angle: angle,
              child: GestureDetector(
                onPanStart: _onPanStart,
                onPanUpdate: _onPanUpdate,
                onPanEnd: (d) => _onPanEnd(d, duas.length, currentIndex),
                child: DuaDeckCard(
                  dua: current,
                  indexLabel: counter,
                  isSaved: favourites.contains(current.id),
                  preferences: prefs,
                  swipeHint: swipeHint,
                  onTapCard: () => context.push(AppRoutes.readingLocation(current.id)),
                  onAudioTap: () => context.push(AppRoutes.audioLocation(current.id)),
                  onBookmarkTap: () =>
                      ref.read(favouritesControllerProvider.notifier).toggle(current.id),
                  onShareTap: () => context.push(AppRoutes.shareLocation(current.id)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingDeckCard extends StatelessWidget {
  const _LoadingDeckCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 40, bottom: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.deepInk, width: 1),
      ),
      child: const Center(
        child: CircularProgressIndicator(color: AppColors.electricCobalt),
      ),
    );
  }
}

class _EmptyDeckState extends StatelessWidget {
  const _EmptyDeckState({required this.isFinished, required this.onReset});

  final bool isFinished;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.deepInk, width: 1),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AeraPillBadge(
            label: isFinished ? 'DECK COMPLETE' : 'EMPTY DECK',
            backgroundColor: AppColors.emeraldMint,
            mono: true,
          ),
          const SizedBox(height: 16),
          Text(
            isFinished ? 'You reached the end' : 'No duas in this category',
            style: AppTypography.headlineMd(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            isFinished
                ? 'Start the deck again to continue your remembrance.'
                : 'Choose another category to continue exploring.',
            style: AppTypography.bodySm(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: onReset,
            child: Text(isFinished ? 'Restart Deck' : 'View All Duas'),
          ),
        ],
      ),
    );
  }
}

class _ErrorDeckState extends StatelessWidget {
  const _ErrorDeckState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.deepInk, width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Unable to load duas', style: AppTypography.headlineMd()),
            const SizedBox(height: 8),
            Text(message, style: AppTypography.bodySm(), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

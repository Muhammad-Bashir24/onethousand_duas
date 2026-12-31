import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../controllers/preferences_controller.dart';

class ReadingScreen extends ConsumerStatefulWidget {
  const ReadingScreen({super.key, required this.duaId});

  final String duaId;

  @override
  ConsumerState<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends ConsumerState<ReadingScreen> {
  bool _arabicFocus = false;

  void _copyDua(Dua dua) {
    final text = [
      dua.displayTitle,
      dua.arabic,
      if (dua.transliteration != null) dua.transliteration!,
      dua.translation,
      if (dua.reference != null) '— ${dua.reference}',
    ].join('\n\n');
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Dua copied to clipboard.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showTextSizeSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.porcelain,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        side: BorderSide(color: AppColors.deepInk, width: 1),
      ),
      builder: (context) {
        return Consumer(
          builder: (context, ref, _) {
            final prefs = ref.watch(preferencesControllerProvider);
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Text Size', style: AppTypography.headlineMd()),
                    const SizedBox(height: 6),
                    Text(
                      'Scale Arabic and translation text for comfortable reading.',
                      style: AppTypography.bodySm(),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Text('A-', style: AppTypography.monoSm()),
                        Expanded(
                          child: Slider(
                            value: prefs.textScale,
                            min: 0.85,
                            max: 1.35,
                            divisions: 5,
                            activeColor: AppColors.electricCobalt,
                            onChanged: (value) => ref
                                .read(preferencesControllerProvider.notifier)
                                .setTextScale(value),
                          ),
                        ),
                        Text('A+', style: AppTypography.monoSm()),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final duas = ref.watch(duasControllerProvider).value ?? const <Dua>[];
    final favourites = ref.watch(favouritesControllerProvider).value ?? const <String>{};
    final prefs = ref.watch(preferencesControllerProvider);

    final index = duas.indexWhere((d) => d.id == widget.duaId);
    final dua = index >= 0 ? duas[index] : (duas.isNotEmpty ? duas.first : null);

    if (dua == null) {
      return Scaffold(
        backgroundColor: AppColors.porcelain,
        appBar: AppBar(),
        body: const Center(child: Text('Dua not found.')),
      );
    }

    final isSaved = favourites.contains(dua.id);
    final cardNum = '${(index < 0 ? 1 : index + 1).toString().padLeft(2, '0')} / ${duas.length.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: AppColors.porcelain,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Row(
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
                        Text(
                          dua.displayTitle,
                          style: AppTypography.headlineSm(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text('CARD $cardNum', style: AppTypography.monoXs()),
                      ],
                    ),
                  ),
                  AeraIconButton(
                    icon: isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    backgroundColor: isSaved ? AppColors.primaryContainer : AppColors.white,
                    borderColor: isSaved ? AppColors.electricCobalt : AppColors.deepInk,
                    iconColor: isSaved ? AppColors.electricCobalt : AppColors.deepInk,
                    onPressed: () =>
                        ref.read(favouritesControllerProvider.notifier).toggle(dua.id),
                  ),
                  const SizedBox(width: 8),
                  AeraIconButton(
                    icon: Icons.text_fields_rounded,
                    onPressed: _showTextSizeSheet,
                    tooltip: 'Text size',
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AeraPillBadge(
                        label: dua.category ?? 'Dua',
                        backgroundColor: AppColors.accentForCategory(dua.category),
                      ),
                      if (dua.reference != null)
                        Text(
                          dua.reference!,
                          style: AppTypography.monoXs(color: AppColors.electricCobalt),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(dua.displayTitle, style: AppTypography.headlineLg()),
                  const SizedBox(height: 14),
                  // View toggle pills
                  Row(
                    children: [
                      AeraPillBadge(
                        label: 'Full View',
                        backgroundColor: !_arabicFocus ? AppColors.deepInk : AppColors.white,
                        textColor: !_arabicFocus ? AppColors.white : AppColors.deepInk,
                        onTap: () => setState(() => _arabicFocus = false),
                      ),
                      const SizedBox(width: 8),
                      AeraPillBadge(
                        label: 'Arabic Focus',
                        backgroundColor: _arabicFocus ? AppColors.deepInk : AppColors.white,
                        textColor: _arabicFocus ? AppColors.white : AppColors.deepInk,
                        onTap: () => setState(() => _arabicFocus = true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  // 01 · ARABIC
                  _SectionCard(
                    label: '01 · ARABIC',
                    trailing: 'RTL',
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        dua.arabic,
                        textAlign: TextAlign.right,
                        style: AppTypography.arabicDisplay(
                          scale: _arabicFocus ? prefs.textScale * 1.15 : prefs.textScale,
                        ),
                      ),
                    ),
                  ),
                  if (!_arabicFocus) ...[
                    if (dua.transliteration != null && dua.transliteration!.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      _SectionCard(
                        label: '02 · TRANSLITERATION',
                        child: Text(
                          dua.transliteration!,
                          style: AppTypography.bodyLg(
                            color: AppColors.deepInk,
                            scale: prefs.textScale,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    _SectionCard(
                      label: '03 · ENGLISH TRANSLATION',
                      child: Text(
                        dua.translation,
                        style: AppTypography.bodyLg(
                          color: AppColors.deepInk,
                          scale: prefs.textScale,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    // Source & Authenticity card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLow,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.deepInk, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('SOURCE & AUTHENTICITY', style: AppTypography.monoXs()),
                              AeraPillBadge(
                                label: dua.authenticity ?? 'Verified',
                                backgroundColor: AppColors.emeraldMint,
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('TYPE', style: AppTypography.monoXs()),
                                    const SizedBox(height: 2),
                                    Text(
                                      dua.sourceType ?? 'Primary Source',
                                      style: AppTypography.bodyMd(fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('REFERENCE', style: AppTypography.monoXs()),
                                    const SizedBox(height: 2),
                                    Text(
                                      dua.reference ?? '—',
                                      style: AppTypography.bodyMd(fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (dua.collection != null) ...[
                            const SizedBox(height: 12),
                            Text('COLLECTION / CHAPTER', style: AppTypography.monoXs()),
                            const SizedBox(height: 2),
                            Text(dua.collection!, style: AppTypography.bodyMd()),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Bottom action bar
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              decoration: const BoxDecoration(
                color: AppColors.porcelain,
                border: Border(top: BorderSide(color: AppColors.deepInk, width: 1)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => context.push(AppRoutes.audioLocation(dua.id)),
                      icon: const Icon(Icons.play_arrow_rounded, size: 20),
                      label: const Text('Play Audio'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AeraIconButton(
                    icon: Icons.text_fields_rounded,
                    onPressed: _showTextSizeSheet,
                    tooltip: 'Text size',
                  ),
                  const SizedBox(width: 8),
                  AeraIconButton(
                    icon: Icons.copy_rounded,
                    onPressed: () => _copyDua(dua),
                    tooltip: 'Copy text',
                  ),
                  const SizedBox(width: 8),
                  AeraIconButton(
                    icon: Icons.ios_share_rounded,
                    onPressed: () => context.push(AppRoutes.shareLocation(dua.id)),
                    tooltip: 'Share preview',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.label,
    required this.child,
    this.trailing,
  });

  final String label;
  final String? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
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
              Text(label, style: AppTypography.monoXs()),
              if (trailing != null) Text(trailing!, style: AppTypography.monoXs()),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/aera_icon_button.dart';
import '../../../../core/widgets/aera_pill_badge.dart';
import '../../domain/entities/dua.dart';
import '../controllers/preferences_controller.dart';

/// Signature front card inside the stacked Dua deck.
class DuaDeckCard extends StatelessWidget {
  const DuaDeckCard({
    super.key,
    required this.dua,
    required this.indexLabel,
    required this.isSaved,
    required this.preferences,
    required this.onTapCard,
    required this.onAudioTap,
    required this.onBookmarkTap,
    required this.onShareTap,
    this.swipeHint,
  });

  final Dua dua;
  final String indexLabel;
  final bool isSaved;
  final AppPreferences preferences;
  final VoidCallback onTapCard;
  final VoidCallback onAudioTap;
  final VoidCallback onBookmarkTap;
  final VoidCallback onShareTap;
  final String? swipeHint;

  @override
  Widget build(BuildContext context) {
    final badgeColor = AppColors.accentForCategory(dua.category);

    return GestureDetector(
      onTap: onTapCard,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.deepInk, width: 1.1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header row: Category pill + tabular counter
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AeraPillBadge(
                  label: dua.category ?? 'Dua',
                  backgroundColor: badgeColor,
                ),
                if (swipeHint != null)
                  AeraPillBadge(
                    label: swipeHint!,
                    backgroundColor: AppColors.primaryContainer,
                    borderColor: AppColors.electricCobalt,
                    textColor: AppColors.electricCobalt,
                    mono: true,
                  )
                else
                  Text(indexLabel, style: AppTypography.monoSm()),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              dua.displayTitle,
              style: AppTypography.headlineMd(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Divider(height: 24),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (preferences.showArabic) ...[
                      Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(
                          dua.arabic,
                          textAlign: TextAlign.right,
                          style: AppTypography.arabicDisplay(
                            scale: preferences.textScale,
                          ),
                        ),
                      ),
                      const Divider(height: 28),
                    ],
                    if (preferences.showTransliteration &&
                        dua.transliteration != null &&
                        dua.transliteration!.isNotEmpty) ...[
                      Text(
                        dua.transliteration!,
                        style: AppTypography.bodyMd(
                          color: AppColors.mutedSlate,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (preferences.showTranslation)
                      Text(
                        dua.translation,
                        style: AppTypography.bodyLg(
                          color: AppColors.deepInk,
                          scale: preferences.textScale,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const Divider(height: 20),
            // Footer row: source ref + isolated action buttons
            Row(
              children: [
                Expanded(
                  child: Text(
                    dua.reference ?? '',
                    style: AppTypography.monoSm(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                AeraIconButton(
                  icon: Icons.volume_up_outlined,
                  onPressed: onAudioTap,
                  borderColor: AppColors.subtleBorder,
                  tooltip: 'Play audio',
                ),
                const SizedBox(width: 8),
                AeraIconButton(
                  icon: isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  onPressed: onBookmarkTap,
                  backgroundColor: isSaved ? AppColors.primaryContainer : AppColors.white,
                  borderColor: isSaved ? AppColors.electricCobalt : AppColors.subtleBorder,
                  iconColor: isSaved ? AppColors.electricCobalt : AppColors.deepInk,
                  tooltip: isSaved ? 'Remove bookmark' : 'Save dua',
                ),
                const SizedBox(width: 8),
                AeraIconButton(
                  icon: Icons.ios_share_rounded,
                  onPressed: onShareTap,
                  borderColor: AppColors.subtleBorder,
                  tooltip: 'Share dua',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

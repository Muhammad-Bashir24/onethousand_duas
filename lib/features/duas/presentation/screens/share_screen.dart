import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/aera_icon_button.dart';
import '../../../../core/widgets/aera_pill_badge.dart';
import '../../domain/entities/dua.dart';
import '../controllers/duas_controller.dart';

enum _ArtworkStyle {
  porcelain('Porcelain', AppColors.white),
  emerald('Emerald', AppColors.emeraldMint),
  marigold('Marigold', AppColors.marigold);

  const _ArtworkStyle(this.label, this.color);

  final String label;
  final Color color;
}

class ShareScreen extends ConsumerStatefulWidget {
  const ShareScreen({super.key, required this.duaId});

  final String duaId;

  @override
  ConsumerState<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends ConsumerState<ShareScreen> {
  _ArtworkStyle _style = _ArtworkStyle.porcelain;

  void _copy(Dua dua) {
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
        content: Text('Dua text copied to clipboard.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final duas = ref.watch(duasControllerProvider).value ?? const <Dua>[];
    final dua = duas.where((d) => d.id == widget.duaId).firstOrNull ??
        (duas.isNotEmpty ? duas.first : null);

    if (dua == null) {
      return Scaffold(
        backgroundColor: AppColors.porcelain,
        appBar: AppBar(),
        body: const Center(child: Text('Dua not found.')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.porcelain,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  AeraIconButton(
                    icon: Icons.close_rounded,
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Share Dua', style: AppTypography.headlineMd()),
                        Text('ARTWORK PREVIEW', style: AppTypography.monoXs()),
                      ],
                    ),
                  ),
                  Text('STORY & FEED', style: AppTypography.monoXs()),
                ],
              ),
              const SizedBox(height: 20),
              // Preview card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _style.color,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.deepInk, width: 1.1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AeraPillBadge(
                          label: dua.category ?? 'Dua',
                          backgroundColor: _style == _ArtworkStyle.porcelain
                              ? AppColors.accentForCategory(dua.category)
                              : AppColors.white,
                        ),
                        Text(
                          dua.reference ?? '',
                          style: AppTypography.monoXs(color: AppColors.deepInk),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(dua.displayTitle, style: AppTypography.headlineMd()),
                    const Divider(height: 24, color: AppColors.deepInk),
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        dua.arabic,
                        textAlign: TextAlign.right,
                        style: AppTypography.arabicDisplay(),
                      ),
                    ),
                    const Divider(height: 24, color: AppColors.deepInk),
                    if (dua.transliteration != null) ...[
                      Text(
                        dua.transliteration!,
                        style: AppTypography.bodySm(
                          color: AppColors.deepInk,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    Text(
                      dua.translation,
                      style: AppTypography.bodyMd(color: AppColors.deepInk),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('DUA', style: AppTypography.headlineSm()),
                        Text(
                          'A MOMENT OF REMEMBRANCE',
                          style: AppTypography.monoXs(color: AppColors.deepInk),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('ARTWORK STYLE', style: AppTypography.monoXs()),
              const SizedBox(height: 10),
              Row(
                children: _ArtworkStyle.values.map((style) {
                  final selected = style == _style;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: style == _ArtworkStyle.values.last ? 0 : 8,
                      ),
                      child: InkWell(
                        onTap: () => setState(() => _style = style),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selected ? AppColors.electricCobalt : AppColors.white,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: selected ? AppColors.electricCobalt : AppColors.deepInk,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            style.label,
                            style: AppTypography.labelMd(
                              color: selected ? AppColors.white : AppColors.deepInk,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => _copy(dua),
                icon: const Icon(Icons.ios_share_rounded, size: 18),
                label: const Text('Share Artwork'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Image export will be added in the sharing integration phase.'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: const Text('Save Image'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _copy(dua),
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('Copy Text'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

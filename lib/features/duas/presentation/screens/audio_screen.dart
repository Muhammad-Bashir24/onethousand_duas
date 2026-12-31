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

class AudioScreen extends ConsumerStatefulWidget {
  const AudioScreen({super.key, required this.duaId});

  final String duaId;

  @override
  ConsumerState<AudioScreen> createState() => _AudioScreenState();
}

class _AudioScreenState extends ConsumerState<AudioScreen> {
  static const _speeds = [0.75, 1.0, 1.25, 1.5];
  bool _isPlaying = false;
  bool _repeat = false;
  int _speedIndex = 1;
  double _progress = 0.0;

  @override
  Widget build(BuildContext context) {
    final duas = ref.watch(duasControllerProvider).value ?? const <Dua>[];
    final index = duas.indexWhere((d) => d.id == widget.duaId);
    final dua = index >= 0 ? duas[index] : (duas.isNotEmpty ? duas.first : null);

    if (dua == null) {
      return Scaffold(
        backgroundColor: AppColors.porcelain,
        appBar: AppBar(),
        body: const Center(child: Text('Dua not found.')),
      );
    }

    final counter =
        '${(index < 0 ? 1 : index + 1).toString().padLeft(2, '0')} / ${duas.length.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: AppColors.porcelain,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            children: [
              Row(
                children: [
                  AeraIconButton(
                    icon: Icons.keyboard_arrow_down_rounded,
                    onPressed: () => context.pop(),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          _isPlaying ? 'NOW PLAYING' : 'AUDIO RECITATION',
                          style: AppTypography.monoXs(color: AppColors.electricCobalt),
                        ),
                        Text('Audio Preview', style: AppTypography.headlineSm()),
                      ],
                    ),
                  ),
                  AeraIconButton(
                    icon: Icons.tune_rounded,
                    onPressed: () => setState(() {
                      _speedIndex = (_speedIndex + 1) % _speeds.length;
                    }),
                    tooltip: 'Change playback speed',
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(20),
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
                          backgroundColor: AppColors.accentForCategory(dua.category),
                        ),
                        Text(counter, style: AppTypography.monoXs()),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(dua.displayTitle, style: AppTypography.headlineMd()),
                    const Divider(height: 24),
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        dua.arabic,
                        textAlign: TextAlign.right,
                        style: AppTypography.arabicDisplay(),
                      ),
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _isPlaying ? '● RECITING (PREVIEW)' : '● READY',
                          style: AppTypography.monoXs(
                            color: _isPlaying
                                ? AppColors.electricCobalt
                                : AppColors.mutedSlate,
                          ),
                        ),
                        Text(
                          dua.reference ?? '',
                          style: AppTypography.monoXs(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: AppColors.electricCobalt,
                  inactiveTrackColor: AppColors.white,
                  thumbColor: AppColors.electricCobalt,
                  trackHeight: 8,
                ),
                child: Slider(
                  value: _progress,
                  onChanged: (value) => setState(() => _progress = value),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('00:${(_progress * 46).round().toString().padLeft(2, '0')}',
                      style: AppTypography.monoXs()),
                  Text('00:46', style: AppTypography.monoXs()),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AeraPillBadge(
                    label: '${_speeds[_speedIndex]}x',
                    backgroundColor: AppColors.white,
                    mono: true,
                    onTap: () => setState(() {
                      _speedIndex = (_speedIndex + 1) % _speeds.length;
                    }),
                  ),
                  Material(
                    color: AppColors.white,
                    shape: const CircleBorder(
                      side: BorderSide(color: AppColors.deepInk, width: 1),
                    ),
                    child: IconButton(
                      onPressed: () => setState(() => _progress = 0),
                      icon: const Icon(Icons.skip_previous_rounded, color: AppColors.deepInk),
                      padding: const EdgeInsets.all(14),
                    ),
                  ),
                  Material(
                    color: AppColors.electricCobalt,
                    shape: const CircleBorder(
                      side: BorderSide(color: AppColors.deepInk, width: 1),
                    ),
                    child: IconButton(
                      onPressed: () {
                        setState(() => _isPlaying = !_isPlaying);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Audio files will be connected in the audio integration phase.'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      icon: Icon(
                        _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        color: AppColors.white,
                        size: 32,
                      ),
                      padding: const EdgeInsets.all(18),
                    ),
                  ),
                  Material(
                    color: AppColors.white,
                    shape: const CircleBorder(
                      side: BorderSide(color: AppColors.deepInk, width: 1),
                    ),
                    child: IconButton(
                      onPressed: () => setState(() => _progress = 1),
                      icon: const Icon(Icons.skip_next_rounded, color: AppColors.deepInk),
                      padding: const EdgeInsets.all(14),
                    ),
                  ),
                  Material(
                    color: _repeat ? AppColors.marigold : AppColors.white,
                    shape: const CircleBorder(
                      side: BorderSide(color: AppColors.deepInk, width: 1),
                    ),
                    child: IconButton(
                      onPressed: () => setState(() => _repeat = !_repeat),
                      icon: const Icon(Icons.repeat_rounded, color: AppColors.deepInk),
                      padding: const EdgeInsets.all(12),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              const Divider(),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => context.pushReplacement(AppRoutes.readingLocation(dua.id)),
                    child: Text(
                      'Open Full Dua',
                      style: AppTypography.labelMd(color: AppColors.electricCobalt),
                    ),
                  ),
                  Text(
                    'Repeat & Speed →',
                    style: AppTypography.labelMd(color: AppColors.mutedSlate),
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

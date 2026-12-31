import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../controllers/preferences_controller.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1600), _navigateNext);
  }

  void _navigateNext() {
    if (!mounted) return;
    final completed = ref.read(preferencesControllerProvider).onboardingCompleted;
    context.go(completed ? AppRoutes.homePath : AppRoutes.onboardingPath);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.emeraldMint,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '01 / 06',
                    style: AppTypography.monoSm(color: AppColors.deepInk),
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
              const Spacer(),
              // Stacked card emblem with Arabic word "دعاء"
              SizedBox(
                width: 82,
                height: 92,
                child: Stack(
                  children: [
                    Positioned(
                      left: 6,
                      top: 6,
                      child: Container(
                        width: 68,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.deepInk, width: 1.2),
                        ),
                      ),
                    ),
                    Container(
                      width: 68,
                      height: 80,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.porcelain,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.deepInk, width: 1.2),
                      ),
                      child: Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(
                          'دعاء',
                          style: AppTypography.arabicLg(color: AppColors.deepInk),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'DUA',
                style: AppTypography.headlineLg(color: AppColors.deepInk).copyWith(
                  fontSize: 48,
                  height: 1.05,
                  letterSpacing: -1.0,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'A moment of remembrance.',
                style: AppTypography.bodyLg(color: AppColors.deepInk),
              ),
              const Spacer(flex: 2),
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1F8A5B),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '1,000+ SUPPLICATIONS',
                    style: AppTypography.monoXs(color: AppColors.deepInk),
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

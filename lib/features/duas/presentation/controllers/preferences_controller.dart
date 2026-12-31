import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/duas_providers.dart';

/// User reading and onboarding preferences.
class AppPreferences {
  const AppPreferences({
    this.onboardingCompleted = false,
    this.showArabic = true,
    this.showTransliteration = true,
    this.showTranslation = true,
    this.textScale = 1.0,
  });

  final bool onboardingCompleted;
  final bool showArabic;
  final bool showTransliteration;
  final bool showTranslation;
  final double textScale;

  AppPreferences copyWith({
    bool? onboardingCompleted,
    bool? showArabic,
    bool? showTransliteration,
    bool? showTranslation,
    double? textScale,
  }) {
    return AppPreferences(
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      showArabic: showArabic ?? this.showArabic,
      showTransliteration: showTransliteration ?? this.showTransliteration,
      showTranslation: showTranslation ?? this.showTranslation,
      textScale: textScale ?? this.textScale,
    );
  }
}

class PreferencesController extends Notifier<AppPreferences> {
  static const _onboardingKey = 'onboarding_completed';
  static const _arabicKey = 'show_arabic';
  static const _translitKey = 'show_transliteration';
  static const _translationKey = 'show_translation';
  static const _textScaleKey = 'text_scale';

  @override
  AppPreferences build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    if (prefs == null) return const AppPreferences();

    return AppPreferences(
      onboardingCompleted: prefs.getBool(_onboardingKey) ?? false,
      showArabic: prefs.getBool(_arabicKey) ?? true,
      showTransliteration: prefs.getBool(_translitKey) ?? true,
      showTranslation: prefs.getBool(_translationKey) ?? true,
      textScale: prefs.getDouble(_textScaleKey) ?? 1.0,
    );
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(onboardingCompleted: true);
    await ref.read(sharedPreferencesProvider)?.setBool(_onboardingKey, true);
  }

  Future<void> resetOnboarding() async {
    state = state.copyWith(onboardingCompleted: false);
    await ref.read(sharedPreferencesProvider)?.setBool(_onboardingKey, false);
  }

  Future<void> toggleArabic() async {
    final next = !state.showArabic;
    state = state.copyWith(showArabic: next);
    await ref.read(sharedPreferencesProvider)?.setBool(_arabicKey, next);
  }

  Future<void> toggleTransliteration() async {
    final next = !state.showTransliteration;
    state = state.copyWith(showTransliteration: next);
    await ref.read(sharedPreferencesProvider)?.setBool(_translitKey, next);
  }

  Future<void> toggleTranslation() async {
    final next = !state.showTranslation;
    state = state.copyWith(showTranslation: next);
    await ref.read(sharedPreferencesProvider)?.setBool(_translationKey, next);
  }

  Future<void> setTextScale(double scale) async {
    final clamped = scale.clamp(0.85, 1.35);
    state = state.copyWith(textScale: clamped);
    await ref.read(sharedPreferencesProvider)?.setDouble(_textScaleKey, clamped);
  }
}

final preferencesControllerProvider =
    NotifierProvider<PreferencesController, AppPreferences>(
  PreferencesController.new,
);

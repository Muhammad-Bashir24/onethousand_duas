/// Centralized route paths and names used by GoRouter.
abstract final class AppRoutes {
  static const String splashPath = '/splash';
  static const String splashName = 'splash';

  static const String onboardingPath = '/onboarding';
  static const String onboardingName = 'onboarding';

  static const String homePath = '/home';
  static const String homeName = 'home';

  static const String discoverPath = '/discover';
  static const String discoverName = 'discover';

  static const String savedPath = '/saved';
  static const String savedName = 'saved';

  static const String profilePath = '/profile';
  static const String profileName = 'profile';

  static const String searchPath = '/search';
  static const String searchName = 'search';

  static const String categoriesPath = '/categories';
  static const String categoriesName = 'categories';

  static const String readingPath = '/dua/:id';
  static const String readingName = 'reading';

  static const String audioPath = '/audio/:id';
  static const String audioName = 'audio';

  static const String sharePath = '/share/:id';
  static const String shareName = 'share';

  static String readingLocation(String id) => '/dua/$id';
  static String audioLocation(String id) => '/audio/$id';
  static String shareLocation(String id) => '/share/$id';
}

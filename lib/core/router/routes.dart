class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';

  static const String home = '/home';
  static const String dashboard = '/home/dashboard';
  static const String reminders = '/home/reminders';
  static const String search = '/home/search';
  static const String profile = '/home/profile';

  static const String reminderDetail = '/reminder/:id';
  static const String createReminder = '/reminder/new';
  static const String mapPicker = '/map-picker';
  static const String locationSearch = '/location-search';
  static const String settings = '/settings';
}

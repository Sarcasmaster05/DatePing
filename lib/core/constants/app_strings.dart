class AppStrings {
  AppStrings._();

  static const String appName = 'DatePing';
  static const String appTagline = 'Never miss an expiry date';

  // Categories
  static const List<String> categories = [
    'Food & Beverages',
    'Medicines',
    'Cosmetics',
    'Perfumes',
    'Supplements',
    'Skincare',
    'Personal Care',
    'Baby Products',
    'Pet Food',
    'Household Products',
    'Electronics Warranty',
    'Other',
  ];

  // Expiry Types
  static const String expiryDate = 'Expiry Date';
  static const String bestBefore = 'Best Before';
  static const List<String> expiryTypes = [expiryDate, bestBefore];

  // Duration options
  static const List<String> durations = [
    '1 Month',
    '3 Months',
    '6 Months',
    '12 Months',
    '18 Months',
    '24 Months',
    '36 Months',
  ];

  static const Map<String, int> durationMonths = {
    '1 Month': 1,
    '3 Months': 3,
    '6 Months': 6,
    '12 Months': 12,
    '18 Months': 18,
    '24 Months': 24,
    '36 Months': 36,
  };

  // Notification channels
  static const String notificationChannelId = 'dateping_reminders';
  static const String notificationChannelName = 'DatePing Reminders';
  static const String notificationChannelDesc = 'Product expiry reminder notifications';
  static const String notificationTitle = 'DatePing Reminder';

  // Settings keys
  static const String settingNotify30d = 'notify_30d';
  static const String settingNotify7d = 'notify_7d';
  static const String settingNotify0d = 'notify_0d';
  static const String settingTheme = 'theme';

  // Messages
  static const String productSaved =
      'Product details successfully stored. You will receive a reminder 30 days before expiry.';
  static const String productDeleted = 'Product deleted successfully.';
  static const String productUpdated = 'Product updated successfully.';
  static const String confirmDelete = 'Are you sure you want to delete this product?';
}

class AppConfig {
  // Stock thresholds
  static const int stockCriticalThreshold = 20;
  static const int stockLowThreshold = 50;
  static const int stockSafeThreshold = 100;

  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration shortTimeout = Duration(seconds: 10);

  // Cache
  static const Duration cacheExpiry = Duration(hours: 1);

  // UI
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration snackbarDuration = Duration(seconds: 3);

  // Business rules
  static const int maxCartItems = 50;
  static const int minOrderAmount = 1000;
  static const int maxOrderAmount = 10000000;

  // Session
  static const Duration sessionDuration = Duration(days: 7);
  static const Duration sessionWarningThreshold = Duration(hours: 1);
}

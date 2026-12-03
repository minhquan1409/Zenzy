class AppConstants {
  AppConstants._();

  // Map & Location (Mục 1.2, 3.2, 4.2)
  static const double defaultSearchRadiusMeters = 5000.0; // 5 km
  static const int movingLocationIntervalSeconds = 15;
  static const int stationaryLocationIntervalSeconds = 120; // 2 phút
  static const int locationExpiryMinutes = 15;

  // Business Rules & Limits (Mục 2.3, 3.2, 5.3)
  static const int maxActiveEventsPerUser = 5; // BR-02
  static const int maxPostPhotos = 4; // UC-21
  static const int maxPostLength = 500; // UC-21
  static const int maxImageSizeBytes = 512000; // 500 KB (Mục 3.2)
  static const int defaultPageSize = 20; // NFR-21
}
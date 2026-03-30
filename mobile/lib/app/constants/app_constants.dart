class AppConstants {
  // API
  static const String baseUrl = 'http://10.0.2.2:3000/api/v1'; // Android emulator → localhost
  // static const String baseUrl = 'http://localhost:3000/api/v1'; // iOS simulator

  // Default location (Riyadh, Saudi Arabia)
  static const double defaultLat = 24.7136;
  static const double defaultLng = 46.6753;

  // Maps — set to false until real API key is ready
  static const bool useMockMapData = true;

  // Data source toggle — flip to false to use real backend
  static const bool useMockStores = true;

  // Pagination
  static const int defaultPageSize = 20;

  AppConstants._();
}

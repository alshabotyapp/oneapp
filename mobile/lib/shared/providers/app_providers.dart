import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/constants/app_constants.dart';
import '../../features/home/data/store_service_interface.dart';
import '../../features/home/data/mock_store_service.dart';
// import '../../features/home/data/real_store_service.dart'; // Uncomment when ready

/// 🔑 SINGLE TOGGLE — change AppConstants.useMockStores to false to use real API
final storeServiceProvider = Provider<StoreServiceInterface>((ref) {
  if (AppConstants.useMockStores) {
    return MockStoreService();
  }
  return MockStoreService(); // fallback until RealStoreService is implemented
});

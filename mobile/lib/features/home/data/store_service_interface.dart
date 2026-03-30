import '../../../core/models/store.dart';

/// Abstract interface — swap Mock ↔ Real with one line in app_providers.dart
abstract class StoreServiceInterface {
  Future<List<Store>> getNearbyStores({
    required double lat,
    required double lng,
    double radiusKm = 10,
    String? category,
    bool? isOpen,
    String sort = 'distance',
  });

  Future<Store> getStoreById(String id);

  Future<List<Map<String, dynamic>>> getCategories();

  Future<List<Store>> searchStores(String query, {double? lat, double? lng});

  Future<List<Store>> getFeaturedStores();
}

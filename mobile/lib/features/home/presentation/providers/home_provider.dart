import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/constants/app_constants.dart';
import '../../../../core/models/store.dart';
import '../../../../shared/providers/app_providers.dart';

// Selected category filter
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

// Open-only filter
final filterOpenOnlyProvider = StateProvider<bool>((ref) => false);

// Selected sort
final selectedSortProvider = StateProvider<String>((ref) => 'distance');

// Search query
final searchQueryProvider = StateProvider<String>((ref) => '');

// View mode: list or map
final viewModeProvider = StateProvider<ViewMode>((ref) => ViewMode.list);

enum ViewMode { list, map }

// Nearby stores
final nearbyStoresProvider = FutureProvider.autoDispose<List<Store>>((ref) async {
  final service = ref.watch(storeServiceProvider);
  final category = ref.watch(selectedCategoryProvider);
  final openOnly = ref.watch(filterOpenOnlyProvider);
  final sort = ref.watch(selectedSortProvider);

  return service.getNearbyStores(
    lat: AppConstants.defaultLat,
    lng: AppConstants.defaultLng,
    radiusKm: 10,
    category: category,
    isOpen: openOnly ? true : null,
    sort: sort,
  );
});

// Categories
final categoriesProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final service = ref.watch(storeServiceProvider);
  return service.getCategories();
});

// Featured stores
final featuredStoresProvider = FutureProvider.autoDispose<List<Store>>((ref) async {
  final service = ref.watch(storeServiceProvider);
  return service.getFeaturedStores();
});

// Search results
final searchResultsProvider = FutureProvider.autoDispose<List<Store>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) return [];
  final service = ref.watch(storeServiceProvider);
  return service.searchStores(query);
});

// Store detail
final storeDetailProvider = FutureProvider.autoDispose.family<Store, String>((ref, id) async {
  final service = ref.watch(storeServiceProvider);
  return service.getStoreById(id);
});

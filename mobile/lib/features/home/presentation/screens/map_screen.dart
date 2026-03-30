import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../app/constants/app_constants.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/models/store.dart';
import '../providers/home_provider.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});
  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  GoogleMapController? _mapController;
  Store? _selectedStore;
  String? _selectedCategory;

  static const _initialPosition = CameraPosition(
    target: LatLng(AppConstants.defaultLat, AppConstants.defaultLng),
    zoom: 13.5,
  );

  Set<Marker> _buildMarkers(List<Store> stores) {
    return stores.map((store) {
      return Marker(
        markerId: MarkerId(store.id),
        position: LatLng(store.latitude, store.longitude),
        infoWindow: InfoWindow(
          title: store.nameAr,
          snippet: '⭐ ${store.averageRating} • ${store.distanceLabel}',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          store.isOpen ? BitmapDescriptor.hueGreen : BitmapDescriptor.hueRed,
        ),
        onTap: () => setState(() => _selectedStore = store),
      );
    }).toSet();
  }

  @override
  Widget build(BuildContext context) {
    final storesAsync = ref.watch(nearbyStoresProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('استكشف المتاجر'),
        actions: [
          IconButton(
            icon: const Icon(Icons.list_alt_outlined),
            onPressed: () => context.go('/home'),
          ),
        ],
      ),
      body: Stack(
        children: [
          // 🗺️ Google Map (uses mock coordinates — no API calls to billing endpoints)
          if (AppConstants.useMockMapData)
            storesAsync.when(
              data: (stores) => GoogleMap(
                initialCameraPosition: _initialPosition,
                onMapCreated: (c) => _mapController = c,
                markers: _buildMarkers(stores),
                myLocationButtonEnabled: true,
                myLocationEnabled: true,
                mapToolbarEnabled: false,
                zoomControlsEnabled: false,
                onTap: (_) => setState(() => _selectedStore = null),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => _MockMapPlaceholder(error: '$e'),
            )
          else
            const _MockMapPlaceholder(),

          // Category filter chips
          Positioned(
            top: 12,
            left: 0,
            right: 0,
            child: _CategoryFilterBar(
              selected: _selectedCategory,
              onSelect: (c) => setState(() {
                _selectedCategory = c == _selectedCategory ? null : c;
                ref.read(selectedCategoryProvider.notifier).state = _selectedCategory;
              }),
            ),
          ),

          // Store detail bottom sheet
          if (_selectedStore != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _StoreBottomCard(
                store: _selectedStore!,
                onClose: () => setState(() => _selectedStore = null),
                onTap: () => context.push('/store/${_selectedStore!.id}'),
              ),
            ),

          // My location FAB
          Positioned(
            bottom: _selectedStore != null ? 200 : 24,
            left: 16,
            child: FloatingActionButton.small(
              heroTag: 'location',
              backgroundColor: AppColors.surface,
              onPressed: () {
                _mapController?.animateCamera(
                  CameraUpdate.newLatLngZoom(
                    const LatLng(AppConstants.defaultLat, AppConstants.defaultLng),
                    13.5,
                  ),
                );
              },
              child: const Icon(Icons.my_location, color: AppColors.primary),
            ),
          ),

          // Mock label
          if (AppConstants.useMockMapData)
            Positioned(
              top: 70,
              left: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange.shade700,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('🟡 Mock Data',
                    style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryFilterBar extends StatelessWidget {
  final String? selected;
  final Function(String) onSelect;

  const _CategoryFilterBar({required this.selected, required this.onSelect});

  static const _categories = [
    {'id': 'grocery', 'label': '🛒 بقالة'},
    {'id': 'restaurant', 'label': '🍔 مطاعم'},
    {'id': 'electronics', 'label': '📱 إلكترونيات'},
    {'id': 'fashion', 'label': '👗 أزياء'},
    {'id': 'beauty', 'label': '💄 جمال'},
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: _categories.length,
        itemBuilder: (context, i) {
          final cat = _categories[i];
          final isSelected = selected == cat['id'];
          return GestureDetector(
            onTap: () => onSelect(cat['id']!),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(left: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2))
                ],
              ),
              child: Text(
                cat['label']!,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StoreBottomCard extends StatelessWidget {
  final Store store;
  final VoidCallback onClose;
  final VoidCallback onTap;

  const _StoreBottomCard(
      {required this.store, required this.onClose, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 20,
              offset: const Offset(0, -4))
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // Category emoji
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(store.categoryEmoji,
                      style: const TextStyle(fontSize: 28)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(store.nameAr,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            size: 14, color: Color(0xFFF59E0B)),
                        Text(' ${store.averageRating}',
                            style: const TextStyle(fontSize: 13)),
                        Text(' • ${store.distanceLabel}',
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 13)),
                        Text(' • ${store.deliveryTimeLabel}',
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 13)),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(icon: const Icon(Icons.close), onPressed: onClose),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.directions_outlined, size: 18),
                  label: const Text('الاتجاهات'),
                  onPressed: () {},
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: onTap,
                  child: const Text('عرض المتجر'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Shown when Maps is not configured yet
class _MockMapPlaceholder extends StatelessWidget {
  final String? error;
  const _MockMapPlaceholder({this.error});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE8F0FE),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.map_outlined, size: 80, color: AppColors.primary),
            const SizedBox(height: 16),
            const Text('خريطة المتاجر',
                style:
                    TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              error ?? 'سيتم تفعيل Google Maps قريباً',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 14),
            ),
            const SizedBox(height: 24),
            const Text('🟢 سوبرماركت النور • 0.8 كم',
                style: TextStyle(fontSize: 13)),
            const Text('🟢 مطعم الشيف كريم • 1.2 كم',
                style: TextStyle(fontSize: 13)),
            const Text('🟢 صيدلية الشفاء • 1.8 كم',
                style: TextStyle(fontSize: 13)),
            const Text('🔴 متجر الأزياء • 2.4 كم',
                style: TextStyle(fontSize: 13)),
          ],
        ),
      ),
    );
  }
}

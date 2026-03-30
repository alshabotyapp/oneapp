import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/models/store.dart';

class StoreCard extends StatelessWidget {
  final Store store;
  final VoidCallback onTap;

  const StoreCard({super.key, required this.store, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Store Image
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              child: SizedBox(
                width: 110,
                height: 110,
                child: store.coverUrl != null
                    ? CachedNetworkImage(
                        imageUrl: store.coverUrl!,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(color: AppColors.background),
                        errorWidget: (_, __, ___) => Container(
                          color: AppColors.background,
                          child: Center(
                            child: Text(store.categoryEmoji,
                                style: const TextStyle(fontSize: 36)),
                          ),
                        ),
                      )
                    : Container(
                        color: AppColors.background,
                        child: Center(
                          child: Text(store.categoryEmoji,
                              style: const TextStyle(fontSize: 36)),
                        ),
                      ),
              ),
            ),

            // Store Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name + Open badge
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            store.nameAr,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        _StatusBadge(isOpen: store.isOpen),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Rating + distance
                    Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            size: 15, color: Color(0xFFF59E0B)),
                        const SizedBox(width: 3),
                        Text(store.averageRating.toStringAsFixed(1),
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 13)),
                        Text(' (${store.totalReviews})',
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 12)),
                        const Spacer(),
                        const Icon(Icons.location_on_outlined,
                            size: 14, color: AppColors.textSecondary),
                        Text(store.distanceLabel,
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Delivery info
                    Row(
                      children: [
                        _InfoChip(
                          icon: Icons.delivery_dining_outlined,
                          label: store.deliveryFeeLabel,
                          color: store.deliveryFee == 0
                              ? AppColors.success
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        _InfoChip(
                          icon: Icons.access_time_outlined,
                          label: store.deliveryTimeLabel,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Favorite button
            Padding(
              padding: const EdgeInsets.only(left: 8, right: 4),
              child: IconButton(
                icon: const Icon(Icons.favorite_border_rounded,
                    color: AppColors.textHint),
                onPressed: () {},
                constraints:
                    const BoxConstraints(minWidth: 32, minHeight: 32),
                iconSize: 22,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isOpen;
  const _StatusBadge({required this.isOpen});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isOpen
            ? AppColors.success.withOpacity(0.12)
            : AppColors.textHint.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isOpen ? 'مفتوح' : 'مغلق',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: isOpen ? AppColors.success : AppColors.textHint,
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _InfoChip(
      {required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 3),
        Text(label, style: TextStyle(fontSize: 12, color: color)),
      ],
    );
  }
}

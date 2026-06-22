import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/product.dart';
import '../../../core/utils/date_utils.dart';

class ProductListTile extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductListTile({
    super.key,
    required this.product,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = _statusColor(product.status);
    final statusBg = _statusBg(product.status);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: product.status == ExpiryStatus.expired
                ? AppColors.expired.withValues(alpha: 0.3)
                : Colors.transparent,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            // Category icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _categoryColor(product.category).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _categoryIcon(product.category),
                color: _categoryColor(product.category),
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : AppColors.textDark,
                      decoration: product.isExpired
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${product.category} · ${product.expiryType}',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Exp: ${AppDateUtils.formatDisplay(product.expiryDate)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.white54 : AppColors.textLight,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Status badge
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: statusBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                AppDateUtils.shortRemainingLabel(product.daysRemaining),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: statusColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(ExpiryStatus status) {
    switch (status) {
      case ExpiryStatus.safe:
        return AppColors.safe;
      case ExpiryStatus.warning:
        return AppColors.warning;
      case ExpiryStatus.critical:
        return AppColors.expired;
      case ExpiryStatus.expired:
        return AppColors.expired;
    }
  }

  Color _statusBg(ExpiryStatus status) {
    switch (status) {
      case ExpiryStatus.safe:
        return AppColors.safeBg;
      case ExpiryStatus.warning:
        return AppColors.warningBg;
      case ExpiryStatus.critical:
        return AppColors.expiredBg;
      case ExpiryStatus.expired:
        return AppColors.expiredBg;
    }
  }

  Color _categoryColor(String category) {
    const map = {
      'Food & Beverages': AppColors.catFood,
      'Medicines': AppColors.catMedicine,
      'Cosmetics': AppColors.catCosmetics,
      'Perfumes': AppColors.catPerfume,
      'Supplements': AppColors.catSupplement,
      'Skincare': AppColors.catSkincare,
      'Personal Care': AppColors.catPersonalCare,
      'Baby Products': AppColors.catBaby,
      'Pet Food': AppColors.catPetFood,
      'Household Products': AppColors.catHousehold,
      'Electronics Warranty': AppColors.catElectronics,
    };
    return map[category] ?? AppColors.catOther;
  }

  IconData _categoryIcon(String category) {
    const map = {
      'Food & Beverages': Icons.restaurant_rounded,
      'Medicines': Icons.medication_rounded,
      'Cosmetics': Icons.face_retouching_natural,
      'Perfumes': Icons.air_rounded,
      'Supplements': Icons.fitness_center_rounded,
      'Skincare': Icons.spa_rounded,
      'Personal Care': Icons.self_improvement_rounded,
      'Baby Products': Icons.child_care_rounded,
      'Pet Food': Icons.pets_rounded,
      'Household Products': Icons.home_rounded,
      'Electronics Warranty': Icons.devices_rounded,
    };
    return map[category] ?? Icons.category_rounded;
  }
}

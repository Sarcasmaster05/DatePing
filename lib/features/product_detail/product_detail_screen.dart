import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/models/product.dart';
import '../../core/utils/date_utils.dart';
import '../../providers/product_provider.dart';
import '../add_product/add_product_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final statusColor = _statusColor(product.status);
    final statusBg = _statusBg(product.status);

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Product Details'),
        actions: [
          IconButton(
            onPressed: () => _edit(context),
            icon: const Icon(Icons.edit_rounded),
            tooltip: 'Edit',
          ),
          IconButton(
            onPressed: () => _confirmDelete(context),
            icon: const Icon(Icons.delete_rounded),
            color: AppColors.expired,
            tooltip: 'Delete',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero status card
            _buildHeroCard(context, isDark, statusColor, statusBg),
            const SizedBox(height: 20),

            // Details card
            _buildDetailsCard(context, isDark),
            const SizedBox(height: 20),

            // Actions
            _buildActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroCard(
      BuildContext context, bool isDark, Color statusColor, Color statusBg) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            statusColor.withValues(alpha: isDark ? 0.3 : 0.15),
            statusColor.withValues(alpha: isDark ? 0.1 : 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: statusBg,
              shape: BoxShape.circle,
            ),
            child: Icon(_statusIcon(product.status),
                color: statusColor, size: 36),
          ),
          const SizedBox(height: 16),
          Text(
            product.name,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : AppColors.textDark,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            product.category,
            style: TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
          const SizedBox(height: 16),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: statusBg,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Text(
              AppDateUtils.remainingDaysLabel(product.daysRemaining),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: statusColor,
              ),
            ),
          )
              .animate(key: ValueKey(product.id))
              .scale(begin: const Offset(0.9, 0.9), duration: 300.ms),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.05);
  }

  Widget _buildDetailsCard(BuildContext context, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        children: [
          _detailRow(
            context,
            isDark,
            Icons.category_rounded,
            'Category',
            product.category,
          ),
          _divider(),
          _detailRow(
            context,
            isDark,
            Icons.factory_outlined,
            'Manufacturing Date',
            product.manufacturingDate != null
                ? AppDateUtils.formatDisplay(product.manufacturingDate!)
                : 'Not specified',
          ),
          _divider(),
          _detailRow(
            context,
            isDark,
            Icons.event_rounded,
            'Expiry Type',
            product.expiryType,
          ),
          _divider(),
          _detailRow(
            context,
            isDark,
            Icons.calendar_month_rounded,
            'Expiry Date',
            AppDateUtils.formatDisplay(product.expiryDate),
            highlight: true,
          ),
          _divider(),
          _detailRow(
            context,
            isDark,
            Icons.access_time_rounded,
            'Days Remaining',
            '${product.daysRemaining} days',
          ),
          if (product.notes != null && product.notes!.isNotEmpty) ...[
            _divider(),
            _detailRow(
              context,
              isDark,
              Icons.notes_rounded,
              'Notes',
              product.notes!,
            ),
          ],
          _divider(),
          _detailRow(
            context,
            isDark,
            Icons.add_circle_outline_rounded,
            'Added On',
            AppDateUtils.formatDisplay(product.createdAt),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.05);
  }

  Widget _detailRow(
    BuildContext context,
    bool isDark,
    IconData icon,
    String label,
    String value, {
    bool highlight = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textMuted)),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight:
                        highlight ? FontWeight.w700 : FontWeight.w500,
                    color: highlight
                        ? AppColors.primary
                        : (isDark ? Colors.white : AppColors.textDark),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => const Divider(height: 0, indent: 46);

  Widget _buildActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          onPressed: () => _edit(context),
          icon: const Icon(Icons.edit_rounded),
          label: const Text('Edit Product'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _confirmDelete(context),
          icon: const Icon(Icons.delete_rounded),
          label: const Text('Delete Product'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.expired,
            side: const BorderSide(color: AppColors.expired),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 200.ms);
  }

  Future<void> _edit(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => AddProductScreen(existingProduct: product)),
    );
    if (context.mounted) Navigator.pop(context);
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Product'),
        content: Text(
            'Are you sure you want to delete "${product.name}"? This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.expired,
                foregroundColor: Colors.white),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<ProductProvider>().deleteProduct(product.id!);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Product deleted.'),
            backgroundColor: AppColors.expired,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  Color _statusColor(ExpiryStatus status) {
    switch (status) {
      case ExpiryStatus.safe: return AppColors.safe;
      case ExpiryStatus.warning: return AppColors.warning;
      case ExpiryStatus.critical: return AppColors.expired;
      case ExpiryStatus.expired: return AppColors.expired;
    }
  }

  Color _statusBg(ExpiryStatus status) {
    switch (status) {
      case ExpiryStatus.safe: return AppColors.safeBg;
      case ExpiryStatus.warning: return AppColors.warningBg;
      case ExpiryStatus.critical: return AppColors.expiredBg;
      case ExpiryStatus.expired: return AppColors.expiredBg;
    }
  }

  IconData _statusIcon(ExpiryStatus status) {
    switch (status) {
      case ExpiryStatus.safe: return Icons.check_circle_rounded;
      case ExpiryStatus.warning: return Icons.warning_amber_rounded;
      case ExpiryStatus.critical: return Icons.error_rounded;
      case ExpiryStatus.expired: return Icons.remove_circle_rounded;
    }
  }
}

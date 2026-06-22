import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/product_provider.dart';
import '../dashboard/widgets/product_list_tile.dart';
import '../product_detail/product_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchCtrl = TextEditingController();
  String? _selectedCategory;
  String? _selectedStatus;
  SortOption _sortOption = SortOption.nearestExpiry;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search & Filter'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchCtrl,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          context
                              .read<ProductProvider>()
                              .setSearchQuery('');
                        },
                        icon: const Icon(Icons.clear_rounded),
                      )
                    : null,
                filled: true,
                fillColor:
                    isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
              ),
              onChanged: (v) =>
                  context.read<ProductProvider>().setSearchQuery(v),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          _buildFilters(context, isDark),
          Expanded(child: _buildResults(context)),
        ],
      ),
    );
  }

  Widget _buildFilters(BuildContext context, bool isDark) {
    return Container(
      color: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            // Category filter
            _filterChip(
              label: _selectedCategory ?? 'Category',
              icon: Icons.category_outlined,
              active: _selectedCategory != null,
              onTap: () => _showCategoryPicker(context),
              isDark: isDark,
            ),
            const SizedBox(width: 8),

            // Status filter
            _filterChip(
              label: _selectedStatus?.capitalize() ?? 'Status',
              icon: Icons.filter_list_rounded,
              active: _selectedStatus != null,
              onTap: () => _showStatusPicker(context),
              isDark: isDark,
            ),
            const SizedBox(width: 8),

            // Sort
            _filterChip(
              label: _sortLabel(_sortOption),
              icon: Icons.sort_rounded,
              active: false,
              onTap: () => _showSortPicker(context),
              isDark: isDark,
            ),

            if (_selectedCategory != null || _selectedStatus != null) ...[
              const SizedBox(width: 8),
              ActionChip(
                label: const Text('Clear'),
                avatar: const Icon(Icons.close_rounded, size: 16),
                onPressed: () {
                  setState(() {
                    _selectedCategory = null;
                    _selectedStatus = null;
                  });
                  context.read<ProductProvider>().clearFilters();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _filterChip({
    required String label,
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active
              ? AppColors.primary
              : (isDark ? AppColors.surfaceDark : AppColors.surfaceLight),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: active ? AppColors.primary : AppColors.borderLight),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 16,
                color: active ? Colors.white : AppColors.textMuted),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: active ? Colors.white : AppColors.textMuted,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: active ? Colors.white70 : AppColors.textLight),
          ],
        ),
      ),
    );
  }

  Widget _buildResults(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, provider, _) {
        final products = provider.filteredProducts;
        if (products.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off_rounded,
                    size: 56, color: AppColors.textLight),
                const SizedBox(height: 12),
                const Text('No products found.',
                    style: TextStyle(color: AppColors.textMuted)),
              ],
            ).animate().fadeIn(),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
          itemCount: products.length,
          itemBuilder: (ctx, i) => ProductListTile(
            product: products[i],
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => ProductDetailScreen(product: products[i])),
            ),
          )
              .animate(delay: Duration(milliseconds: i * 40))
              .fadeIn()
              .slideX(begin: 0.05),
        );
      },
    );
  }

  String _sortLabel(SortOption opt) {
    switch (opt) {
      case SortOption.nearestExpiry: return 'Nearest Expiry';
      case SortOption.latestAdded: return 'Latest Added';
      case SortOption.category: return 'By Category';
    }
  }

  Future<void> _showCategoryPicker(BuildContext context) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Select Category',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          ),
          const Divider(height: 0),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: AppStrings.categories
                  .map((c) => ListTile(
                        title: Text(c),
                        selected: c == _selectedCategory,
                        selectedColor: AppColors.primary,
                        onTap: () => Navigator.pop(ctx, c),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
    if (selected != null && mounted) {
      setState(() => _selectedCategory = selected);
      context.read<ProductProvider>().setFilterCategory(selected);
    }
  }

  Future<void> _showStatusPicker(BuildContext context) async {
    final options = ['active', 'expiring', 'expired'];
    final selected = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Filter by Status',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          ),
          const Divider(height: 0),
          ...options.map((s) => ListTile(
                title: Text(s.capitalize()),
                selected: s == _selectedStatus,
                selectedColor: AppColors.primary,
                onTap: () => Navigator.pop(ctx, s),
              )),
        ],
      ),
    );
    if (selected != null && mounted) {
      setState(() => _selectedStatus = selected);
      context.read<ProductProvider>().setFilterStatus(selected);
    }
  }

  Future<void> _showSortPicker(BuildContext context) async {
    final options = SortOption.values;
    final selected = await showModalBottomSheet<SortOption>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Sort By',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          ),
          const Divider(height: 0),
          ...options.map((s) => ListTile(
                title: Text(_sortLabel(s)),
                selected: s == _sortOption,
                selectedColor: AppColors.primary,
                onTap: () => Navigator.pop(ctx, s),
              )),
        ],
      ),
    );
    if (selected != null && mounted) {
      setState(() => _sortOption = selected);
      context.read<ProductProvider>().setSortOption(selected);
    }
  }
}

extension StringExtension on String {
  String capitalize() => isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/models/product.dart';
import '../../providers/product_provider.dart';
import '../add_product/add_product_screen.dart';
import '../product_detail/product_detail_screen.dart';
import '../search/search_screen.dart';
import '../settings/settings_screen.dart';
import 'widgets/product_list_tile.dart';
import 'widgets/summary_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedTab = 0; // 0=All, 1=Expiring, 2=Expired

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () =>
            context.read<ProductProvider>().loadProducts(),
        child: CustomScrollView(
          slivers: [
            _buildSliverAppBar(context, isDark),
            SliverToBoxAdapter(child: _buildSummaryCards(context)),
            SliverToBoxAdapter(child: _buildTabBar(context, isDark)),
            _buildProductList(context),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToAdd(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Product'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 4,
      ).animate().slideY(begin: 1, duration: 400.ms, curve: Curves.easeOut),
    );
  }

  Widget _buildSliverAppBar(BuildContext context, bool isDark) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: true,
      snap: true,
      pinned: false,
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      flexibleSpace: FlexibleSpaceBar(
        background: Padding(
          padding: const EdgeInsets.fromLTRB(20, 60, 20, 0),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.accent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: const Icon(Icons.calendar_month_rounded,
                    color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    AppStrings.appName,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: isDark ? Colors.white : AppColors.textDark,
                        ),
                  ),
                  Text(
                    AppStrings.appTagline,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textMuted,
                        ),
                  ),
                ],
              ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const SearchScreen())),
                icon: const Icon(Icons.search_rounded),
                color: isDark ? Colors.white70 : AppColors.textDark,
                tooltip: 'Search',
              ),
              IconButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen())),
                icon: const Icon(Icons.settings_rounded),
                color: isDark ? Colors.white70 : AppColors.textDark,
                tooltip: 'Settings',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCards(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, provider, _) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Row(
            children: [
              Expanded(
                child: SummaryCard(
                  label: 'Total',
                  count: provider.totalCount,
                  icon: Icons.inventory_2_rounded,
                  color: AppColors.primary,
                  bgColor: AppColors.primary.withValues(alpha: 0.1),
                ).animate().fadeIn(delay: 0.ms).slideX(begin: -0.2),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SummaryCard(
                  label: 'Expiring',
                  count: provider.expiringSoonCount,
                  icon: Icons.warning_amber_rounded,
                  color: AppColors.warning,
                  bgColor: AppColors.warningBg,
                ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.1),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SummaryCard(
                  label: 'Expired',
                  count: provider.expiredCount,
                  icon: Icons.remove_circle_rounded,
                  color: AppColors.expired,
                  bgColor: AppColors.expiredBg,
                ).animate().fadeIn(delay: 200.ms).slideX(begin: 0.1),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTabBar(BuildContext context, bool isDark) {
    final tabs = ['All Products', 'Expiring', 'Expired'];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Row(
        children: tabs.asMap().entries.map((e) {
          final selected = e.key == _selectedTab;
          return GestureDetector(
            onTap: () => setState(() => _selectedTab = e.key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primary
                    : (isDark
                        ? AppColors.surfaceDark
                        : AppColors.surfaceLight),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected ? AppColors.primary : Colors.transparent,
                ),
              ),
              child: Text(
                e.value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? Colors.white
                      : (isDark ? Colors.white70 : AppColors.textMuted),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildProductList(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator()),
          );
        }

        List<Product> products;
        switch (_selectedTab) {
          case 1:
            products = provider.expiringIn30Days;
            break;
          case 2:
            products = provider.expiredProducts;
            break;
          default:
            products = provider.allProducts;
        }

        if (products.isEmpty) {
          return SliverFillRemaining(
            child: _buildEmptyState(context),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (ctx, i) => ProductListTile(
                product: products[i],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ProductDetailScreen(product: products[i]),
                  ),
                ).then((_) => provider.loadProducts()),
              )
                  .animate(delay: Duration(milliseconds: i * 50))
                  .fadeIn()
                  .slideX(begin: 0.05),
              childCount: products.length,
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    String message;
    IconData icon;
    switch (_selectedTab) {
      case 1:
        message = 'No products expiring soon.\nYou\'re all clear!';
        icon = Icons.check_circle_outline_rounded;
        break;
      case 2:
        message = 'No expired products.\nGreat job staying on track!';
        icon = Icons.thumb_up_outlined;
        break;
      default:
        message = 'No products yet.\nTap + to add your first product.';
        icon = Icons.inventory_2_outlined;
    }
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child:
                Icon(icon, size: 40, color: AppColors.primary.withValues(alpha: 0.7)),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isDark ? Colors.white60 : AppColors.textMuted,
              fontSize: 15,
              height: 1.5,
            ),
          ),
        ],
      ).animate().fadeIn(delay: 200.ms),
    );
  }

  Future<void> _navigateToAdd(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddProductScreen()),
    );
    if (mounted) {
      context.read<ProductProvider>().loadProducts();
    }
  }
}

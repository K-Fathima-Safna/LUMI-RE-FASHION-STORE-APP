import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../responsive/responsive_layout.dart';
import '../product_screens.dart';

class WishlistScreen extends StatefulWidget {
  final void Function(Product, String)? onAddToCart;
  const WishlistScreen({super.key, this.onAddToCart});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  @override
  Widget build(BuildContext context) {
    final items = WishlistManager.items;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text('Wishlist'),
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.espresso),
        titleTextStyle: AppTextStyles.h2.copyWith(color: AppColors.espresso),
      ),
      body: items.isEmpty
          ? _buildEmptyState(context)
          : GridView.builder(
              padding: const EdgeInsets.all(Sp.page),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: ResponsiveLayout.getCrossAxisCount(context),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final product = items[index];
                return ProductCard(
                  product: product,
                  onTap: () {
                    Navigator.of(context)
                        .push(
                      MaterialPageRoute(
                        builder: (_) => ProductDetailsScreen(
                          product: product,
                          onAddToCart: widget.onAddToCart ?? (p, s) {},
                        ),
                      ),
                    )
                        .then((_) => setState(() {}));
                  },
                  onWishlistToggle: () {
                    setState(() {});
                  },
                );
              },
            ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.favorite_border_rounded, size: 64, color: AppColors.mocha),
          const SizedBox(height: 16),
          const Text('Your Wishlist is Empty', style: AppTextStyles.h2),
          const SizedBox(height: 8),
          const Text('Explore items and add them to your wishlist.', style: AppTextStyles.body),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.coral,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Rd.pill)),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            child: const Text('Continue Shopping'),
          ),
        ],
      ),
    );
  }
}

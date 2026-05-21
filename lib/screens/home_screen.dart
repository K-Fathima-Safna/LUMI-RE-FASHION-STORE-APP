import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../responsive/responsive_layout.dart';
import '../product_screens.dart';
import '../services/product_service.dart';

class HomeScreen extends StatefulWidget {
  final int cartCount;
  final void Function(Product, String) onAddToCart;
  final VoidCallback onNavigateToShop;

  const HomeScreen({
    super.key, 
    required this.cartCount, 
    required this.onAddToCart,
    required this.onNavigateToShop,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selCat = 'All';
  final ProductService _productService = ProductService();

  void _goToDetails(Product p) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ProductDetailsScreen(product: p, onAddToCart: widget.onAddToCart),
    )).then((_) => setState(() {}));
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '??';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  Widget _buildHeaderContent(BuildContext context, String name, String initials) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Wishing you a wonderful day', style: AppTextStyles.caption),
          const SizedBox(height: 2),
          Text('$name ✦',
              style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.w600)),
        ]),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.cloud_upload_outlined),
              onPressed: () async {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Uploading dummy products...')),
                );
                await _productService.uploadDummyProducts();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Upload complete!')),
                  );
                }
              },
            ),
            AvatarCircle(initials: initials, size: 40),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Top bar
            SliverPadding(
              padding: EdgeInsets.fromLTRB(Sp.page, Sp.lg, Sp.page, 0),
              sliver: SliverToBoxAdapter(
                child: StreamBuilder<User?>(
                  stream: FirebaseAuth.instance.authStateChanges(),
                  builder: (context, authSnapshot) {
                    final user = authSnapshot.data;
                    if (user == null) {
                      return _buildHeaderContent(context, 'Katheer Safna', 'KS');
                    }
                    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                      stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
                      builder: (context, userSnapshot) {
                        String name = 'Katheer Safna';
                        String initials = 'KS';
                        if (userSnapshot.hasData && userSnapshot.data!.exists) {
                          final data = userSnapshot.data!.data();
                          if (data != null) {
                            name = data['name'] ?? 'Katheer Safna';
                            initials = _getInitials(name);
                          }
                        }
                        return _buildHeaderContent(context, name, initials);
                      },
                    );
                  },
                ),
              ),
            ),
            
            // Search bar
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(Sp.page),
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    decoration: BoxDecoration(
                      color: AppColors.blushBg,
                      borderRadius: BorderRadius.circular(Rd.pill),
                      border: Border.all(color: AppColors.border, width: 0.5),
                    ),
                    child: Row(children: [
                      const Icon(Icons.search, color: AppColors.mocha, size: 18),
                      const SizedBox(width: 10),
                      Text('Search products…',
                          style: AppTextStyles.body.copyWith(color: AppColors.mocha)),
                    ]),
                  ),
                ),
              ),
            ),
            
            // Hero banner
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Sp.page),
                child: Container(
                  height: 190,
                  decoration: BoxDecoration(
                    color: AppColors.blushBg,
                    borderRadius: BorderRadius.circular(Rd.card),
                    border: Border.all(color: AppColors.border, width: 0.5),
                  ),
                  padding: const EdgeInsets.all(Sp.xl),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('NEW COLLECTION',
                                style: AppTextStyles.label.copyWith(
                                    color: AppColors.coral, letterSpacing: 1.5)),
                            const SizedBox(height: 8),
                            Text('Summer\nLinen Edit',
                                style: AppTextStyles.h1.copyWith(
                                    fontFamily: 'Georgia', height: 1.15)),
                            const SizedBox(height: 6),
                            Text('Up to 50% off',
                                style: AppTextStyles.caption.copyWith(color: AppColors.mocha)),
                            const SizedBox(height: 14),
                            GestureDetector(
                              onTap: widget.onNavigateToShop,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                                decoration: BoxDecoration(
                                  color: AppColors.espresso,
                                  borderRadius: BorderRadius.circular(Rd.pill),
                                ),
                                child: Text('Shop Now',
                                    style: AppTextStyles.button.copyWith(color: AppColors.blushBg)),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 70,
                        decoration: BoxDecoration(
                          color: AppColors.blush.withOpacity(0.45),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(60),
                            topRight: Radius.circular(60),
                            bottomLeft: Radius.circular(16),
                            bottomRight: Radius.circular(16),
                          ),
                        ),
                        child: const Center(
                          child: Icon(Icons.checkroom_outlined, size: 36, color: AppColors.mocha),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
            
            // Categories
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Sp.page),
                child: SectionHeader(title: 'Categories', onSeeAll: widget.onNavigateToShop),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: Sp.page),
                  itemCount: MockData.categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final cat = MockData.categories[i];
                    return CategoryChip(
                      label: cat,
                      isSelected: _selCat == cat,
                      onTap: () => setState(() => _selCat = cat),
                    );
                  },
                ),
              ),
            ),
            
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
            
            // Featured Section with Internet Images
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Sp.page),
                child: SectionHeader(title: 'Featured', onSeeAll: widget.onNavigateToShop),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            SliverToBoxAdapter(
              child: SizedBox(
                height: ResponsiveLayout.getProductCardHeight(context),
                child: StreamBuilder<List<Product>>(
                  stream: _productService.getFeaturedProducts(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(child: Text('Error: ${snapshot.error}'));
                    }
                    final featured = snapshot.data ?? [];
                    if (featured.isEmpty) {
                      return const Center(child: Text('No featured products.'));
                    }
                    return ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: Sp.page),
                      itemCount: featured.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (_, i) => SizedBox(
                        width: ResponsiveLayout.isDesktop(context) ? 200 : 148,
                        child: ProductCardWithNetworkImage(
                          product: featured[i],
                          onTap: () => _goToDetails(featured[i]),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
            
            // New Arrivals Section with Internet Images
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Sp.page),
                child: SectionHeader(title: 'New Arrivals', onSeeAll: widget.onNavigateToShop),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 12)),
            StreamBuilder<List<Product>>(
              stream: _productService.getNewArrivals(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()));
                }
                if (snapshot.hasError) {
                  return SliverToBoxAdapter(child: Center(child: Text('Error: ${snapshot.error}')));
                }
                final newArrivals = snapshot.data ?? [];
                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: Sp.page),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (_, i) {
                        return ProductCardWithNetworkImage(
                          product: newArrivals[i], 
                          onTap: () => _goToDetails(newArrivals[i]),
                        );
                      },
                      childCount: newArrivals.length,
                    ),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: ResponsiveLayout.getCrossAxisCount(context),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.72,
                    ),
                  ),
                );
              },
            ),
            
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

// Product Card with Network Image Support
// Product Card with Network Image Support
class ProductCardWithNetworkImage extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback? onWishlistToggle;

  const ProductCardWithNetworkImage({
    super.key,
    required this.product,
    required this.onTap,
    this.onWishlistToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.blushBg,
          borderRadius: BorderRadius.circular(Rd.card),
          border: Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(Rd.card)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Network Image with fallback - Added safety check
                    (product.imageUrl.isNotEmpty)
                        ? Image.network(
                            product.imageUrl,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                color: AppColors.blush.withOpacity(0.35),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.coral,
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: AppColors.blush.withOpacity(0.35),
                                child: const Center(
                                  child: Icon(Icons.image_outlined, size: 36, color: AppColors.mocha),
                                ),
                              );
                            },
                          )
                        : Container(
                            color: AppColors.blush.withOpacity(0.35),
                            child: const Center(
                              child: Icon(Icons.image_outlined, size: 36, color: AppColors.mocha),
                            ),
                          ),
                    // Sale badge
                    if (product.isOnSale)
                      Positioned(
                        top: 8, left: 8,
                        child: _badge('${product.discountPercent}% off', AppColors.blush, AppColors.textPrimary),
                      ),
                    // New arrival badge
                    if (product.isNewArrival)
                      Positioned(
                        top: 8, left: product.isOnSale ? 64 : 8,
                        child: _badge('New In', const Color(0xFFD8EDE7), const Color(0xFF2A6B57)),
                      ),
                    // Wishlist Heart Icon
                    Positioned(
                      top: 8, right: 8,
                      child: StatefulBuilder(
                        builder: (context, setState) {
                          final isFav = WishlistManager.isWishlisted(product);
                          return GestureDetector(
                            onTap: () {
                              WishlistManager.toggle(product);
                              setState(() {});
                              if (onWishlistToggle != null) {
                                onWishlistToggle!();
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: AppColors.white.withOpacity(0.9),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(
                                isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                color: isFav ? AppColors.roseError : AppColors.espresso,
                                size: 16,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Sp.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      style: AppTextStyles.h3,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(product.category, style: AppTextStyles.caption),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Text('LKR ${product.price.toStringAsFixed(0)}', style: AppTextStyles.price),
                      if (product.isOnSale) ...[
                        const SizedBox(width: 6),
                        Text('LKR ${product.originalPrice!.toStringAsFixed(0)}',
                            style: AppTextStyles.strikethrough),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _badge(String text, Color bg, Color fg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(Rd.tag)),
    child: Text(text, style: TextStyle(fontSize: 8, fontWeight: FontWeight.w600, color: fg)),
  );
}
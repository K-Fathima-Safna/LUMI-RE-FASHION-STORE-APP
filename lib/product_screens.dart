import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import '../responsive/responsive_layout.dart';
import '../services/product_service.dart';

// Product Listing Screen

class ProductListingScreen extends StatefulWidget {
  final void Function(Product, String) onAddToCart;
  const ProductListingScreen({super.key, required this.onAddToCart});

  @override
  State<ProductListingScreen> createState() => _ProductListingScreenState();
}

class _ProductListingScreenState extends State<ProductListingScreen> {
  String _cat = 'All';
  String _sortBy = 'Featured';
  bool _grid = true;
  final ProductService _productService = ProductService();

  List<Product> _sortProducts(List<Product> base) {
    return switch (_sortBy) {
      'Price: Low to High' => [
        ...base,
      ]..sort((a, b) => a.price.compareTo(b.price)),
      'Price: High to Low' => [
        ...base,
      ]..sort((a, b) => b.price.compareTo(a.price)),
      'Rating' => [...base]..sort((a, b) => b.rating.compareTo(a.rating)),
      _ => base,
    };
  }

  void _showSort() => showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(Rd.card)),
    ),
    builder: (_) {
      const opts = [
        'Featured',
        'Price: Low to High',
        'Price: High to Low',
        'Rating',
      ];
      return Padding(
        padding: const EdgeInsets.all(Sp.page),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sort by', style: AppTextStyles.h2),
            const SizedBox(height: 12),
            ...opts.map(
              (o) => ListTile(
                title: Text(o, style: AppTextStyles.body),
                trailing: _sortBy == o
                    ? const Icon(
                        Icons.check_rounded,
                        color: AppColors.coral,
                        size: 18,
                      )
                    : null,
                onTap: () {
                  setState(() => _sortBy = o);
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: Text(_cat == 'All' ? 'All Products' : _cat),
        actions: [
          IconButton(
            icon: Icon(
              _grid ? Icons.view_list_outlined : Icons.grid_view_outlined,
            ),
            onPressed: () => setState(() => _grid = !_grid),
          ),
        ],
      ),
      body: Column(
        children: [
          // Category filter chips
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: Sp.page,
                vertical: 5,
              ),
              itemCount: MockData.categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final cat = MockData.categories[i];
                return CategoryChip(
                  label: cat,
                  isSelected: _cat == cat,
                  onTap: () => setState(() => _cat = cat),
                );
              },
            ),
          ),

          // Count + sort row and Product grid / list
          Expanded(
            child: StreamBuilder<List<Product>>(
              stream: _productService.getProducts(_cat),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final products = _sortProducts(snapshot.data ?? []);

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Sp.page,
                        vertical: 6,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${products.length} products',
                            style: AppTextStyles.caption,
                          ),
                          GestureDetector(
                            onTap: _showSort,
                            child: Row(
                              children: [
                                Text(
                                  _sortBy,
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.espresso,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                const Icon(
                                  Icons.keyboard_arrow_down,
                                  size: 14,
                                  color: AppColors.espresso,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: products.isEmpty
                          ? Center(
                              child: Text('No products found', style: AppTextStyles.body),
                            )
                          : _grid
                          ? GridView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: Sp.page,
                                vertical: 4,
                              ),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: ResponsiveLayout.getCrossAxisCount(
                                  context,
                                ),
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.72,
                              ),
                              itemCount: products.length,
                              itemBuilder: (_, i) => ProductCard(
                                product: products[i],
                                onTap: () => _open(products[i]),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.symmetric(
                                horizontal: Sp.page,
                                vertical: 4,
                              ),
                              itemCount: products.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 10),
                              itemBuilder: (_, i) => _ListTile(
                                product: products[i],
                                onTap: () => _open(products[i]),
                              ),
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _open(Product p) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) =>
          ProductDetailsScreen(product: p, onAddToCart: widget.onAddToCart),
    ),
  ).then((_) => setState(() {}));
}

class _ListTile extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  const _ListTile({required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 96,
      decoration: BoxDecoration(
        color: AppColors.blushBg,
        borderRadius: BorderRadius.circular(Rd.card),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(Rd.card),
            ),
            child: Container(
              width: 96,
              color: AppColors.blush.withOpacity(0.35),
              child: const Center(
                child: Icon(
                  Icons.image_outlined,
                  size: 28,
                  color: AppColors.mocha,
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(product.name, style: AppTextStyles.h3),
                  const SizedBox(height: 2),
                  Text(product.category, style: AppTextStyles.caption),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Text(
                        'LKR ${product.price.toStringAsFixed(0)}',
                        style: AppTextStyles.price,
                      ),
                      if (product.isOnSale) ...[
                        const SizedBox(width: 8),
                        Text(
                          'LKR ${product.originalPrice!.toStringAsFixed(0)}',
                          style: AppTextStyles.strikethrough,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(right: 12),
            child: Icon(Icons.chevron_right, color: AppColors.mocha, size: 18),
          ),
        ],
      ),
    ),
  );
}


// Product Details Screen

class ProductDetailsScreen extends StatefulWidget {
  final Product product;
  final void Function(Product, String) onAddToCart;

  const ProductDetailsScreen({
    super.key,
    required this.product,
    required this.onAddToCart,
  });

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  String? _size;
  int _qty = 1;
  late bool _wishlisted;

  @override
  void initState() {
    super.initState();
    _wishlisted = WishlistManager.isWishlisted(widget.product);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final isClothing = p.category == 'Men' || p.category == 'Women' || p.category == 'Kids';
    final displaySizes = isClothing
        ? ['M', 'L', 'XL', 'XXL']
        : (p.sizes.isEmpty ? ['One Size'] : p.sizes);
    return Scaffold(
      backgroundColor: AppColors.white,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          iconSize: 34,
          padding: EdgeInsets.zero,
          icon: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: const Icon(
              Icons.arrow_back,
              color: AppColors.espresso,
              size: 18,
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            iconSize: 34,
            padding: EdgeInsets.zero,
            icon: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(
                _wishlisted
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: _wishlisted ? AppColors.roseError : AppColors.espresso,
                size: 18,
              ),
            ),
            onPressed: () {
              WishlistManager.toggle(widget.product);
              setState(() => _wishlisted = !_wishlisted);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Image
          // Image with network support
          Container(
            height: 300,
            width: double.infinity,
            color: AppColors.blush.withOpacity(0.3),
            child: Image.network(
              p.imageUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.coral,
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return const Center(
                  child: Icon(
                    Icons.image_outlined,
                    size: 72,
                    color: AppColors.mocha,
                  ),
                );
              },
            ),
          ),

          // Details
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(Sp.page),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name, style: AppTextStyles.h1),
                            const SizedBox(height: 3),
                            Text(p.category, style: AppTextStyles.caption),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'LKR ${p.price.toStringAsFixed(0)}',
                            style: AppTextStyles.price.copyWith(fontSize: 18),
                          ),
                          if (p.isOnSale)
                            Text(
                              'LKR ${p.originalPrice!.toStringAsFixed(0)}',
                              style: AppTextStyles.strikethrough,
                            ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  StarRating(rating: p.rating, reviewCount: p.reviewCount),
                  const SizedBox(height: 16),
                  const AppDivider(),
                  const SizedBox(height: 16),

                  // Description
                  Text('About this piece', style: AppTextStyles.h3),
                  const SizedBox(height: 8),
                  Text(p.description, style: AppTextStyles.body),
                  const SizedBox(height: 20),

                  // Sizes
                  if (displaySizes.isNotEmpty) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Select size', style: AppTextStyles.h3),
                        Text(
                          'Size guide',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.coral,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: displaySizes
                          .map(
                            (s) => GestureDetector(
                              onTap: () => setState(() => _size = s),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: _size == s
                                      ? AppColors.espresso
                                      : AppColors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: _size == s
                                        ? AppColors.espresso
                                        : AppColors.border,
                                    width: 1,
                                  ),
                                  boxShadow: _size == s
                                      ? [
                                          BoxShadow(
                                            color: AppColors.espresso.withOpacity(0.12),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          )
                                        ]
                                      : null,
                                ),
                                child: Center(
                                  child: Text(
                                    s,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: _size == s
                                          ? AppColors.white
                                          : AppColors.espresso,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Quantity
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Quantity', style: AppTextStyles.h3),
                      QuantityStepper(
                        value: _qty,
                        onIncrement: () => setState(() => _qty++),
                        onDecrement: () {
                          if (_qty > 1) setState(() => _qty--);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Add to Cart Button
                  PrimaryButton(
                    label: 'Add to Cart',
                    onPressed: () {
                      if (displaySizes.isNotEmpty && _size == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please select a size')),
                        );
                        return;
                      }
                      for (var i = 0; i < _qty; i++) {
                        widget.onAddToCart(p, _size ?? 'One Size');
                      }
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(height: 10),
                  SecondaryButton(
                    label: _wishlisted ? 'Remove from Wishlist' : 'Add to Wishlist',
                    onPressed: () {
                      WishlistManager.toggle(widget.product);
                      setState(() => _wishlisted = !_wishlisted);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

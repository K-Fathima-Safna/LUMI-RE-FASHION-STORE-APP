import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';


// Shared Widgets — Soft Minimalist


/// Primary pill button — espresso bg, blush text
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  const PrimaryButton({super.key, required this.label, this.onPressed, this.isLoading = false});

  @override
  Widget build(BuildContext context) => ElevatedButton(
    onPressed: isLoading ? null : onPressed,
    child: isLoading
        ? const SizedBox(width: 18, height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.blushBg))
        : Text(label, style: AppTextStyles.button),
  );
}

/// Secondary outlined pill button
class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const SecondaryButton({super.key, required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onPressed,
    child: Text(label, style: AppTextStyles.button.copyWith(color: AppColors.espresso)),
  );
}

/// Coral accent pill button (Buy Now, etc.)
class AccentButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const AccentButton({super.key, required this.label, this.onPressed});

  @override
  Widget build(BuildContext context) => ElevatedButton(
    onPressed: onPressed,
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.coral,
      foregroundColor: AppColors.white,
      shape: const StadiumBorder(),
      minimumSize: const Size(double.infinity, 48),
      elevation: 0,
      textStyle: AppTextStyles.button,
    ),
    child: Text(label),
  );
}

/// Product card — used in grids
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback? onWishlistToggle;

  const ProductCard({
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
            // Image
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(Rd.card)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Network Image with fallback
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
                    if (product.isOnSale)
                      Positioned(
                        top: 8, left: 8,
                        child: _badge('${product.discountPercent}% off', AppColors.blush, AppColors.textPrimary),
                      ),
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
            // Info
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

/// Category pill chip
class CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryChip({super.key, required this.label, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.espresso : AppColors.blushBg,
          borderRadius: BorderRadius.circular(Rd.pill),
          border: isSelected ? null : Border.all(color: AppColors.border, width: 0.5),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isSelected ? AppColors.blushBg : AppColors.espresso,
          ),
        ),
      ),
    );
  }
}

/// Star rating display
class StarRating extends StatelessWidget {
  final double rating;
  final int reviewCount;

  const StarRating({super.key, required this.rating, required this.reviewCount});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ...List.generate(5, (i) => Icon(
          i < rating.floor()
              ? Icons.star_rounded
              : (i < rating ? Icons.star_half_rounded : Icons.star_outline_rounded),
          color: AppColors.coral,
          size: 15,
        )),
        const SizedBox(width: 6),
        Text('$rating  ($reviewCount)', style: AppTextStyles.caption),
      ],
    );
  }
}

/// Blush avatar initials circle
class AvatarCircle extends StatelessWidget {
  final String initials;
  final double size;

  const AvatarCircle({super.key, required this.initials, this.size = 44});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(color: AppColors.blush, shape: BoxShape.circle),
    child: Center(
      child: Text(
        initials,
        style: TextStyle(
          color: const Color(0xFF7A3F2C),
          fontWeight: FontWeight.w600,
          fontSize: size * 0.33,
        ),
      ),
    ),
  );
}

/// Section header with optional "See all"
class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const SectionHeader({super.key, required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(title, style: AppTextStyles.h2),
      if (onSeeAll != null)
        GestureDetector(
          onTap: onSeeAll,
          child: Text('See all',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.coral, fontWeight: FontWeight.w600)),
        ),
    ],
  );
}

/// Quantity stepper  –  / 1 +
class QuantityStepper extends StatelessWidget {
  final int value;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const QuantityStepper({super.key, required this.value,
      required this.onIncrement, required this.onDecrement});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: AppColors.blushBg,
      borderRadius: BorderRadius.circular(Rd.pill),
      border: Border.all(color: AppColors.border, width: 0.5),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _btn(Icons.remove, onDecrement),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text('$value', style: AppTextStyles.h3),
        ),
        _btn(Icons.add, onIncrement),
      ],
    ),
  );

  Widget _btn(IconData icon, VoidCallback cb) => GestureDetector(
    onTap: cb,
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Icon(icon, size: 16, color: AppColors.espresso),
    ),
  );
}

/// Thin divider with consistent colour
class AppDivider extends StatelessWidget {
  const AppDivider({super.key});

  @override
  Widget build(BuildContext context) =>
      const Divider(color: AppColors.border, thickness: 0.5, height: 1);
}

/// Blush surface card wrapper
class BlushCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const BlushCard({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) => Container(
    padding: padding ?? const EdgeInsets.all(Sp.md),
    decoration: BoxDecoration(
      color: AppColors.blushBg,
      borderRadius: BorderRadius.circular(Rd.card),
      border: Border.all(color: AppColors.border, width: 0.5),
    ),
    child: child,
  );
}

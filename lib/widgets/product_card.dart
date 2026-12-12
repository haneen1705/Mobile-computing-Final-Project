import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../constants/app_theme.dart';
import '../models/product.dart';
import '../services/cart_service.dart';
import 'product_image.dart';
import 'quantity_stepper.dart';

/// The product card from Figma ("Prod card"), used on Home, Category products,
/// Details (similar products) and Cart ("Did you forget...?").
///
/// A white rounded card with:
///  - a heart (favorite) at the top end and a red "-X %" badge at the top start
///  - the image in a Hero (product.heroTag), so opening Details animates it
///  - the name with a round green "+" button, the brand, and the price
///  - once the product is in the cart, the "+" becomes a  - 2 +  counter
///
/// It is a StatefulWidget because the heart and the counter change.
/// onTap and onAdd are given by the screen that uses it.
class ProductCard extends StatefulWidget {
  final Product product;
  final VoidCallback onTap;
  final VoidCallback? onAdd;

  /// Set to false when the card is on a page that already has a Hero with
  /// the same product (e.g. "similar products" on Details), because two
  /// Heroes with the same tag on one page cause an error.
  final bool useHero;

  /// true in a GridView (Category products): the card fills its grid cell
  /// and shows the image in a green rounded box with the heart on it
  /// (Figma "Prod card" in the Category products frame).
  final bool fill;

  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.onAdd,
    this.useHero = true,
    this.fill = false,
  });

  /// Size from Figma. A horizontal ListView needs a fixed height for its items.
  /// In a GridView use childAspectRatio: ProductCard.width / ProductCard.height.
  static const double width = 154;
  static const double height = 236;

  /// Grid card size from Figma, for childAspectRatio: gridWidth / gridHeight
  static const double gridWidth = 158;
  static const double gridHeight = 259;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  // Redraw this card whenever the cart changes (here, on Details or in Cart)
  @override
  void initState() {
    super.initState();
    CartService.changes.addListener(_onCartChanged);
  }

  @override
  void dispose() {
    CartService.changes.removeListener(_onCartChanged);
    super.dispose();
  }

  void _onCartChanged() {
    if (mounted) setState(() {});
  }

  void _toggleFavorite() {
    setState(() {
      CartService.toggleFavorite(widget.product);
    });
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final isFavorite = CartService.isFavorite(product);
    // dummyjson gives every product a small discount; show the badge only
    // for a real offer (10% or more), like the Figma cards.
    final hasOffer = product.discountPercentage >= 10;
    final quantity = CartService.quantityOf(product);
    // Show the counter only on cards that can add (onAdd given)
    final showCounter = widget.onAdd != null && quantity > 0;

    return SizedBox(
      // null = take the size the GridView gives
      width: widget.fill ? null : ProductCard.width,
      height: widget.fill ? null : ProductCard.height,
      // A Card: white, rounded 24, with a soft shadow (Figma "Prod card").
      // The InkWell inside gives the ripple when the card is tapped.
      child: Card(
        margin: EdgeInsets.zero,
        color: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 1,
        shadowColor: const Color(0x66000000),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          child: Stack(
            children: [
              Padding(
                padding: widget.fill
                    ? const EdgeInsets.fromLTRB(8, 8, 8, 12)
                    : const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Grid card: green image box with the heart on it
                    if (widget.fill)
                      Expanded(child: _buildImageBox(isFavorite))
                    else ...[
                      // Heart at the top end (left in Arabic)
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: GestureDetector(
                          onTap: _toggleFavorite,
                          child: isFavorite
                              ? const Icon(
                                  Icons.favorite,
                                  color: AppColors.error,
                                  size: 24,
                                )
                              : Image.asset(
                                  'assets/images/icons/heart.png',
                                  width: 24,
                                  height: 24,
                                ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      // The image takes all the height that is left (Expanded),
                      // so when the counter row appears the image simply gets
                      // a bit smaller instead of the card overflowing.
                      Expanded(
                        child: SizedBox(
                          width: double.infinity,
                          child: widget.useHero
                              ? Hero(tag: product.heroTag, child: _buildImage())
                              : _buildImage(),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    // Not in the cart: name + green "+" (Figma card)
                    // In the cart: name, then the  - qty +  counter
                    // AnimatedSize grows this part smoothly (and the image
                    // shrinks with it); AnimatedSwitcher fades + into counter.
                    AnimatedSize(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOut,
                      alignment: Alignment.bottomCenter,
                      // Full width all the time, so only the height animates
                      child: SizedBox(
                        width: double.infinity,
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: showCounter
                              ? Column(
                                  key: const ValueKey('counter'),
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildName(),
                                    const SizedBox(height: 4),
                                    Align(
                                      alignment: AlignmentDirectional.centerEnd,
                                      child: QuantityStepper(
                                        quantity: quantity,
                                        onIncrease: () =>
                                            CartService.increase(product),
                                        onDecrease: () =>
                                            CartService.decrease(product),
                                      ),
                                    ),
                                  ],
                                )
                              : Row(
                                  key: const ValueKey('add'),
                                  children: [
                                    Expanded(child: _buildName()),
                                    if (widget.onAdd != null) ...[
                                      const SizedBox(width: 8),
                                      _buildAddButton(),
                                    ],
                                  ],
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      product.brand.isEmpty ? product.category : product.brand,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textHint,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // scaleDown: a long price shrinks a little instead of
                    // overflowing the card
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: _buildPrice(hasOffer),
                    ),
                  ],
                ),
              ),
              // Discount badge in the top start corner (right in Arabic)
              if (hasOffer && !widget.fill)
                PositionedDirectional(
                  top: 0,
                  start: 0,
                  child: Container(
                    width: 50,
                    height: 23,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadiusDirectional.only(
                        topStart: Radius.circular(24),
                        bottomEnd: Radius.circular(24),
                      ),
                    ),
                    child: Text(
                      '-${product.discountPercentage.round()} %',
                      textDirection: TextDirection.ltr,
                      style: AppTheme.numbers(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildName() {
    return Text(
      widget.product.title,
      maxLines: widget.fill ? 2 : 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildAddButton() {
    return Material(
      color: AppColors.primary,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: widget.onAdd,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Image.asset(
            'assets/images/icons/plus.png',
            width: 20,
            height: 20,
          ),
        ),
      ),
    );
  }

  /// New price (dark) and, when there is an offer, the old price in red.
  Widget _buildPrice(bool hasOffer) {
    final product = widget.product;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: product.price.toStringAsFixed(2),
                style: AppTheme.numbers(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDark,
                ),
              ),
              const TextSpan(
                text: ' ${AppStrings.currency}',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
        ),
        if (hasOffer) ...[
          const SizedBox(width: 6),
          Text(
            product.oldPrice.toStringAsFixed(0),
            style: AppTheme.numbers(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.error,
            ).copyWith(decoration: TextDecoration.lineThrough),
          ),
        ],
      ],
    );
  }

  /// The grid card's top: a green rounded box with the image in the middle
  /// and the heart in a small white circle at the top end.
  Widget _buildImageBox(bool isFavorite) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: widget.useHero
                  ? Hero(tag: widget.product.heroTag, child: _buildImage())
                  : _buildImage(),
            ),
          ),
          PositionedDirectional(
            top: 8,
            end: 8,
            child: GestureDetector(
              onTap: _toggleFavorite,
              child: Container(
                width: 30,
                height: 30,
                padding: const EdgeInsets.all(5),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                ),
                child: isFavorite
                    ? const Icon(
                        Icons.favorite,
                        color: AppColors.error,
                        size: 20,
                      )
                    : Image.asset('assets/images/icons/heart.png'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage() {
    // Network image for API products, asset image for our local ones
    return ProductImage(path: widget.product.thumbnail);
  }
}

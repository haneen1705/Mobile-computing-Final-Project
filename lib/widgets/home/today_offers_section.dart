import 'dart:async';

import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';
import '../../constants/app_theme.dart';
import '../../models/home_offer.dart';
import '../../models/product.dart';
import '../../services/cart_service.dart';
import '../quantity_stepper.dart';
import 'section_title.dart';

/// "عروض اليوم": the title, a live countdown chip and a horizontal list of offers.
/// It is a StatefulWidget because the countdown changes every second.
class TodayOffersSection extends StatefulWidget {
  const TodayOffersSection({super.key});

  @override
  State<TodayOffersSection> createState() => _TodayOffersSectionState();
}

class _TodayOffersSectionState extends State<TodayOffersSection> {
  // Time left for today's offers (starts at 03:11:59 like the Figma)
  Duration _timeLeft = const Duration(hours: 3, minutes: 11, seconds: 59);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Every second: remove one second and redraw with setState
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft.inSeconds == 0) {
        timer.cancel();
        return;
      }
      setState(() {
        _timeLeft -= const Duration(seconds: 1);
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel(); // stop the timer when leaving the screen
    super.dispose();
  }

  // 3:11:59 -> "03:11:59"
  String get _formattedTime {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(_timeLeft.inHours);
    final minutes = twoDigits(_timeLeft.inMinutes % 60);
    final seconds = twoDigits(_timeLeft.inSeconds % 60);
    return '$hours:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(
          title: 'عروض اليوم',
          trailing: Container(
            height: 28,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.error,
              borderRadius: BorderRadius.circular(24),
            ),
            // The time is shown left-to-right even though the app is RTL
            child: Text(
              _formattedTime,
              textDirection: TextDirection.ltr,
              style: AppTheme.numbers(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 15),
        SizedBox(
          height: 116,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: todayOffers.length,
            separatorBuilder: (context, index) => const SizedBox(width: 16),
            itemBuilder: (context, index) =>
                _OfferCard(offer: todayOffers[index]),
          ),
        ),
      ],
    );
  }
}

/// One light-green offer card: name, size and old price on the right and the
/// image on the left; under them the price and the add button, which turns
/// into the  - qty +  counter once the offer is in the cart (like ProductCard).
class _OfferCard extends StatefulWidget {
  final HomeOffer offer;

  const _OfferCard({required this.offer});

  @override
  State<_OfferCard> createState() => _OfferCardState();
}

class _OfferCardState extends State<_OfferCard> {
  // The offer as a Product, created once, so CartService can store it
  late final Product _product = widget.offer.toProduct();

  // Redraw when the cart changes (here, on another card or in Cart)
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

  void _add() {
    CartService.add(_product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(AppStrings.addedToCart),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final offer = widget.offer;
    final quantity = CartService.quantityOf(_product);

    return Container(
      width: 200,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.offerCard,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    // No fixed heights here: the name and the size/old price
                    // row are centered in whatever height the card has, so a
                    // font with taller lines can't push them out (overflow).
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Size and the crossed-out old price on one line
                      Row(
                        children: [
                          Text(
                            offer.size,
                            style: const TextStyle(fontSize: 12),
                          ),
                          const SizedBox(width: 8),
                          _price(
                            offer.oldPrice,
                            fontSize: 13,
                            color: AppColors.errorDark,
                            crossedOut: true,
                            decimals: 0,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Image.asset(offer.image, width: 50, fit: BoxFit.contain),
              ],
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 32,
            child: Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: _price(
                      offer.price,
                      fontSize: 16,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                // AnimatedSwitcher fades between the + button and the counter
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: quantity == 0
                      ? _AddButton(key: const ValueKey('add'), onTap: _add)
                      : QuantityStepper(
                          key: const ValueKey('counter'),
                          quantity: quantity,
                          onIncrease: () => CartService.increase(_product),
                          onDecrease: () => CartService.decrease(_product),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // A price with a smaller "ر.س" after it, e.g. "15.00 ر.س"
  Widget _price(
    double value, {
    required double fontSize,
    required Color color,
    bool crossedOut = false,
    int decimals = 2,
  }) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '${value.toStringAsFixed(decimals)} ',
            style: AppTheme.numbers(fontSize: fontSize, color: color),
          ),
          TextSpan(
            text: AppStrings.currency,
            style: TextStyle(
              fontSize: fontSize * 0.65,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
      style: TextStyle(
        decoration: crossedOut ? TextDecoration.lineThrough : null,
        decorationColor: color,
      ),
    );
  }
}

/// Round green "+" (same look as the ProductCard button, 32px).
class _AddButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AddButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: Image.asset(
            'assets/images/icons/plus.png',
            width: 18,
            height: 18,
          ),
        ),
      ),
    );
  }
}

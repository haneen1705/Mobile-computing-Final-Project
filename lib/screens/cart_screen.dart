// OWNER: Person B
// Figma: "Cart page"
// TODO (Person B):
//  - ListView of CartService.items (image, name, price, quantity - / + buttons)
//  - Delete an item with an AlertDialog to confirm
//  - Total at the bottom (CartService.total) and a checkout button
//  - Empty state when the cart is empty (AnimatedOpacity or AnimatedSwitcher is a nice touch)
import 'package:flutter/material.dart';

import '../services/cart_service.dart';
import '../widgets/coming_soon.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('السلة (${CartService.count})')),
      body: const ComingSoon(screenName: 'السلة', owner: 'Person B'),
    );
  }
}

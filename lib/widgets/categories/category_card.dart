import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../models/category.dart';

/// One small card in the Categories grid (Figma "Category card"):
/// a colored rounded Card, the name at the top start, and the picture
/// filling the bottom (the pictures are drawn from the bottom left corner).
class CategoryCard extends StatelessWidget {
  final Category category;
  final VoidCallback onTap;

  const CategoryCard({super.key, required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      color: category.color,
      surfaceTintColor: Colors.transparent,
      elevation: 1,
      shadowColor: const Color(0x1A000000),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            // The picture: under the name, filling the rest of the card
            Positioned(
              top: 26,
              left: 0,
              right: 0,
              bottom: 0,
              child: Image.asset(
                category.image,
                fit: BoxFit.contain,
                alignment: Alignment.bottomLeft,
              ),
            ),
            // The name at the top start (top right in Arabic)
            PositionedDirectional(
              top: 10,
              start: 8,
              end: 24,
              child: Text(
                category.name,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.3,
                  fontWeight: FontWeight.w500,
                  color: AppColors.primaryMedium,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

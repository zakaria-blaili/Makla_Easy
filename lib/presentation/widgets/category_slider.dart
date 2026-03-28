import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:makla_easy/core/theme/app_theme.dart';
import 'package:makla_easy/presentation/providers/restaurant_providers.dart';

class CategorySlider extends ConsumerWidget {
  const CategorySlider({super.key});

  static const _categories = [
    {'icon': CupertinoIcons.tray_full, 'label': 'Restaurants'},
    {'icon': CupertinoIcons.leaf_arrow_circlepath, 'label': 'Healthy'},
    {'icon': CupertinoIcons.scope, 'label': 'Cafes'},
    {'icon': CupertinoIcons.bag_fill, 'label': 'Groceries'},
    {'icon': CupertinoIcons.cart_fill, 'label': 'Markets'},
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final label = category['label'] as String;
          final isSelected = selectedCategory == label;

          return LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = MediaQuery.of(context).size.width;
              final cardWidth = screenWidth < 360 ? 70.0 : 85.0;
              final iconSize = screenWidth < 360 ? 22.0 : 28.0;
              final padding = screenWidth < 360 ? 14.0 : 20.0;
              final fontSize = screenWidth < 360 ? 11.0 : 13.0;
              final borderRadius = screenWidth < 360 ? 16.0 : 20.0;

              return GestureDetector(
                onTap: () {
                  ref.read(selectedCategoryProvider.notifier).state =
                      isSelected ? null : label;
                },
                child: Container(
                  width: cardWidth,
                  margin: const EdgeInsets.only(right: 16),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeInOut,
                        padding: EdgeInsets.all(padding),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryColor
                              : (isDark
                                  ? AppTheme.darkCard
                                  : const Color(0xFFBEBEBE)),
                          borderRadius: BorderRadius.circular(borderRadius),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color:
                                        AppTheme.primaryColor.withOpacity(0.4),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : [],
                        ),
                        child: Icon(
                          category['icon'] as IconData,
                          color: isSelected
                              ? Colors.white
                              : (isDark ? Colors.white70 : Colors.white),
                          size: iconSize,
                        ),
                      ),
                      const SizedBox(height: 8),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: TextStyle(
                          fontSize: fontSize,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected
                              ? AppTheme.primaryColor
                              : (isDark ? Colors.white70 : Colors.black87),
                        ),
                        child: Text(
                          label,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

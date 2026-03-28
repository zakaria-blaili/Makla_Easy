import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:makla_easy/core/theme/app_theme.dart';
import 'package:makla_easy/presentation/pages/cart/cart_page.dart';
import 'package:makla_easy/presentation/pages/favs/favorites_page.dart';
import 'package:makla_easy/presentation/pages/home/home_page.dart';
import 'package:makla_easy/presentation/pages/settings/settings_page.dart';

class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const HomePage(),
    const FavoritesPage(),
    const CartPage(),
    const SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _pages[_selectedIndex]),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.only(top: 8),
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withOpacity(0.35),
              blurRadius: 25,
              spreadRadius: 2,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
          child: Container(
            color: Theme.of(context).cardColor,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;

                // Reduce horizontal padding and icon/text size on small screens
                double horizontalPadding = width < 360 ? 10 : 20;
                double iconSize = width < 360 ? 20 : 24;
                double gap = width < 360 ? 6 : 8;

                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 5, vertical: 10),
                  child: GNav(
                    rippleColor: AppTheme.primaryColor.withOpacity(0.15),
                    hoverColor: AppTheme.primaryColor.withOpacity(0.08),
                    gap: gap,
                    activeColor: AppTheme.primaryColor,
                    iconSize: iconSize,
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPadding,
                      vertical: 10,
                    ),
                    duration: const Duration(milliseconds: 400),
                    tabBackgroundColor:
                        const Color.fromARGB(255, 255, 234, 213),
                    color: const Color.fromARGB(255, 118, 118, 118),
                    selectedIndex: _selectedIndex,
                    onTabChange: (index) =>
                        setState(() => _selectedIndex = index),
                    tabs: [
                      GButton(icon: CupertinoIcons.home, text: AppLocalizations.of(context)?.home ?? 'Home'),
                      GButton(icon: CupertinoIcons.heart, text: AppLocalizations.of(context)?.favs ?? 'Favs'),
                      GButton(icon: CupertinoIcons.cart, text: AppLocalizations.of(context)?.cart ?? 'Cart'),
                      GButton(icon: CupertinoIcons.settings, text: AppLocalizations.of(context)?.settings ?? 'Settings'),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

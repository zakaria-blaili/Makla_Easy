import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:makla_easy/presentation/widgets/restaurants_card.dart';

import '../../providers/favorites_provider.dart';
import '../../widgets/custom_app_bar.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class FavoritesPage extends ConsumerStatefulWidget {
  const FavoritesPage({super.key});

  @override
  ConsumerState<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends ConsumerState<FavoritesPage> {
  @override
  Widget build(BuildContext context) {
    final favoriteRestaurantsAsync = ref.watch(favoriteRestaurantsProvider);
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      child: Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          appBar: CustomAppBar(
            title: l10n.yourFavorites,
            showLocation: false,
          ),
          body: favoriteRestaurantsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
              data: (favoriteRestaurants) {
                return favoriteRestaurants.isEmpty
                    ? Center(child: Text(l10n.noFavoritesYet))
                    : ListView.builder(
                        itemCount: favoriteRestaurants.length,
                        itemBuilder: (context, index) {
                          final restaurant = favoriteRestaurants[index];
                          return RestaurantCard(restaurant: restaurant);
                        },
                      );
              })),
    );
  }
}

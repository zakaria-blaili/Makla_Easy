import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:makla_easy/core/theme/app_theme.dart';
import 'package:makla_easy/core/utils/location_service.dart';
import 'package:makla_easy/presentation/pages/map/location_picker_page.dart';
import 'package:makla_easy/presentation/providers/location_provider.dart';
import 'package:makla_easy/presentation/providers/restaurant_providers.dart';
import 'package:makla_easy/presentation/widgets/category_slider.dart';
import 'package:makla_easy/presentation/widgets/custom_app_bar.dart';
import 'package:makla_easy/presentation/widgets/promo_carousel.dart';
import 'package:makla_easy/presentation/widgets/restaurants_card.dart';
import 'package:makla_easy/presentation/widgets/searchbar_with_filter.dart';
import 'package:makla_easy/presentation/widgets/shimmer_widgets.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  @override
  void initState() {
    super.initState();
    _loadUserLocation();
  }

  Future<void> _loadUserLocation() async {
    final position = await LocationService.getCurrentLocation();
    if (position != null) {
      final latLng = LatLng(position.latitude, position.longitude);
      ref.read(locationCoordinatesProvider.notifier).state = latLng;
      
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        ref.read(locationProvider.notifier).state =
            "${place.locality ?? 'Unknown'}, ${place.country ?? ''}";
      }
    } else {
      ref.read(locationProvider.notifier).state = "Location unavailable";
    }
  }

  Future<void> _goToLocationPicker(BuildContext context) async {
    final newLocation = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LocationPickerPage()),
    );

    if (newLocation != null && newLocation is String) {
      ref.read(locationProvider.notifier).state = newLocation;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Location updated to $newLocation'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userLocation = ref.watch(locationProvider);
    final restaurantsAsync = ref.watch(filteredRestaurantsProvider);
    final query = ref.watch(searchQueryProvider);
    final category = ref.watch(selectedCategoryProvider);
    final l10n = AppLocalizations.of(context)!;

    final hasActiveFilters = query.isNotEmpty || category != null;

    return SafeArea(
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: CustomAppBar(
          title: l10n.welcome,
          showLocation: true,
          location: userLocation,
          onLocationTap: () => _goToLocationPicker(context),
        ),
        body: Column(
          children: [
            // ── Search bar ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: const SearchBarWithFilter(),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    const PromoCarousel(),

                    // ── Categories label ──────────────────────────────
                    Text(
                      l10n.categories,
                      style: GoogleFonts.playfairDisplay(
                        //color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const CategorySlider(),

                    // ── Active-filter chips ───────────────────────────
                    if (hasActiveFilters) ...[
                      const SizedBox(height: 4),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            if (query.isNotEmpty)
                              _FilterChip(
                                label: '"$query"',
                                onRemove: () => ref
                                    .read(searchQueryProvider.notifier)
                                    .state = '',
                              ),
                            if (category != null)
                              _FilterChip(
                                label: category,
                                onRemove: () => ref
                                    .read(selectedCategoryProvider.notifier)
                                    .state = null,
                              ),
                            TextButton(
                              onPressed: () {
                                ref.read(searchQueryProvider.notifier).state =
                                    '';
                                ref
                                    .read(selectedCategoryProvider.notifier)
                                    .state = null;
                              },
                              child: const Text('Clear all',
                                  style:
                                      TextStyle(color: AppTheme.accentColor)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],

                    // ── Available Now label ───────────────────────────
                    Text(
                      l10n.availableNow,
                      style: GoogleFonts.playfairDisplay(
                        //color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // ── Restaurant list ───────────────────────────────
                    restaurantsAsync.when(
                      loading: () => Column(
                        children: List.generate(
                          3,
                          (_) => const RestaurantCardShimmer(),
                        ),
                      ),
                      error: (err, stack) => Center(child: Text('Error: $err')),
                      data: (restaurants) {
                        if (restaurants.isEmpty) {
                          return _EmptySearchState(
                            query: query,
                            category: category,
                            onClear: () {
                              ref.read(searchQueryProvider.notifier).state = '';
                              ref
                                  .read(selectedCategoryProvider.notifier)
                                  .state = null;
                            },
                          );
                        }
                        return Column(
                          children: restaurants
                              .map((r) => RestaurantCard(restaurant: r))
                              .toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── _FilterChip ───────────────────────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onRemove;

  const _FilterChip({required this.label, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.primaryColor.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.primaryColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close_rounded,
                size: 14, color: AppTheme.primaryColor),
          ),
        ],
      ),
    );
  }
}

// ── _EmptySearchState ─────────────────────────────────────────────────────────

class _EmptySearchState extends StatelessWidget {
  final String query;
  final String? category;
  final VoidCallback onClear;

  const _EmptySearchState({
    required this.query,
    required this.category,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(Icons.search_off_rounded, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'No restaurants found',
            style: GoogleFonts.playfairDisplay(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            query.isNotEmpty
                ? 'Nothing matched "$query"'
                : 'No results for category "$category"',
            style: const TextStyle(color: Colors.black38, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: onClear,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Clear filters'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primaryColor,
              side: const BorderSide(color: AppTheme.primaryColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

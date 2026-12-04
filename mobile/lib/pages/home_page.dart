import 'package:material_ui/material_ui.dart';

import '../models/place.dart';
import '../services/place_api_service.dart';
import '../widgets/category_item.dart';
import '../widgets/destination_card.dart';
import '../widgets/home_header.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.apiService});

  final PlaceApiService? apiService;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final PlaceApiService _api;
  late Future<List<Place>> _places;
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final _favorites = <int>{};
  bool _showFavorites = false;

  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? PlaceApiService();
    _places = _api.getAllPlace();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    if (widget.apiService == null) _api.close();
    super.dispose();
  }

  void _onSearchChanged() => setState(() {});

  void _reload() {
    final request = _api.getAllPlace();
    setState(() {
      _places = request;
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      backgroundColor: const Color(0xFF8560DB),
      body: SafeArea(
        bottom: false,
        child: ColoredBox(
          color: const Color(0xFFFAFAFC),
          child: Column(
            children: [
              HomeHeader(
                searchController: _searchController,
                searchFocusNode: _searchFocusNode,
                compact: keyboardOpen,
              ),
              if (!keyboardOpen)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CategoryItem(
                        label: 'Hotels',
                        icon: Icons.apartment_rounded,
                        backgroundColor: const Color(0xFFFCE8DD),
                        iconColor: const Color(0xFFF4A16D),
                        onTap: () =>
                            _showMessage('Hotel bookings are coming soon.'),
                      ),
                      const SizedBox(width: 16),
                      CategoryItem(
                        label: 'Flights',
                        icon: Icons.flight_rounded,
                        backgroundColor: const Color(0xFFFADFE3),
                        iconColor: const Color(0xFFEC8A95),
                        onTap: () =>
                            _showMessage('Flight bookings are coming soon.'),
                      ),
                      const SizedBox(width: 16),
                      CategoryItem(
                        label: 'All',
                        icon: Icons.travel_explore_rounded,
                        backgroundColor: const Color(0xFFD7F1EF),
                        iconColor: const Color(0xFF65C4BF),
                        onTap: () {
                          _searchController.clear();
                          setState(() => _showFavorites = false);
                        },
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 10, 14, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _showFavorites
                            ? 'Saved Destinations'
                            : 'Popular Destinations',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Refresh destinations',
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh_rounded, size: 20),
                      color: const Color(0xFF817493),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FutureBuilder<List<Place>>(
                  future: _places,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return _StatusMessage(
                        icon: Icons.cloud_off_rounded,
                        title: 'A little detour',
                        message: snapshot.error is PlaceApiException
                            ? (snapshot.error! as PlaceApiException).message
                            : 'We could not load destinations. Please try again.',
                        onRetry: _reload,
                      );
                    }
                    final allPlaces = snapshot.data ?? const <Place>[];
                    final query = _searchController.text.trim().toLowerCase();
                    final places = allPlaces.where((place) {
                      return place.name.toLowerCase().contains(query) &&
                          (!_showFavorites || _favorites.contains(place.id));
                    }).toList();
                    if (places.isEmpty) {
                      return _StatusMessage(
                        icon: Icons.explore_off_outlined,
                        title: allPlaces.isEmpty
                            ? 'No destinations yet'
                            : _showFavorites && query.isEmpty
                            ? 'Save your next adventure'
                            : 'No destinations found',
                        message: allPlaces.isEmpty
                            ? 'Check back soon for somewhere new to explore.'
                            : _showFavorites && query.isEmpty
                            ? 'Tap the heart on a destination to save it here.'
                            : 'Try another destination or clear your search.',
                        onRetry: allPlaces.isEmpty ? _reload : null,
                      );
                    }
                    return GridView.builder(
                      key: ValueKey(_showFavorites),
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 0.96,
                          ),
                      itemCount: places.length,
                      itemBuilder: (context, index) {
                        final place = places[index];
                        return DestinationCard(
                          key: ValueKey(place.id),
                          place: place,
                          imageUrl: _api.imageUrl(place),
                          isFavorite: _favorites.contains(place.id),
                          onFavoritePressed: () => setState(() {
                            if (!_favorites.add(place.id)) {
                              _favorites.remove(place.id);
                            }
                          }),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: keyboardOpen
          ? null
          : Material(
              color: Colors.white,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _NavigationItem(
                        icon: Icons.home_rounded,
                        label: 'HOME',
                        selected: !_showFavorites,
                        onTap: () => setState(() => _showFavorites = false),
                      ),
                      IconButton(
                        tooltip: 'Search destinations',
                        onPressed: () {
                          setState(() => _showFavorites = false);
                          _searchFocusNode.requestFocus();
                        },
                        icon: const Icon(Icons.search_rounded),
                        color: const Color(0xFFD2CDE5),
                      ),
                      _NavigationItem(
                        icon: Icons.favorite_rounded,
                        label: 'SAVED',
                        selected: _showFavorites,
                        onTap: () => setState(() => _showFavorites = true),
                      ),
                      IconButton(
                        tooltip: 'Profile',
                        onPressed: () =>
                            _showMessage('Your next adventure starts here.'),
                        icon: const Icon(Icons.person_rounded),
                        color: const Color(0xFFD2CDE5),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFF0ECFA) : Colors.transparent,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Icon(
                icon,
                color: selected
                    ? const Color(0xFF7560D4)
                    : const Color(0xFFD2CDE5),
              ),
              if (selected) ...[
                const SizedBox(width: 5),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF7560D4),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusMessage extends StatelessWidget {
  const _StatusMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.onRetry,
  });

  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFF9985C4), size: 38),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: onRetry,
                child: const Text('Try again'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

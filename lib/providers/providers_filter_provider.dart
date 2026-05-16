import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/provider_model.dart';
import '../data/mock_providers.dart';

// ── Filter state ──────────────────────────────────────────────────────────────

class ProvidersFilter {
  final String? city;
  final String? category;
  final String searchQuery;
  final bool showAvailableOnly;

  const ProvidersFilter({
    this.city,
    this.category,
    this.searchQuery = '',
    this.showAvailableOnly = false,
  });

  ProvidersFilter copyWith({
    Object? city = _sentinel,
    Object? category = _sentinel,
    String? searchQuery,
    bool? showAvailableOnly,
  }) {
    return ProvidersFilter(
      city: city == _sentinel ? this.city : city as String?,
      category: category == _sentinel ? this.category : category as String?,
      searchQuery: searchQuery ?? this.searchQuery,
      showAvailableOnly: showAvailableOnly ?? this.showAvailableOnly,
    );
  }
}

const _sentinel = Object();

// ── Providers ─────────────────────────────────────────────────────────────────

final providersFilterProvider =
    NotifierProvider<_FilterNotifier, ProvidersFilter>(_FilterNotifier.new);

class _FilterNotifier extends Notifier<ProvidersFilter> {
  @override
  ProvidersFilter build() => const ProvidersFilter();

  void update(ProvidersFilter newFilter) {
    state = newFilter;
  }
}

final filteredProvidersProvider = Provider<List<ProviderModel>>((ref) {
  final filter = ref.watch(providersFilterProvider);
  return mockProviders.where((p) {
    if (filter.city != null && p.city != filter.city) { return false; }
    if (filter.category != null &&
        !p.serviceCategories.contains(filter.category)) { return false; }
    if (filter.showAvailableOnly && !p.isAvailable) { return false; }
    if (filter.searchQuery.isNotEmpty) {
      final q = filter.searchQuery.toLowerCase();
      return p.name.toLowerCase().contains(q) ||
          p.serviceCategories.any((s) => s.toLowerCase().contains(q)) ||
          p.location.toLowerCase().contains(q);
    }
    return true;
  }).toList()
    ..sort((a, b) => b.rating.compareTo(a.rating));
});

const List<String> kCities = ['Islamabad', 'Lahore', 'Karachi'];

const List<String> kCategories = [
  'AC Technician',
  'Plumber',
  'Electrician',
  'Home Tutor',
  'Beautician',
  'Carpenter',
  'Painter',
  'Mechanic',
];

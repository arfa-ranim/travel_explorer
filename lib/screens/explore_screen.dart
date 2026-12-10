import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/countries_provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/country_card.dart';
import '../widgets/error_view.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<CountriesProvider>();
    final favCount = context.watch<FavoritesProvider>().count;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Travel Explorer'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              children: [
                const Icon(Icons.favorite, color: Colors.red),
                const SizedBox(width: 4),
                Text('$favCount'),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search a country',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) =>
                  context.read<CountriesProvider>().setQuery(value),
            ),
          ),
          // Region filter + sort
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                const Text('Region: '),
                DropdownButton<String>(
                  value: p.region,
                  items: p.regions
                      .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                      .toList(),
                  onChanged: (value) =>
                      context.read<CountriesProvider>().setRegion(value!),
                ),
                const Spacer(),
                const Text('Sort: '),
                DropdownButton<SortBy>(
                  value: p.sortBy,
                  items: const [
                    DropdownMenuItem(value: SortBy.name, child: Text('Name')),
                    DropdownMenuItem(
                        value: SortBy.population, child: Text('Population')),
                  ],
                  onChanged: (value) =>
                      context.read<CountriesProvider>().setSort(value!),
                ),
              ],
            ),
          ),
          Expanded(child: _buildContent(context, p)),
        ],
      ),
    );
  }

  // The 3 states: loading, error, done
  Widget _buildContent(BuildContext context, CountriesProvider p) {
    switch (p.status) {
      case Status.loading:
        return const Center(child: CircularProgressIndicator());
      case Status.error:
        return ErrorView(
          message: p.error!,
          canRetry: p.canRetry,
          onRetry: () => context.read<CountriesProvider>().load(),
        );
      case Status.done:
        final list = p.visible;
        if (list.isEmpty) {
          return const Center(child: Text('No country matches your search'));
        }
        // Pull to refresh
        return RefreshIndicator(
          onRefresh: () => context.read<CountriesProvider>().load(),
          child: GridView.builder(
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.85,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: list.length,
            itemBuilder: (context, i) =>
                CountryCard(key: ValueKey(list[i].name), country: list[i]),
          ),
        );
    }
  }
}
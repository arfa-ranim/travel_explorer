import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/trip.dart';
import '../providers/countries_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/trips_provider.dart';
import 'detail_screen.dart';

class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favs = context.watch<FavoritesProvider>().all;
    final trips = context.watch<TripsProvider>().all;
    final countries = context.watch<CountriesProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('My Trips')),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Favorites',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          if (favs.isEmpty)
            const ListTile(title: Text('No favorites yet. Tap a ♥!')),
          for (final code in favs)
            Builder(builder: (context) {
              final country = countries.byCode(code); // null if not loaded
              return ListTile(
                leading: const Icon(Icons.favorite, color: Colors.red),
                title: Text(country?.name ?? code),
                subtitle: Text(country?.capital ?? ''),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () =>
                      context.read<FavoritesProvider>().toggle(code),
                ),
                onTap: country == null
                    ? null
                    : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DetailScreen(country: country),
                  ),
                ),
              );
            }),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Planned trips',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          if (trips.isEmpty)
            const ListTile(
                title: Text('No trips yet. Open a country → Plan a trip')),
          for (final trip in trips)
            ListTile(
              leading: const Icon(Icons.flight),
              title: Text(trip.countryName),
              subtitle: Text(
                '${formatDate(trip.start)} → ${formatDate(trip.end)}'
                    '${trip.notes.isEmpty ? '' : '\n${trip.notes}'}',
              ),
              isThreeLine: trip.notes.isNotEmpty,
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => context.read<TripsProvider>().remove(trip),
              ),
            ),
        ],
      ),
    );
  }
}
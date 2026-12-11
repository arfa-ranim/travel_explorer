import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/favorites_provider.dart';
import '../widgets/weather_card.dart';
import 'add_trip_screen.dart';
import '../widgets/budget_card.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.country});

  final Country country;

  @override
  Widget build(BuildContext context) {
    final isFav = context.watch<FavoritesProvider>().isFavorite(country.code);

    return Scaffold(
      // The AppBar adds the back arrow automatically.
      appBar: AppBar(
        title: Text(country.name),
        actions: [
          IconButton(
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: Colors.red,
            ),
            onPressed: () =>
                context.read<FavoritesProvider>().toggle(country.code),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              country.flagUrl,
              height: 180,
              fit: BoxFit.cover,
              webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
              errorBuilder: (_, __, ___) => const Icon(Icons.flag, size: 80),
            ),
          ),
          const SizedBox(height: 16),
          _info(Icons.location_city, 'Capital', country.capital),
          _info(Icons.public, 'Region', country.region),
          _info(Icons.people, 'Population', '${country.population}'),
          _info(Icons.straighten, 'Area', '${country.area.round()} km²'),
          _info(Icons.payments, 'Currency',
              country.currency.isEmpty ? 'N/A' : country.currency),
          const SizedBox(height: 16),
          WeatherCard(country: country), // 2nd API (Open-Meteo)
          const SizedBox(height: 16),
          BudgetCard(country: country), // personal twist (Frankfurter)
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.flight_takeoff),
            label: const Text('Plan a trip'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddTripScreen(country: country),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Small helper that builds one info line.
  Widget _info(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      trailing: Text(value),
    );
  }
}
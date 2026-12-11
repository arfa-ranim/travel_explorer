import 'package:flutter/material.dart';

import '../models/country.dart';
import '../models/weather.dart';
import '../services/weather_service.dart';

// Weather is used by ONE screen only -> FutureBuilder.
class WeatherCard extends StatefulWidget {
  const WeatherCard({super.key, required this.country});

  final Country country;

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  late Future<Weather> _weather;

  @override
  void initState() {
    super.initState();
    _weather = _load(); // created ONCE, not in build()
  }

  // Chaining: the country's lat/lng go into the weather API.
  Future<Weather> _load() {
    return WeatherService().fetch(widget.country.lat, widget.country.lng);
  }

  // Picks an icon from the weather code (same ranges as description).
  IconData _iconFor(int code) {
    if (code == 0) return Icons.wb_sunny;
    if (code <= 3) return Icons.wb_cloudy;
    if (code <= 48) return Icons.foggy;
    if (code <= 67) return Icons.water_drop;
    if (code <= 77) return Icons.ac_unit;
    if (code <= 82) return Icons.umbrella;
    return Icons.thunderstorm;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FutureBuilder<Weather>(
          future: _weather,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Column(
                children: [
                  const Text('Could not load the weather'),
                  TextButton(
                    onPressed: () => setState(() => _weather = _load()),
                    child: const Text('Retry'),
                  ),
                ],
              );
            }
            final w = snapshot.data!;
            return Row(
              children: [
                Icon(_iconFor(w.code), size: 40, color: Colors.orange),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${w.temperature} °C',
                        style: const TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold)),
                    Text(w.description),
                    Text('Wind ${w.windSpeed} km/h'),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
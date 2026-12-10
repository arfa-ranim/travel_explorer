import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/favorites_provider.dart';
import '../screens/detail_screen.dart';

// One reusable card = flag + name + capital + heart. Tap -> detail.
class CountryCard extends StatelessWidget {
  const CountryCard({super.key, required this.country});

  final Country country;

  @override
  Widget build(BuildContext context) {
    final isFav = context.watch<FavoritesProvider>().isFavorite(country.code);

    return Card(
      clipBehavior: Clip.antiAlias, // rounded corners also cut the image
      child: InkWell(
        // Tap -> open the detail screen
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetailScreen(country: country)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Image.network(
                country.flagUrl,
                width: double.infinity,
                fit: BoxFit.cover,
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                errorBuilder: (_, __, ___) => const Icon(Icons.flag, size: 48),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 0, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          country.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          country.capital,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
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
            ),
          ],
        ),
      ),
    );
  }
}
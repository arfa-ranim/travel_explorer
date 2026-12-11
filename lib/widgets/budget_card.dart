import 'package:flutter/material.dart';

import '../models/country.dart';
import '../services/currency_service.dart';

// PERSONAL TWIST: Trip budget
// The user types a daily budget in EUR, we show it in the local currency.
class BudgetCard extends StatefulWidget {
  const BudgetCard({super.key, required this.country});

  final Country country;

  @override
  State<BudgetCard> createState() => _BudgetCardState();
}

class _BudgetCardState extends State<BudgetCard> {
  final _service = CurrencyService();
  final _controller = TextEditingController(text: '50');
  late Future<double?> _rate; // null = currency not supported

  @override
  void initState() {
    super.initState();
    _rate = _loadRate(); // loaded ONCE, not on every keystroke
  }

  @override
  void dispose() {
    _controller.dispose(); // free the controller's memory
    super.dispose();
  }

  Future<double?> _loadRate() async {
    final code = widget.country.currency;
    if (code.isEmpty) return null;
    // Check BEFORE calling: some currencies (like TND) are not supported.
    final supported = await _service.fetchSupported();
    if (!supported.containsKey(code)) return null;
    return _service.fetchRate('EUR', code);
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.country.currency;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Trip budget',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Daily budget (EUR)',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}), // redraw the result
            ),
            const SizedBox(height: 8),
            FutureBuilder<double?>(
              future: _rate,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const LinearProgressIndicator();
                }
                if (snapshot.hasError) {
                  return TextButton(
                    onPressed: () => setState(() => _rate = _loadRate()),
                    child: const Text('Could not load the rate. Retry'),
                  );
                }
                final rate = snapshot.data;
                if (rate == null) {
                  if (code.isEmpty) {
                    return const Text('This country has no currency');
                  }
                  return Text('Currency $code is not supported for conversion');
                }
                final budget = double.tryParse(_controller.text) ?? 0;
                final result = budget * rate;
                return Text(
                  '= ${result.toStringAsFixed(2)} $code per day',
                  style: const TextStyle(fontSize: 18),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
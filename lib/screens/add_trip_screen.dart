import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/trip.dart';
import '../providers/trips_provider.dart';

// Plan a trip (destination, dates, notes)
class AddTripScreen extends StatefulWidget {
  const AddTripScreen({super.key, required this.country});

  final Country country;

  @override
  State<AddTripScreen> createState() => _AddTripScreenState();
}

class _AddTripScreenState extends State<AddTripScreen> {
  // Form fields = LOCAL state (only this screen uses them).
  DateTime? _start;
  DateTime? _end;
  final _notes = TextEditingController();

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? now : (_start ?? now),
      firstDate: isStart ? now : (_start ?? now), // end can't be before start
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _start = picked;
        if (_end != null && _end!.isBefore(picked)) _end = null;
      } else {
        _end = picked;
      }
    });
  }

  void _save() {
    if (_start == null || _end == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please pick both dates')),
      );
      return;
    }
    final trip = Trip(
      countryCode: widget.country.code,
      countryName: widget.country.name,
      start: _start!,
      end: _end!,
      notes: _notes.text,
    );
    context.read<TripsProvider>().add(trip);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Trip to ${widget.country.name}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.calendar_today),
              label: Text(_start == null
                  ? 'Pick start date'
                  : 'Start: ${formatDate(_start!)}'),
              onPressed: () => _pickDate(isStart: true),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.event),
              label: Text(
                  _end == null ? 'Pick end date' : 'End: ${formatDate(_end!)}'),
              onPressed: () => _pickDate(isStart: false),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notes,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _save, child: const Text('Save trip')),
          ],
        ),
      ),
    );
  }
}
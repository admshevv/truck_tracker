import 'package:flutter/material.dart';

import 'truck.dart';

// Pops true when the user wants to edit the truck.
class DetailsPage extends StatefulWidget {
  const DetailsPage({super.key, required this.truck});

  final Truck truck;

  @override
  State<DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<DetailsPage> {
  final _trip = TextEditingController();

  @override
  void dispose() {
    _trip.dispose();
    super.dispose();
  }

  void _add() {
    final text = _trip.text.trim();
    if (text.isEmpty) return;
    final date = DateTime.now().toString().substring(0, 10);
    setState(() => widget.truck.trips.insert(0, '$date|$text'));
    _trip.clear();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.truck;
    return Scaffold(
      appBar: AppBar(
        title: Text(t.plate),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.person),
                      title: Text(t.driver),
                      subtitle: const Text('Driver'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.route),
                      title: Text(t.route),
                      subtitle: const Text('Route'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.info),
                      title: Text(t.status),
                      subtitle: const Text('Status'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _trip,
                onSubmitted: (_) => _add(),
                decoration: InputDecoration(
                  labelText: 'Log a trip',
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: _add,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (t.trips.isEmpty) const Text('No trips logged yet.'),
              for (final trip in t.trips)
                ListTile(
                  leading: const Icon(Icons.timeline),
                  title: Text(trip.substring(11)),
                  subtitle: Text(trip.substring(0, 10)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

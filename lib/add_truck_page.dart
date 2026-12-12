import 'package:flutter/material.dart';

import 'truck.dart';

class AddTruckPage extends StatefulWidget {
  const AddTruckPage({super.key, this.truck});

  final Truck? truck;

  @override
  State<AddTruckPage> createState() => _AddTruckPageState();
}

class _AddTruckPageState extends State<AddTruckPage> {
  final _form = GlobalKey<FormState>();
  late final _plate = TextEditingController(text: widget.truck?.plate);
  late final _driver = TextEditingController(text: widget.truck?.driver);
  late final _route = TextEditingController(text: widget.truck?.route);
  late String _status = widget.truck?.status ?? statuses.first;

  @override
  void dispose() {
    _plate.dispose();
    _driver.dispose();
    _route.dispose();
    super.dispose();
  }

  Widget _field(TextEditingController c, String label) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      controller: c,
      decoration: InputDecoration(labelText: label),
      validator: (v) => v!.trim().isEmpty ? 'Required' : null,
    ),
  );

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      Truck(
        _plate.text.trim(),
        _driver.text.trim(),
        _route.text.trim(),
        _status,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.truck == null ? 'Add truck' : 'Edit truck'),
        actions: [
          if (widget.truck != null)
            IconButton(
              tooltip: 'Delete truck',
              icon: const Icon(Icons.delete),
              onPressed: () => Navigator.pop(context, true),
            ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const CircleAvatar(
                  radius: 44,
                  child: Icon(Icons.local_shipping, size: 44),
                ),
                const SizedBox(height: 24),
                _field(_plate, 'Plate number'),
                _field(_driver, 'Driver'),
                _field(_route, 'Route (e.g. Garowe to Bosaso)'),
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: [
                    for (final s in statuses)
                      DropdownMenuItem(value: s, child: Text(s)),
                  ],
                  onChanged: (v) => _status = v!,
                ),
                const SizedBox(height: 24),
                FilledButton(onPressed: _save, child: const Text('Save truck')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

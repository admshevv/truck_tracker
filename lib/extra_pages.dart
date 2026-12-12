import 'dart:math';

import 'package:flutter/material.dart';

import 'truck.dart';

class DriversView extends StatelessWidget {
  const DriversView(this.trucks, {super.key});

  final List<Truck> trucks;

  @override
  Widget build(BuildContext context) {
    if (trucks.isEmpty) return const Center(child: Text('No drivers yet.'));
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        for (final t in trucks)
          Card(
            child: ListTile(
              leading: CircleAvatar(child: Text(t.driver[0].toUpperCase())),
              title: Text(t.driver),
              subtitle: Text('${t.plate}, ${t.route}'),
              trailing: Text('${t.trips.length} trips'),
            ),
          ),
      ],
    );
  }
}

class ReportsView extends StatelessWidget {
  const ReportsView(this.trucks, this.colors, {super.key});

  final List<Truck> trucks;
  final Map<String, Color> colors;

  int _count(String s) => trucks.where((t) => t.status == s).length;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Fleet status',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        Center(
          child: CustomPaint(
            size: const Size(220, 220),
            painter: _Donut([
              for (final s in statuses) (_count(s), colors[s]!),
            ]),
          ),
        ),
        const SizedBox(height: 24),
        for (final s in statuses)
          ListTile(
            leading: Icon(Icons.circle, color: colors[s]),
            title: Text(s),
            trailing: Text('${_count(s)}'),
          ),
        ListTile(
          leading: const Icon(Icons.timeline),
          title: const Text('Trips logged'),
          trailing: Text(
            '${trucks.fold<int>(0, (sum, t) => sum + t.trips.length)}',
          ),
        ),
      ],
    );
  }
}

class _Donut extends CustomPainter {
  _Donut(this.parts);

  final List<(int, Color)> parts;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(20);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 40;
    final total = parts.fold<int>(0, (sum, p) => sum + p.$1);
    if (total == 0) {
      canvas.drawArc(rect, 0, 2 * pi, false, paint..color = Colors.grey);
      return;
    }
    var start = -pi / 2;
    for (final (n, color) in parts) {
      final sweep = 2 * pi * n / total;
      canvas.drawArc(rect, start, sweep, false, paint..color = color);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_Donut old) => true;
}

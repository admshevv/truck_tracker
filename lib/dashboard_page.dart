import 'package:flutter/material.dart';

import 'add_truck_page.dart';
import 'details_page.dart';
import 'extra_pages.dart';
import 'main.dart';
import 'sign_in_page.dart';
import 'store.dart';
import 'truck.dart';

const _colors = {
  'On road': Color(0xFF16A34A),
  'Idle': Color(0xFFD97706),
  'Repair': Color(0xFFDC2626),
};
const _icons = {
  'On road': Icons.route,
  'Idle': Icons.pause_circle,
  'Repair': Icons.build_circle,
};

BoxDecoration _card(BuildContext c) => BoxDecoration(
  color: Theme.of(c).cardColor,
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: Theme.of(c).dividerColor),
);

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, required this.name, required this.email});

  final String name, email;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<Truck> _trucks = [];
  String _query = '';
  String _filter = 'All';
  int _tab = 0;
  bool _loaded = false; // blocks saving over data we never read

  @override
  void initState() {
    super.initState();
    Store.loadTrucks(widget.email)
        .then((list) {
          if (!mounted) return;
          setState(() {
            _trucks = list;
            _loaded = true;
          });
        })
        .catchError((e) {
          if (!mounted) return;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Could not load trucks: $e')));
        });
  }

  int _count(String s) => _trucks.where((t) => t.status == s).length;

  Future<void> _open([Truck? truck]) async {
    if (!_loaded) return;
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddTruckPage(truck: truck)),
    );
    if (result == null || !mounted) return;
    final i = truck == null ? -1 : _trucks.indexOf(truck);
    if (result is Truck && truck != null) result.trips.addAll(truck.trips);
    setState(() {
      if (result is Truck) {
        i < 0 ? _trucks.add(result) : _trucks[i] = result;
      } else if (i >= 0) {
        _trucks.removeAt(i);
      }
    });
    await Store.saveTrucks(widget.email, _trucks);
  }

  Future<void> _details(Truck t) async {
    final edit = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailsPage(truck: t)),
    );
    if (!mounted) return;
    setState(() {});
    await Store.saveTrucks(widget.email, _trucks);
    if (edit == true && mounted) await _open(t);
  }

  Widget _stat(String label, int n, IconData icon, Color color, double w) =>
      Container(
        width: w,
        padding: const EdgeInsets.all(18),
        decoration: _card(context),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$n',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(label),
              ],
            ),
          ],
        ),
      );

  Widget _truckCard(Truck t, double w) {
    final color = _colors[t.status]!;
    return SizedBox(
      width: w,
      child: Material(
        color: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Theme.of(context).dividerColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _details(t),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(height: 6, color: color),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.local_shipping, color: blue),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            t.plate,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Chip(
                          avatar: Icon(_icons[t.status], color: color),
                          label: Text(t.status),
                          backgroundColor: color.withValues(alpha: 0.1),
                          side: BorderSide.none,
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      children: [
                        const Icon(Icons.person, size: 18),
                        const SizedBox(width: 8),
                        Expanded(child: Text('Driver: ${t.driver}')),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.place, size: 18),
                        const SizedBox(width: 8),
                        Expanded(child: Text('Route: ${t.route}')),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase();
    final shown = _trucks
        .where(
          (t) =>
              (_filter == 'All' || t.status == _filter) &&
              '${t.plate} ${t.driver} ${t.route}'.toLowerCase().contains(q),
        )
        .toList();
    final active = _trucks.isEmpty ? 0.0 : _count('On road') / _trucks.length;

    final wide = MediaQuery.sizeOf(context).width > 800;
    const tabs = [
      (Icons.dashboard, 'Dashboard'),
      (Icons.people, 'Drivers'),
      (Icons.pie_chart, 'Reports'),
    ];
    final Widget home = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: LayoutBuilder(
            builder: (context, box) {
              final w = box.maxWidth;
              final statW = w > 800 ? (w - 36) / 4 : (w - 12) / 2;
              final cardW = w > 900
                  ? (w - 24) / 3
                  : w > 600
                  ? (w - 12) / 2
                  : w;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: const LinearGradient(
                        colors: [blue, Color(0xFF0F1F66)],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hi, ${widget.name}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${_count('On road')} of ${_trucks.length} trucks on the road',
                          style: const TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 16),
                        LinearProgressIndicator(
                          value: active,
                          minHeight: 10,
                          color: yellow,
                          backgroundColor: Colors.white24,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _stat(
                        'Total',
                        _trucks.length,
                        Icons.local_shipping,
                        blue,
                        statW,
                      ),
                      for (final s in statuses)
                        _stat(s, _count(s), _icons[s]!, _colors[s]!, statW),
                    ],
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    onChanged: (v) => setState(() => _query = v),
                    decoration: const InputDecoration(
                      hintText: 'Search plate, driver or route',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final s in ['All', ...statuses])
                        ChoiceChip(
                          label: Text(s),
                          selected: _filter == s,
                          onSelected: (_) => setState(() => _filter = s),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (shown.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(40),
                      decoration: _card(context),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.local_shipping_outlined,
                            size: 56,
                            color: blue,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No trucks to show. Add one or change the filter.',
                          ),
                        ],
                      ),
                    )
                  else
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [for (final t in shown) _truckCard(t, cardW)],
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
    final pages = [home, DriversView(_trucks), ReportsView(_trucks, _colors)];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: blue,
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            Icon(Icons.local_shipping, color: yellow),
            SizedBox(width: 10),
            Text('Truck Tracker'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Dark mode',
            icon: const Icon(Icons.dark_mode),
            onPressed: () => darkMode.value = !darkMode.value,
          ),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Store.logout();
              if (!context.mounted) return;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const SignInPage()),
              );
            },
          ),
        ],
      ),
      body: Row(
        children: [
          if (wide)
            NavigationRail(
              selectedIndex: _tab,
              labelType: NavigationRailLabelType.all,
              onDestinationSelected: (i) => setState(() => _tab = i),
              destinations: [
                for (final (icon, label) in tabs)
                  NavigationRailDestination(
                    icon: Icon(icon),
                    label: Text(label),
                  ),
              ],
            ),
          Expanded(child: pages[_tab]),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: (i) => setState(() => _tab = i),
              destinations: [
                for (final (icon, label) in tabs)
                  NavigationDestination(icon: Icon(icon), label: label),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: yellow,
        foregroundColor: Colors.black,
        onPressed: _open,
        icon: const Icon(Icons.add),
        label: const Text('Add truck'),
      ),
    );
  }
}

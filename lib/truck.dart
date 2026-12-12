const statuses = ['On road', 'Idle', 'Repair'];

class Truck {
  Truck(this.plate, this.driver, this.route, this.status, [List<String>? trips])
    : trips = trips ?? [];

  final List<String> trips;

  final String plate, driver, route, status;

  Map<String, dynamic> toJson() => {
    'plate': plate,
    'driver': driver,
    'route': route,
    'status': status,
    'trips': trips,
  };

  factory Truck.fromJson(Map<String, dynamic> j) => Truck(
    j['plate'],
    j['driver'],
    j['route'],
    j['status'],
    List<String>.from(j['trips'] ?? []),
  );
}

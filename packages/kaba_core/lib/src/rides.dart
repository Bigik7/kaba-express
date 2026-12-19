import 'domain.dart';

enum RideVehicle {
  moto('moto', 'Moto', 'Petit colis, rapide', 800, 90),
  tricycle('tricycle', 'Tricycle', 'Marchandises', 1200, 140),
  fourgon('fourgon', 'Fourgon', 'Gros colis', 1800, 180),
  camionnette('camionnette', 'Camionnette', 'Colis multiples', 2200, 200),
  pickup('pickup', 'Pick-up', 'Grand volume', 1600, 160),
  camion('camion', 'Camion', 'Déménagement, charge lourde', 3500, 280);

  const RideVehicle(this.wire, this.label, this.subtitle, this.baseFcfa, this.perKmFcfa);

  final String wire;
  final String label;
  final String subtitle;
  final int baseFcfa;
  final int perKmFcfa;

  static RideVehicle fromWire(String value) {
    return RideVehicle.values.firstWhere(
      (vehicle) => vehicle.wire == value,
      orElse: () => RideVehicle.moto,
    );
  }
}

/// Arrondit au multiple de 50 FCFA le plus proche. Jamais de montant comme 3 013.
int roundFcfaTo50(int amount) {
  if (amount <= 0) return 0;
  final rounded = ((amount + 25) ~/ 50) * 50;
  return rounded < 50 ? 50 : rounded;
}

class RideQuote {
  const RideQuote({
    required this.vehicle,
    required this.priceFcfa,
    required this.durationMin,
    required this.distanceKm,
  });

  final RideVehicle vehicle;
  final int priceFcfa;
  final int durationMin;
  final double distanceKm;
}

class Ride {
  const Ride({
    required this.id,
    required this.pickup,
    required this.dropoff,
    required this.vehicle,
    required this.priceFcfa,
    required this.durationMin,
    required this.distanceKm,
    required this.status,
    required this.pin,
    required this.zoneCode,
    this.courierName,
    this.clientName,
  });

  final String id;
  final String pickup;
  final String dropoff;
  final RideVehicle vehicle;
  final int priceFcfa;
  final int durationMin;
  final double distanceKm;
  final OrderStatus status;
  final String pin;
  final String zoneCode;
  final String? courierName;
  final String? clientName;

  bool get isActive =>
      status != OrderStatus.delivered &&
      status != OrderStatus.cancelled &&
      status != OrderStatus.closed;

  int get timelineIndex => switch (status) {
        OrderStatus.assigned => 1,
        OrderStatus.pickingUp || OrderStatus.pickedUp => 2,
        OrderStatus.delivering => 3,
        OrderStatus.delivered || OrderStatus.closed => 4,
        _ => 0,
      };

  String get qrPayload => 'KABA-PICKUP:$id:$pin';

  String get statusLabel => switch (status) {
        OrderStatus.created => 'Recherche livreur',
        OrderStatus.assigned => 'Livreur trouvé',
        OrderStatus.pickingUp => 'Départ',
        OrderStatus.pickedUp => 'Colis récupéré',
        OrderStatus.delivering => 'Livraison',
        OrderStatus.delivered => 'Livré',
        OrderStatus.cancelled => 'Annulée',
        _ => status.label,
      };

  Ride copyWith({OrderStatus? status, String? courierName}) {
    return Ride(
      id: id,
      pickup: pickup,
      dropoff: dropoff,
      vehicle: vehicle,
      priceFcfa: priceFcfa,
      durationMin: durationMin,
      distanceKm: distanceKm,
      status: status ?? this.status,
      pin: pin,
      zoneCode: zoneCode,
      courierName: courierName ?? this.courierName,
      clientName: clientName,
    );
  }
}

RideQuote quoteRide({
  required RideVehicle vehicle,
  required String pickup,
  required String dropoff,
}) {
  final seed = pickup.hashCode ^ dropoff.hashCode ^ vehicle.index * 17;
  final distance = 4.2 + (seed.abs() % 160) / 10;
  final duration = (distance * 2.2 + vehicle.index).round().clamp(12, 90);
  final raw = vehicle.baseFcfa + (vehicle.perKmFcfa * distance).round();
  return RideQuote(
    vehicle: vehicle,
    priceFcfa: roundFcfaTo50(raw),
    durationMin: duration,
    distanceKm: double.parse(distance.toStringAsFixed(1)),
  );
}

String ridePinFor(String id) {
  final value = id.hashCode.abs() % 1000000;
  return value.toString().padLeft(6, '0');
}

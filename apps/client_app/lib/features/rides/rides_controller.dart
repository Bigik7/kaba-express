import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kaba_core/kaba_core.dart';

import '../auth/session_controller.dart';

class RidesController extends Notifier<List<Ride>> {
  @override
  List<Ride> build() => const [];

  Future<void> refresh() async {
    state = await ref.read(kabaGatewayProvider).rides();
  }

  Future<Ride> create({
    required RideVehicle vehicle,
    required String pickup,
    required String dropoff,
  }) async {
    final ride = await ref.read(kabaGatewayProvider).createRide(
          vehicle: vehicle,
          pickup: pickup,
          dropoff: dropoff,
        );
    await refresh();
    return ride;
  }

  Future<void> cancel(String id) async {
    await ref.read(kabaGatewayProvider).cancelRide(id);
    await refresh();
  }

  Future<void> advance(String id) async {
    await ref.read(kabaGatewayProvider).advanceRide(id);
    await refresh();
  }
}

final ridesProvider = NotifierProvider<RidesController, List<Ride>>(RidesController.new);

Ride? activeRideOf(List<Ride> rides) {
  for (final ride in rides) {
    if (ride.isActive) return ride;
  }
  return null;
}

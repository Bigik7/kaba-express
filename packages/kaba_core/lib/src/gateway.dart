import 'api_client.dart';
import 'domain.dart';
import 'rides.dart';

const kabaDefaultApiUrl = 'http://127.0.0.1:3000/api';

/// Activé par `flutter build --dart-define=KABA_DEMO=true`.
const kabaDemoMode = bool.fromEnvironment('KABA_DEMO', defaultValue: false);

KabaGateway createDefaultKabaGateway() {
  if (kabaDemoMode) return MemoryKabaGateway();
  return ApiKabaGateway(
    baseUrl: const String.fromEnvironment('KABA_API_URL', defaultValue: kabaDefaultApiUrl),
  );
}

/// Point d'accès unique utilisé par les trois applications.
abstract class KabaGateway {
  Future<OtpChallenge> requestOtp({required String phone, String channel = 'sms'});
  Future<AuthSession> verifyOtp({required String phone, required String code});
  Future<ClientProfile> me();
  Future<ClientProfile> updateMe(Map<String, dynamic> patch);
  Future<CourierProfile> courierMe();
  Future<void> logout();
  Future<List<ZoneAdminAccount>> zoneAdmins();
  Future<List<CourierProfile>> couriers({String? zoneId});
  RideQuote quoteRide({
    required RideVehicle vehicle,
    required String pickup,
    required String dropoff,
  });
  Future<Ride> createRide({
    required RideVehicle vehicle,
    required String pickup,
    required String dropoff,
  });
  Future<List<Ride>> rides({String? zoneCode});
  Future<Ride> cancelRide(String id);
  Future<Ride> advanceRide(String id);
  Future<Ride> confirmPickup({required String rideId, required String pin});
}

class ApiKabaGateway implements KabaGateway {
  ApiKabaGateway({String baseUrl = kabaDefaultApiUrl, KabaApiClient? client})
      : client = client ?? KabaApiClient(baseUrl: baseUrl);

  final KabaApiClient client;

  /// Les courses restent en mémoire tant que l’API commande n’est pas branchée.
  final MemoryKabaGateway _rides = MemoryKabaGateway();

  @override
  Future<OtpChallenge> requestOtp({required String phone, String channel = 'sms'}) {
    return client.requestOtp(phone: phone, channel: channel);
  }

  @override
  Future<AuthSession> verifyOtp({required String phone, required String code}) {
    return client.verifyOtp(phone: phone, code: code);
  }

  @override
  Future<ClientProfile> me() => client.me();

  @override
  Future<ClientProfile> updateMe(Map<String, dynamic> patch) => client.updateMe(patch);

  @override
  Future<CourierProfile> courierMe() => client.courierMe();

  @override
  Future<void> logout() => client.logout();

  @override
  Future<List<ZoneAdminAccount>> zoneAdmins() => client.zoneAdmins();

  @override
  Future<List<CourierProfile>> couriers({String? zoneId}) => client.adminCouriers(zoneId: zoneId);

  @override
  RideQuote quoteRide({
    required RideVehicle vehicle,
    required String pickup,
    required String dropoff,
  }) {
    return _rides.quoteRide(vehicle: vehicle, pickup: pickup, dropoff: dropoff);
  }

  @override
  Future<Ride> createRide({
    required RideVehicle vehicle,
    required String pickup,
    required String dropoff,
  }) {
    return _rides.createRide(vehicle: vehicle, pickup: pickup, dropoff: dropoff);
  }

  @override
  Future<List<Ride>> rides({String? zoneCode}) => _rides.rides(zoneCode: zoneCode);

  @override
  Future<Ride> cancelRide(String id) => _rides.cancelRide(id);

  @override
  Future<Ride> advanceRide(String id) => _rides.advanceRide(id);

  @override
  Future<Ride> confirmPickup({required String rideId, required String pin}) {
    return _rides.confirmPickup(rideId: rideId, pin: pin);
  }
}

/// Double mémoire pour les tests widget, même contrat que l'API mock (code 123456).
class MemoryKabaGateway implements KabaGateway {
  AuthUser? _user;
  final Map<String, ClientProfile> _profiles = {};
  final List<Ride> _rides = [
    Ride(
      id: 'KB-16',
      pickup: 'Tokoin',
      dropoff: 'Adidogomé',
      vehicle: RideVehicle.moto,
      priceFcfa: 1750,
      durationMin: 28,
      distanceKm: 9.4,
      status: OrderStatus.created,
      pin: '482910',
      zoneCode: 'LOM-TOK',
      courierName: 'Kodjo Afanou',
      clientName: 'Mawuli Abalo',
    ),
    Ride(
      id: 'KB-12',
      pickup: 'Bè',
      dropoff: 'Agoè',
      vehicle: RideVehicle.tricycle,
      priceFcfa: 2900,
      durationMin: 36,
      distanceKm: 11.2,
      status: OrderStatus.delivered,
      pin: '190044',
      zoneCode: 'LOM-BEZ',
      courierName: 'Afi Dosseh',
      clientName: 'Mawuli Abalo',
    ),
  ];
  var _rideSeq = 17;

  @override
  Future<OtpChallenge> requestOtp({required String phone, String channel = 'sms'}) async {
    final normalized = normalizeTogoPhone(phone);
    if (normalized == null) {
      throw KabaApiException('Numéro togolais invalide. Attendu : 8 chiffres, indicatif +228.');
    }
    return OtpChallenge(phone: normalized, channel: channel, expiresInSeconds: 300, devCode: DevOtp.code);
  }

  @override
  Future<AuthSession> verifyOtp({required String phone, required String code}) async {
    if (code != DevOtp.code) {
      throw KabaApiException('Code incorrect. En développement, le code est ${DevOtp.code}.');
    }
    final normalized = normalizeTogoPhone(phone);
    if (normalized == null) {
      throw KabaApiException('Numéro togolais invalide. Attendu : 8 chiffres, indicatif +228.');
    }
    final known = devAccountByPhone(normalized);
    final user = AuthUser(
      id: known?.phone ?? normalized,
      phone: normalized,
      fullName: known?.fullName,
      role: known?.role ?? UserRole.client,
      zoneIds: [
        if (known?.zoneCode != null) zoneByCode(known!.zoneCode!)!.id,
      ],
    );
    _user = user;
    _profiles[user.id] = ClientProfile(
      id: user.id,
      phone: user.phone,
      role: user.role,
      fullName: user.fullName,
    );
    return AuthSession(accessToken: 'memory-access', refreshToken: 'memory-refresh', user: user);
  }

  @override
  Future<ClientProfile> me() async {
    final user = _require();
    return _profiles[user.id]!;
  }

  @override
  Future<ClientProfile> updateMe(Map<String, dynamic> patch) async {
    final current = await me();
    final next = ClientProfile(
      id: current.id,
      phone: current.phone,
      role: current.role,
      fullName: (patch['fullName'] as String?) ?? current.fullName,
      email: (patch['email'] as String?) ?? current.email,
      locale: (patch['locale'] as String?) ?? current.locale,
      accountKind: (patch['accountKind'] as String?) ?? current.accountKind,
      legalName: (patch['legalName'] as String?) ?? current.legalName,
      address: (patch['address'] as String?) ?? current.address,
      landmark: (patch['landmark'] as String?) ?? current.landmark,
      sms: patch['preferences'] is Map ? (patch['preferences']['sms'] as bool?) ?? current.sms : current.sms,
      whatsapp: patch['preferences'] is Map
          ? (patch['preferences']['whatsapp'] as bool?) ?? current.whatsapp
          : current.whatsapp,
      promos: patch['preferences'] is Map ? (patch['preferences']['promos'] as bool?) ?? current.promos : current.promos,
    );
    _profiles[current.id] = next;
    return next;
  }

  @override
  Future<CourierProfile> courierMe() async {
    final user = _require();
    final known = devAccountByPhone(user.phone);
    if (known == null || known.role != UserRole.courier) {
      throw KabaApiException('Réservé aux livreurs', statusCode: 403);
    }
    final zone = zoneByCode(known.zoneCode ?? '');
    return CourierProfile(
      id: user.id,
      phone: user.phone,
      fullName: known.fullName,
      employmentType: known.employmentType ?? EmploymentType.freelance,
      employeeNo: known.employeeNo,
      contractType: known.employmentType == EmploymentType.employee ? 'CDI' : null,
      availability: 'off_duty',
      homeZoneCode: zone?.code,
      homeZoneName: zone?.name,
      plate: known.plate,
      vehicleModel: known.vehicleModel,
      personalVehicle: known.employmentType == EmploymentType.freelance,
    );
  }

  @override
  Future<void> logout() async {
    _user = null;
  }

  @override
  Future<List<ZoneAdminAccount>> zoneAdmins() async {
    return [
      for (final account in devAccounts)
        if (account.role == UserRole.zoneAdmin)
          ZoneAdminAccount(
            id: account.phone,
            phone: account.phone,
            fullName: account.fullName,
            zoneCode: account.zoneCode ?? '',
            zoneName: zoneByCode(account.zoneCode ?? '')?.name ?? '',
          ),
    ];
  }

  @override
  Future<List<CourierProfile>> couriers({String? zoneId}) async {
    String? code;
    for (final item in lomeZones) {
      if (item.id == zoneId) code = item.code;
    }
    return [
      for (final account in devAccounts)
        if (account.role == UserRole.courier && (zoneId == null || account.zoneCode == code))
          CourierProfile(
            id: account.phone,
            phone: account.phone,
            fullName: account.fullName,
            employmentType: account.employmentType ?? EmploymentType.freelance,
            employeeNo: account.employeeNo,
            availability: 'off_duty',
            homeZoneCode: account.zoneCode,
            homeZoneName: zoneByCode(account.zoneCode ?? '')?.name,
            plate: account.plate,
            vehicleModel: account.vehicleModel,
            personalVehicle: account.employmentType == EmploymentType.freelance,
          ),
    ];
  }

  @override
  RideQuote quoteRide({
    required RideVehicle vehicle,
    required String pickup,
    required String dropoff,
  }) {
    return quoteRideEstimate(vehicle: vehicle, pickup: pickup, dropoff: dropoff);
  }

  @override
  Future<Ride> createRide({
    required RideVehicle vehicle,
    required String pickup,
    required String dropoff,
  }) async {
    final quote = quoteRide(vehicle: vehicle, pickup: pickup, dropoff: dropoff);
    final id = 'KB-${_rideSeq++}';
    final ride = Ride(
      id: id,
      pickup: pickup,
      dropoff: dropoff,
      vehicle: vehicle,
      priceFcfa: quote.priceFcfa,
      durationMin: quote.durationMin,
      distanceKm: quote.distanceKm,
      status: OrderStatus.created,
      pin: ridePinFor(id),
      zoneCode: 'LOM-TOK',
      clientName: _user?.fullName,
    );
    _rides.insert(0, ride);
    return ride;
  }

  @override
  Future<List<Ride>> rides({String? zoneCode}) async {
    return [
      for (final ride in _rides)
        if (zoneCode == null || ride.zoneCode == zoneCode) ride,
    ];
  }

  @override
  Future<Ride> cancelRide(String id) async {
    return _replace(id, (ride) => ride.copyWith(status: OrderStatus.cancelled));
  }

  @override
  Future<Ride> advanceRide(String id) async {
    return _replace(id, (ride) {
      final next = switch (ride.status) {
        OrderStatus.created => OrderStatus.assigned,
        OrderStatus.assigned => OrderStatus.pickingUp,
        OrderStatus.pickingUp => OrderStatus.delivering,
        OrderStatus.pickedUp => OrderStatus.delivering,
        OrderStatus.delivering => OrderStatus.delivered,
        _ => ride.status,
      };
      return ride.copyWith(
        status: next,
        courierName: ride.courierName ?? 'Kodjo Afanou',
      );
    });
  }

  @override
  Future<Ride> confirmPickup({required String rideId, required String pin}) async {
    final ride = _rides.firstWhere(
      (item) => item.id == rideId,
      orElse: () => throw KabaApiException('Course introuvable.'),
    );
    if (ride.pin != pin.trim()) {
      throw KabaApiException('PIN de pick-up incorrect.');
    }
    return _replace(rideId, (current) => current.copyWith(status: OrderStatus.delivering));
  }

  Ride _replace(String id, Ride Function(Ride ride) update) {
    final index = _rides.indexWhere((ride) => ride.id == id);
    if (index < 0) {
      throw KabaApiException('Course introuvable.');
    }
    final next = update(_rides[index]);
    _rides[index] = next;
    return next;
  }

  AuthUser _require() {
    final user = _user;
    if (user == null) {
      throw KabaApiException('Session expirée. Reconnectez-vous.', statusCode: 401);
    }
    return user;
  }
}

RideQuote quoteRideEstimate({
  required RideVehicle vehicle,
  required String pickup,
  required String dropoff,
}) {
  return quoteRide(vehicle: vehicle, pickup: pickup, dropoff: dropoff);
}

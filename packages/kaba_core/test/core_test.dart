import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:kaba_core/kaba_core.dart';
import 'package:test/test.dart';

void main() {
  test('format FCFA avec espace insécable', () {
    expect(formatFcfa(1750), '1\u00A0750\u00A0FCFA');
    expect(formatFcfa(500), '500\u00A0FCFA');
    expect(formatFcfa(10000), '10\u00A0000\u00A0FCFA');
  });

  test('numéro togolais', () {
    expect(normalizeTogoPhone('90 12 34 56'), '+22890123456');
    expect(normalizeTogoPhone('+22890123456'), '+22890123456');
    expect(normalizeTogoPhone('123'), isNull);
  });

  test('politique inter-zones RG-17', () {
    final employee = InterZonePolicy.defaultsFor(EmploymentType.employee);
    expect(
      employee.canTakeJob(employmentType: EmploymentType.employee, jobsAlreadyTaken: 0, minutesOutside: 0),
      isFalse,
    );
    final freelance = InterZonePolicy.defaultsFor(EmploymentType.freelance);
    expect(
      freelance.canTakeJob(employmentType: EmploymentType.freelance, jobsAlreadyTaken: 1, minutesOutside: 10),
      isTrue,
    );
    expect(
      freelance.canTakeJob(employmentType: EmploymentType.freelance, jobsAlreadyTaken: 2, minutesOutside: 10),
      isFalse,
    );
    expect(
      freelance.canTakeJob(employmentType: EmploymentType.employee, jobsAlreadyTaken: 0, minutesOutside: 0),
      isFalse,
    );
  });

  test('cinq zones du Grand Lomé', () {
    expect(lomeZones, hasLength(5));
    expect(zoneByCode('LOM-TOK')?.hubName, 'Hub Tokoin Casablanca');
    expect(devAccountByPhone('+22890000001')?.role, UserRole.superAdmin);
    expect(DevOtp.code, hasLength(6));
  });

  test('client HTTP : demande OTP', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:3000/api'));
    dio.httpClientAdapter = _FakeAdapter(
      body: jsonEncode({
        'phone': '+22890123456',
        'channel': 'sms',
        'expiresInSeconds': 300,
        'devCode': '123456',
      }),
    );
    final client = KabaApiClient(baseUrl: 'http://localhost:3000/api', dio: dio);
    final challenge = await client.requestOtp(phone: '90123456');
    expect(challenge.devCode, '123456');
    expect((_FakeAdapter.lastPath), '/auth/otp/request');
  });

  test('prix arrondis à 50 FCFA', () {
    expect(roundFcfaTo50(3013), 3000);
    expect(roundFcfaTo50(3025), 3050);
    for (final vehicle in RideVehicle.values) {
      final quote = quoteRide(vehicle: vehicle, pickup: 'Tokoin', dropoff: 'Adidogomé');
      expect(quote.priceFcfa % 50, 0);
      expect(quote.priceFcfa, isNot(3013));
    }
  });

  test('salles temps réel', () {
    expect(RealtimeRooms.zone('abc'), 'zone:abc');
    expect(RealtimeRooms.order('kb'), 'order:kb');
    expect(RealtimeRooms.global, 'zones:all');
    final socket = KabaSocketClient(url: 'http://localhost:3000');
    expect(socket.isConnected, isFalse);
  });
}

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter({required this.body});

  final String body;
  static String? lastPath;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastPath = options.path;
    return ResponseBody.fromString(
      body,
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

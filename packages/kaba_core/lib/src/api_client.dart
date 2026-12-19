import 'package:dio/dio.dart';

import 'domain.dart';

class KabaApiException implements Exception {
  KabaApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'KabaApiException($statusCode): $message';
}

class OtpChallenge {
  const OtpChallenge({
    required this.phone,
    required this.channel,
    required this.expiresInSeconds,
    this.devCode,
  });

  final String phone;
  final String channel;
  final int expiresInSeconds;
  final String? devCode;

  factory OtpChallenge.fromJson(Map<String, dynamic> json) {
    return OtpChallenge(
      phone: json['phone'] as String,
      channel: json['channel'] as String,
      expiresInSeconds: json['expiresInSeconds'] as int,
      devCode: json['devCode'] as String?,
    );
  }
}

class KabaApiClient {
  KabaApiClient({required String baseUrl, Dio? dio, this.accessToken})
      : dio = dio ?? Dio(BaseOptions(baseUrl: baseUrl, connectTimeout: const Duration(seconds: 8)));

  final Dio dio;
  String? accessToken;
  String? refreshToken;
  bool _refreshing = false;

  Future<Map<String, dynamic>> health() async {
    final response = await _get<Map<String, dynamic>>('/health');
    return response;
  }

  Future<OtpChallenge> requestOtp({required String phone, String channel = 'sms'}) async {
    final response = await _post<Map<String, dynamic>>(
      '/auth/otp/request',
      {'phone': phone, 'channel': channel},
    );
    return OtpChallenge.fromJson(response);
  }

  Future<AuthSession> verifyOtp({required String phone, required String code}) async {
    final response = await _post<Map<String, dynamic>>(
      '/auth/otp/verify',
      {'phone': phone, 'code': code},
    );
    final session = AuthSession.fromJson(response);
    accessToken = session.accessToken;
    refreshToken = session.refreshToken;
    return session;
  }

  Future<AuthSession> refresh() async {
    final response = await _post<Map<String, dynamic>>(
      '/auth/refresh',
      {'refreshToken': refreshToken},
      skipAuth: true,
    );
    final session = AuthSession.fromJson(response);
    accessToken = session.accessToken;
    refreshToken = session.refreshToken;
    return session;
  }

  Future<void> logout() async {
    final token = refreshToken;
    refreshToken = null;
    accessToken = null;
    if (token == null || token.isEmpty) return;
    await _post<Map<String, dynamic>>('/auth/logout', {'refreshToken': token}, skipAuth: true);
  }

  Future<ClientProfile> me() async {
    return ClientProfile.fromJson(await _get<Map<String, dynamic>>('/me'));
  }

  Future<ClientProfile> updateMe(Map<String, dynamic> patch) async {
    return ClientProfile.fromJson(await _patch<Map<String, dynamic>>('/me', patch));
  }

  Future<CourierProfile> courierMe() async {
    return CourierProfile.fromJson(await _get<Map<String, dynamic>>('/couriers/me'));
  }

  Future<CourierProfile> updateCourierAvailability(String availability) async {
    return CourierProfile.fromJson(
      await _patch<Map<String, dynamic>>('/couriers/me', {'availability': availability}),
    );
  }

  Future<List<ZoneAdminAccount>> zoneAdmins() async {
    final response = await _get<List<dynamic>>('/admin/zone-admins');
    return response.cast<Map<String, dynamic>>().map(ZoneAdminAccount.fromJson).toList();
  }

  Future<List<CourierProfile>> adminCouriers({String? zoneId}) async {
    final response = await _get<List<dynamic>>(
      '/admin/couriers',
      query: zoneId == null ? null : {'zoneId': zoneId},
    );
    return response.cast<Map<String, dynamic>>().map(CourierProfile.fromJson).toList();
  }

  Future<List<ZoneSummary>> listZones() async {
    final response = await _get<List<dynamic>>('/zones');
    return response.cast<Map<String, dynamic>>().map(ZoneSummary.fromJson).toList();
  }

  Future<ZoneSummary?> zoneContaining({required double lat, required double lng}) async {
    final response = await _get<Map<String, dynamic>>(
      '/zones/contains',
      query: {'lat': lat, 'lng': lng},
    );
    final zone = response['zone'];
    if (zone == null) return null;
    return ZoneSummary.fromJson(zone as Map<String, dynamic>);
  }

  Future<T> _get<T>(String path, {Map<String, dynamic>? query}) async {
    try {
      final response = await dio.get<T>(
        path,
        queryParameters: query,
        options: _options(),
      );
      return response.data as T;
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) {
        final retried = await _retryAfterRefresh<T>(
          () => dio.get<T>(path, queryParameters: query, options: _options()),
        );
        if (retried != null) return retried;
      }
      throw _wrap(error);
    }
  }

  Future<T> _post<T>(String path, Map<String, dynamic> body, {bool skipAuth = false}) async {
    try {
      final response = await dio.post<T>(path, data: body, options: _options(skipAuth: skipAuth));
      return response.data as T;
    } on DioException catch (error) {
      if (!skipAuth && error.response?.statusCode == 401) {
        final retried = await _retryAfterRefresh<T>(() => dio.post<T>(path, data: body, options: _options()));
        if (retried != null) return retried;
      }
      throw _wrap(error);
    }
  }

  Future<T> _patch<T>(String path, Map<String, dynamic> body) async {
    try {
      final response = await dio.patch<T>(path, data: body, options: _options());
      return response.data as T;
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) {
        final retried = await _retryAfterRefresh<T>(() => dio.patch<T>(path, data: body, options: _options()));
        if (retried != null) return retried;
      }
      throw _wrap(error);
    }
  }

  Future<T?> _retryAfterRefresh<T>(Future<Response<T>> Function() send) async {
    if (_refreshing || refreshToken == null || refreshToken!.isEmpty) return null;
    _refreshing = true;
    try {
      await refresh();
      final response = await send();
      return response.data;
    } catch (_) {
      return null;
    } finally {
      _refreshing = false;
    }
  }

  Options _options({bool skipAuth = false}) {
    final token = accessToken;
    return Options(
      headers: skipAuth || token == null ? null : {'Authorization': 'Bearer $token'},
      extra: {'skipAuth': skipAuth},
    );
  }

  KabaApiException _wrap(DioException error) {
    final data = error.response?.data;
    final raw = data is Map ? data['message'] : null;
    final message = raw is String
        ? raw
        : raw is List
            ? raw.join(' ')
            : 'Le service Kaba est indisponible.';
    return KabaApiException(message, statusCode: error.response?.statusCode);
  }
}

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'config.dart';

/// Thin wrapper around Dio that injects the JWT and transparently refreshes
/// it on 401 using the stored refresh token.
class ApiClient {
  ApiClient._(this._dio);

  final Dio _dio;
  static const _kAccess = 'access_token';
  static const _kRefresh = 'refresh_token';

  static Future<ApiClient> create() async {
    final dio = Dio(BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
    ));
    final client = ApiClient._(dio);
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await client.accessToken;
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (e, handler) async {
        if (e.response?.statusCode == 401 &&
            e.requestOptions.extra['retried'] != true) {
          final ok = await client._tryRefresh();
          if (ok) {
            final req = e.requestOptions;
            req.extra['retried'] = true;
            final token = await client.accessToken;
            req.headers['Authorization'] = 'Bearer $token';
            try {
              final clone = await dio.fetch(req);
              return handler.resolve(clone);
            } catch (_) {}
          }
        }
        handler.next(e);
      },
    ));
    return client;
  }

  Dio get dio => _dio;

  Future<String?> get accessToken async =>
      (await SharedPreferences.getInstance()).getString(_kAccess);

  Future<void> saveTokens(String access, String refresh) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kAccess, access);
    await p.setString(_kRefresh, refresh);
  }

  Future<void> clear() async {
    final p = await SharedPreferences.getInstance();
    await p.remove(_kAccess);
    await p.remove(_kRefresh);
  }

  Future<bool> get isLoggedIn async => (await accessToken) != null;

  Future<bool> _tryRefresh() async {
    final p = await SharedPreferences.getInstance();
    final refresh = p.getString(_kRefresh);
    if (refresh == null) return false;
    try {
      final resp = await Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl))
          .post('/auth/refresh', data: {'refresh_token': refresh});
      await saveTokens(resp.data['access_token'], resp.data['refresh_token']);
      return true;
    } catch (_) {
      await clear();
      return false;
    }
  }
}

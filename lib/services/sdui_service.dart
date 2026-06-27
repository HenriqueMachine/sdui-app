import 'package:dio/dio.dart';
import '../models/screen_model.dart';

class SDUIService {
  static const _baseUrl =
      String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:8080');
  static const _appVersion = '1.0.0';

  late final Dio _dio;

  SDUIService() {
    _dio = Dio(BaseOptions(baseUrl: _baseUrl));
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        options.headers['X-App-Version'] = _appVersion;
        options.headers['X-User-Id'] = 'user_1';
        handler.next(options);
      },
    ));
  }

  Future<ScreenModel> fetchScreen(String screenName,
      {Map<String, String>? queryParams}) async {
    final response = await _dio.get(
      '/screens/$screenName',
      queryParameters: queryParams,
    );
    return ScreenModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> submitTransfer({
    required String contactId,
    required String amount,
  }) async {
    final response = await _dio.post(
      '/transfers',
      data: {'contactId': contactId, 'amount': amount},
    );
    return response.data as Map<String, dynamic>;
  }
}

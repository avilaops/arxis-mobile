import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://api.arxisvrmobile.avilaops.com/api/v1',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  final _storage = const FlutterSecureStorage();

  ApiService() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await _storage.read(key: 'access_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          // TODO: Implement refresh token logic
        }
        return handler.next(error);
      },
    ));
  }

  Future<Response> login(String email, String password) async {
    return await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
  }

  Future<Response> getMe() async {
    return await _dio.get('/auth/me');
  }

  Future<Response> getIfcModels() async {
    return await _dio.get('/ifc-models');
  }

  Future<Response> exportToGlb(String projectId, String modelId) async {
    return await _dio.post('/projects/$projectId/models/$modelId/export/glb', data: {
      'options': {
        'dracoCompression': true,
        'simplify': true,
        'binary': true
      }
    }, options: Options(responseType: ResponseType.bytes));
  }
}

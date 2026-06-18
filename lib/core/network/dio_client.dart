import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RateLimitInterceptor extends Interceptor {
  int _availableRequests = 10; // Safe default
  int _counterResetSeconds = 60;
  bool _isWaiting = false;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (_availableRequests <= 0 && !_isWaiting) {
      _isWaiting = true;
      debugPrint('Rate limit reached. Waiting for $_counterResetSeconds seconds...');
      await Future.delayed(Duration(seconds: _counterResetSeconds + 1));
      _isWaiting = false;
      _availableRequests = 10; // Reset after wait
    }
    
    // If another request comes in while we are waiting, it should also wait
    while (_isWaiting) {
      await Future.delayed(const Duration(seconds: 1));
    }

    return handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final availableHeaders = response.headers['x-requests-available-minute'];
    final resetHeaders = response.headers['x-requestcounter-reset'];

    if (availableHeaders != null && availableHeaders.isNotEmpty) {
      _availableRequests = int.tryParse(availableHeaders.first) ?? 10;
    }

    if (resetHeaders != null && resetHeaders.isNotEmpty) {
      _counterResetSeconds = int.tryParse(resetHeaders.first) ?? 60;
    }

    return handler.next(response);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 429) {
      debugPrint('429 Too Many Requests received. Throttling automatically.');
      final resetHeaders = err.response?.headers['x-requestcounter-reset'];
      final waitSeconds = (resetHeaders != null && resetHeaders.isNotEmpty)
          ? (int.tryParse(resetHeaders.first) ?? 60)
          : 60;

      await Future.delayed(Duration(seconds: waitSeconds + 1));
      
      // Retry the request after waiting
      try {
        final dio = Dio(BaseOptions(baseUrl: err.requestOptions.baseUrl, headers: err.requestOptions.headers));
        final response = await dio.fetch(err.requestOptions);
        return handler.resolve(response);
      } catch (e) {
        return handler.next(err);
      }
    }
    return handler.next(err);
  }
}

class DioClient {
  final Dio _dio;
  final SharedPreferences sharedPreferences;

  DioClient(this.sharedPreferences) : _dio = Dio() {
    _dio
      ..options.baseUrl = 'https://api.football-data.org/v4/'
      ..options.connectTimeout = const Duration(seconds: 15)
      ..options.receiveTimeout = const Duration(seconds: 15)
      ..options.headers = {
        'Content-Type': 'application/json',
      };

    // Interceptor to inject API token dynamically
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = sharedPreferences.getString('api_token');
        final actualToken = (token != null && token.isNotEmpty) 
            ? token 
            : '9e8825134a9d49d2ba4ab8e4adc09ee3';
        options.headers['X-Auth-Token'] = actualToken;
        return handler.next(options);
      },
    ));

    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
        error: true,
      ));
    }
    
    // Add rate limiter interceptor reading response headers
    _dio.interceptors.add(RateLimitInterceptor());
  }

  Dio get dio => _dio;
}

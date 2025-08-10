// Create this as lib/services/api_service.dart

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiService {
  static const String _baseUrl = kDebugMode 
      ? 'http://localhost:3000/api/v1'  // Development
      : 'https://your-production-api.com/api/v1'; // Production

  late final Dio _dio;

  ApiService({Dio? dio}) {
    _dio = dio ?? Dio();
    _setupInterceptors();
  }

  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Add any default headers or authentication here
          if (kDebugMode) {
            print('🌐 REQUEST: ${options.method} ${options.path}');
            print('📦 DATA: ${options.data}');
          }
          handler.next(options);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            print('✅ RESPONSE: ${response.statusCode} ${response.requestOptions.path}');
          }
          handler.next(response);
        },
        onError: (error, handler) {
          if (kDebugMode) {
            print('❌ ERROR: ${error.response?.statusCode} ${error.requestOptions.path}');
            print('📝 MESSAGE: ${error.message}');
          }
          handler.next(error);
        },
      ),
    );

    // Timeout configuration
    _dio.options.connectTimeout = const Duration(seconds: 10);
    _dio.options.receiveTimeout = const Duration(seconds: 10);
  }

  // Auth endpoints
  Future<Response> login(String email, String password) {
    return _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
  }

  Future<Response> getProfile() {
    return _dio.get('/auth/me');
  }

  // Delivery endpoints
  Future<Response> getDeliveryRequests() {
    return _dio.get('/delivery_requests');
  }

  Future<Response> createDeliveryRequest(Map<String, dynamic> data) {
    return _dio.post('/delivery_requests', data: {'delivery_request': data});
  }

  Future<Response> updateDeliveryStatus(String deliveryId, String status) {
    return _dio.put('/delivery_requests/$deliveryId', data: {
      'delivery_request': {'status': status}
    });
  }

  Future<Response> acceptDelivery(String deliveryId) {
    return _dio.post('/delivery_requests/$deliveryId/accept');
  }

  // Driver-specific endpoints
  Future<Response> getAvailableDeliveries() {
    return _dio.get('/delivery_requests?status=pending');
  }

  Future<Response> getDriverDeliveries() {
    return _dio.get('/driver/deliveries');
  }

  Future<Response> updateDriverLocation(double latitude, double longitude) {
    return _dio.put('/driver/location', data: {
      'latitude': latitude,
      'longitude': longitude,
    });
  }

  // Restaurant-specific endpoints
  Future<Response> getRestaurantDeliveries() {
    return _dio.get('/restaurant/delivery_requests');
  }

  Future<Response> getRestaurantStats() {
    return _dio.get('/restaurant/stats');
  }

  // Utility methods
  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void clearAuthToken() {
    _dio.options.headers.remove('Authorization');
  }

  String get baseUrl => _baseUrl;
  Dio get dio => _dio;
}
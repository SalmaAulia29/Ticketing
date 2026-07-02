import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' hide Category;
import '../models/event.dart';
import '../models/order.dart';
import '../models/ticket.dart';
import '../utils/constants.dart';

class ApiService {
  late Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        if (kDebugMode) {
          debugPrint('🚀 Request: ${options.method} ${options.path}');
          debugPrint('📤 Data: ${options.data}');
        }
        return handler.next(options);
      },
      onResponse: (response, handler) {
        if (kDebugMode) {
          debugPrint('✅ Response: ${response.statusCode} ${response.data}');
        }
        return handler.next(response);
      },
      onError: (error, handler) {
        if (kDebugMode) {
          debugPrint('❌ Error: ${error.message}');
          debugPrint('📋 Response: ${error.response?.data}');
        }
        return handler.next(error);
      },
    ));
  }

  void setToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void clearToken() {
    _dio.options.headers.remove('Authorization');
  }

  // ============ AUTH ============
  
  Future<Map<String, dynamic>> register(String name, String email, String password) async {
    try {
      final response = await _dio.post(
        '/api/v1/auth/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
        },
      );
      return response.data['data'];
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/api/v1/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );
      return response.data['data'];
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> logout(String token) async {
    try {
      setToken(token);
      await _dio.post('/api/v1/auth/logout');
    } catch (e) {
      // Ignore logout errors
    }
  }

  // ============ PROFILE ============
  
  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _dio.get('/api/v1/me');
      return response.data['data'];
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> updateProfile(String name) async {
    try {
      final response = await _dio.patch(
        '/api/v1/me',
        data: {'name': name},
      );
      return response.data['data'];
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ============ CATEGORIES ============
  
  Future<List<Category>> getCategories() async {
    try {
      final response = await _dio.get('/api/v1/categories');
      final data = response.data['data'] as List;
      return data.map((e) => Category.fromJson(e)).toList();
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ============ EVENTS ============
  
  Future<({List<Event> events, PaginationMeta meta})> getEvents({
    int page = 1,
    int perPage = 10,
    String? search,
    int? categoryId,
    String? city,
    String? sort,
  }) async {
    try {
      final queryParams = {
        'page': page,
        'per_page': perPage,
        if (search != null) 'search': search,
        if (categoryId != null) 'category_id': categoryId,
        if (city != null) 'city': city,
        if (sort != null) 'sort': sort,
      };

      final response = await _dio.get(
        '/api/v1/events',
        queryParameters: queryParams,
      );
      
      final data = response.data['data'] as List;
      final meta = PaginationMeta.fromJson(response.data['meta']);
      final events = data.map((e) => Event.fromJson(e)).toList();
      
      return (events: events, meta: meta);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Event> getEventDetail(int id) async {
    try {
      final response = await _dio.get('/api/v1/events/$id');
      final data = response.data['data'];
      return Event.fromJson(data, isDetail: true);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ============ ORDERS ============
  
  Future<Order> createOrder(int ticketTypeId, int quantity) async {
    try {
      final response = await _dio.post(
        '/api/v1/orders',
        data: {
          'ticket_type_id': ticketTypeId,
          'quantity': quantity,
        },
      );
      return Order.fromJson(response.data['data']);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<({List<Order> orders, PaginationMeta meta})> getOrders({
    int page = 1,
    int perPage = 10,
  }) async {
    try {
      final response = await _dio.get(
        '/api/v1/orders',
        queryParameters: {
          'page': page,
          'per_page': perPage,
        },
      );
      
      final data = response.data['data'] as List;
      final meta = PaginationMeta.fromJson(response.data['meta']);
      final orders = data.map((e) => Order.fromJson(e)).toList();
      
      return (orders: orders, meta: meta);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Order> getOrderDetail(int id) async {
    try {
      final response = await _dio.get('/api/v1/orders/$id');
      return Order.fromJson(response.data['data']);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Order> cancelOrder(int id) async {
    try {
      final response = await _dio.post('/api/v1/orders/$id/cancel');
      return Order.fromJson(response.data['data']);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> payOrder(int id, String paymentMethod) async {
    try {
      final response = await _dio.post(
        '/api/v1/orders/$id/pay',
        data: {'payment_method': paymentMethod},
      );
      return response.data['data'];
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ============ TICKETS ============
  
  Future<List<Ticket>> getTickets() async {
    try {
      final response = await _dio.get('/api/v1/tickets');
      final data = response.data['data'] as List;
      return data.map((e) => Ticket.fromJson(e)).toList();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Ticket> getTicketDetail(int id) async {
    try {
      final response = await _dio.get('/api/v1/tickets/$id');
      final data = response.data['data'];
      return Ticket.fromJson(data, isDetail: true);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ============ ERROR HANDLING ============
  
  Exception _handleError(dynamic error) {
    if (error is DioException) {
      final response = error.response;
      if (response != null) {
        final data = response.data;
        String message = 'Terjadi kesalahan';
        
        if (data != null) {
          if (data is Map) {
            if (data.containsKey('message')) {
              message = data['message'].toString();
            }
            if (data.containsKey('errors')) {
              final errors = data['errors'] as Map;
              final firstError = errors.values.first;
              if (firstError is List && firstError.isNotEmpty) {
                message = firstError.first.toString();
              }
            }
          }
        }
        
        return Exception(message);
      }
      return Exception('Koneksi gagal: ${error.message}');
    }
    return Exception('Terjadi kesalahan: $error');
  }
}
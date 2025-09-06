import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:project_web/main.dart' ;

class DioClient {
  late Dio _dio;

  DioClient() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('accessToken');

        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }

        print('REQUEST: ${options.method} $baseUrl${options.path} ${options.queryParameters.isNotEmpty ? 'Query: ${options.queryParameters}' : 'Data ${options.data}'} ');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        print('RESPONSE: ${response.statusCode} $baseUrl${response.requestOptions.path} ${response.requestOptions.queryParameters.isNotEmpty ? 'Query: ${response.requestOptions.queryParameters}' : 'Data ${response.requestOptions.data}'}');
        print('RESPONSE BODY: ${response.data}');
        return handler.next(response);
      },
      onError: (error, handler) async {
        print('ERROR: ${error.response?.statusCode} ${error.requestOptions.path}');
        print('ERROR RESPONSE: ${error.response?.statusMessage}');

        if (error.response?.statusCode == 401) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove('accessToken');
          await prefs.remove('user');
        }

        return handler.next(error);
      },
    ));
  }

  Dio get dio => _dio;

  // // Mock API methods for missing endpoints
  // Future<Response> mockRequest(String endpoint, {
  //   String method = 'GET',
  //   dynamic data,
  //   Map<String, dynamic>? queryParameters,
  // }) async {
  //   // Simulate network delay
  //   await Future.delayed(const Duration(milliseconds: 500));
  //
  //   return _getMockResponse(endpoint, method, data);
  // }
  //
  // Response _getMockResponse(String endpoint, String method, dynamic data) {
  //   switch (endpoint) {
  //     case '/cart/':
  //       return _getCartMockResponse(method, data);
  //     case '/cart/add/':
  //       return _getAddToCartMockResponse(data);
  //     case '/cart/update/':
  //       return _getUpdateCartMockResponse(data);
  //     case '/cart/remove/':
  //       return _getRemoveFromCartMockResponse(data);
  //     case '/payments/process/':
  //       return _getPaymentMockResponse(data);
  //     default:
  //       return Response(
  //         requestOptions: RequestOptions(path: endpoint),
  //         statusCode: 404,
  //         data: {'error': 'Mock endpoint not found'},
  //       );
  //   }
  // }
  //
  // Response _getCartMockResponse(String method, dynamic data) {
  //   if (method == 'GET') {
  //     return Response(
  //       requestOptions: RequestOptions(path: '/cart/'),
  //       statusCode: 200,
  //       data: {
  //         'items': [
  //           {
  //             'id': 1,
  //             'product': {
  //               'id': 1,
  //               'name': 'Wireless Headphones',
  //               'price': 99.99,
  //               'image': 'https://placehold.co/200x200?text=No+Image',
  //             },
  //             'quantity': 2,
  //             'total': 199.98,
  //           },
  //           {
  //             'id': 2,
  //             'product': {
  //               'id': 2,
  //               'name': 'Smart Watch',
  //               'price': 299.99,
  //               'image': 'https://placehold.co/200x200?text=No+Image',
  //             },
  //             'quantity': 1,
  //             'total': 299.99,
  //           },
  //         ],
  //         'total_amount': 499.97,
  //         'total_items': 3,
  //       },
  //     );
  //   }
  //   return Response(
  //     requestOptions: RequestOptions(path: '/cart/'),
  //     statusCode: 200,
  //     data: {'success': true},
  //   );
  // }
  //
  // Response _getAddToCartMockResponse(dynamic data) {
  //   return Response(
  //     requestOptions: RequestOptions(path: '/cart/add/'),
  //     statusCode: 201,
  //     data: {
  //       'success': true,
  //       'message': 'Product added to cart successfully',
  //       'cart_count': 4,
  //     },
  //   );
  // }
  //
  // Response _getUpdateCartMockResponse(dynamic data) {
  //   return Response(
  //     requestOptions: RequestOptions(path: '/cart/update/'),
  //     statusCode: 200,
  //     data: {
  //       'success': true,
  //       'message': 'Cart updated successfully',
  //     },
  //   );
  // }
  //
  // Response _getRemoveFromCartMockResponse(dynamic data) {
  //   return Response(
  //     requestOptions: RequestOptions(path: '/cart/remove/'),
  //     statusCode: 200,
  //     data: {
  //       'success': true,
  //       'message': 'Product removed from cart',
  //     },
  //   );
  // }
  //
  // Response _getPaymentMockResponse(dynamic data) {
  //   return Response(
  //     requestOptions: RequestOptions(path: '/payments/process/'),
  //     statusCode: 200,
  //     data: {
  //       'success': true,
  //       'transaction_id': 'TXN${DateTime.now().millisecondsSinceEpoch}',
  //       'payment_status': 'completed',
  //       'order_id': 'ORD${DateTime.now().millisecondsSinceEpoch}',
  //       'message': 'Payment processed successfully',
  //     },
  //   );
  // }
}
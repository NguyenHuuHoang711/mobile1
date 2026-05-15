import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:fellow4u/features/staticScreen/services/tour_service.dart';
import 'package:fellow4u/features/staticScreen/services/api_client.dart';

class FakeApiClient implements ApiClient {
  final Future<Response<dynamic>> Function(
    String path, {
    Map<String, dynamic>? queryParameters,
  })?
  onGet;
  final Future<Response<dynamic>> Function(
    String path, {
    required dynamic data,
  })?
  onPost;

  FakeApiClient({this.onGet, this.onPost});

  @override
  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    if (onGet != null) {
      debugPrint('========== TEST REQUEST ==========');
      debugPrint(path);
      final response = await onGet!(path, queryParameters: queryParameters);
      debugPrint('========== TEST RESPONSE ==========');
      debugPrint(response.data.toString());
      return response;
    }
    throw UnimplementedError('get not implemented');
  }

  @override
  Future<Response<dynamic>> post(String path, {required dynamic data}) async {
    if (onPost != null) {
      debugPrint('========== TEST REQUEST ==========');
      debugPrint(path);
      final response = await onPost!(path, data: data);
      debugPrint('========== TEST RESPONSE ==========');
      debugPrint(response.data.toString());
      return response;
    }
    throw UnimplementedError('post not implemented');
  }

  @override
  Future<Response<dynamic>> patch(String path, {required dynamic data}) async {
    throw UnimplementedError();
  }

  @override
  Future<Response<dynamic>> delete(String path) async {
    throw UnimplementedError();
  }

  @override
  Future<String?> refreshAccessToken(String refreshToken) async {
    throw UnimplementedError();
  }

  @override
  void setTokens(String accessToken, String refreshToken) {}

  @override
  void clearTokens() {}

  @override
  String? getAccessToken() => null;
}

void main() {
  group('TourService', () {
    test('getTourById success parses tour', () async {
      final api = FakeApiClient(
        onGet: (path, {queryParameters}) async {
          return Response(
            requestOptions: RequestOptions(path: path),
            statusCode: 200,
            data: {
              'data': {
                'id': '123',
                'title': 'Mock Tour',
                'provider_id': 'p1',
                'description': 'Desc',
                'price': '100.00',
                'duration': '1 day',
                'tags': [],
                'images': [],
                'featured': false,
                'created_at': DateTime.now().toIso8601String(),
                'updated_at': DateTime.now().toIso8601String(),
                'provider': {
                  'id': 'u1',
                  'first_name': 'John',
                  'last_name': 'Doe',
                  'avatar_url': null,
                },
              },
            },
          );
        },
      );

      final service = TourService(api);
      final tour = await service.getTourById('123');

      expect(tour.id, '123');
      expect(tour.title, 'Mock Tour');
      expect(tour.price, '100.00');
    });

    test('bookTour success returns ok', () async {
      final api = FakeApiClient(
        onPost: (path, {data}) async {
          return Response(
            requestOptions: RequestOptions(path: path),
            statusCode: 200,
            data: {'status': 'ok'},
          );
        },
      );

      final service = TourService(api);
      final res = await service.bookTour('123');

      expect(res['status'], 'ok');
    });

    test('getTourById unauthorized returns 401', () async {
      final api = FakeApiClient(
        onGet: (path, {queryParameters}) async {
          throw DioException(
            requestOptions: RequestOptions(path: path),
            response: Response(
              requestOptions: RequestOptions(path: path),
              statusCode: 401,
              data: {'error': 'Unauthorized'},
            ),
            type: DioExceptionType.badResponse,
          );
        },
      );

      final service = TourService(api);

      expect(() => service.getTourById('123'), throwsA(isA<DioException>()));
    });

    test('getTourById handles network error gracefully', () async {
      final api = FakeApiClient(
        onGet: (path, {queryParameters}) async {
          throw DioException(
            requestOptions: RequestOptions(path: path),
            message: 'Network error',
            type: DioExceptionType.connectionTimeout,
          );
        },
      );

      final service = TourService(api);

      expect(() => service.getTourById('123'), throwsA(isA<DioException>()));
    });
  });
}

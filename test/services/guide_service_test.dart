import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:mockito/mockito.dart';
import 'package:fellow4u/features/staticScreen/services/guide_service.dart';
import 'package:fellow4u/features/staticScreen/services/api_client.dart';

class MockApiClient extends Mock implements ApiClient {}

void main() {
  group('GuideService', () {
    test('getGuideById success parses guide', () async {
      final mockApi = MockApiClient();
      final guideData = {
        'user_id': 'u1',
        'languages': ['English'],
        'pricing_rules': {'base': 10},
        'rating_avg': 4.5,
        'review_count': 10,
        'video_url': null,
        'description': 'Bio',
        'price_per_hour': 20,
        'location': 'Danang',
        'User': {
          'id': 'u1',
          'first_name': 'Anna',
          'last_name': 'Lee',
          'avatar_url': null,
        },
      };

      when(mockApi.get('/guides/g1')).thenAnswer((_) async {
        debugPrint('========== TEST REQUEST ==========');
        debugPrint('/guides/g1');
        debugPrint('========== TEST RESPONSE ==========');
        debugPrint(guideData.toString());
        return Response(
          requestOptions: RequestOptions(path: '/guides/g1'),
          statusCode: 200,
          data: {'data': guideData},
        );
      });

      final service = GuideService(mockApi);
      final guide = await service.getGuideById('g1');

      expect(guide.userId, 'u1');
      expect(guide.languages, contains('English'));
      expect(guide.pricingRules['base'], 10);
    });

    test('getGuideById unauthorized returns 401', () async {
      final mockApi = MockApiClient();

      when(mockApi.get('/guides/g1')).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/guides/g1'),
          response: Response(
            requestOptions: RequestOptions(path: '/guides/g1'),
            statusCode: 401,
            data: {'error': 'Unauthorized'},
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      final service = GuideService(mockApi);

      debugPrint('========== TEST REQUEST ==========');
      debugPrint('/guides/g1');
      debugPrint('========== TEST ERROR ==========');
      debugPrint('DioException: 401 Unauthorized');

      expect(() => service.getGuideById('g1'), throwsA(isA<DioException>()));
    });

    test('getGuideById malformed pricing_rules handled safely', () async {
      final mockApi = MockApiClient();
      final guideData = {
        'user_id': 'u1',
        'languages': ['English'],
        'pricing_rules': 'not-an-object',
        'rating_avg': 4.5,
        'review_count': 10,
        'video_url': null,
        'description': 'Bio',
        'price_per_hour': 20,
        'location': 'Danang',
        'User': {
          'id': 'u1',
          'first_name': 'Anna',
          'last_name': 'Lee',
          'avatar_url': null,
        },
      };

      when(mockApi.get('/guides/g1')).thenAnswer((_) async {
        debugPrint('========== TEST REQUEST ==========');
        debugPrint('/guides/g1');
        debugPrint('========== TEST RESPONSE ==========');
        debugPrint(guideData.toString());
        return Response(
          requestOptions: RequestOptions(path: '/guides/g1'),
          statusCode: 200,
          data: {'data': guideData},
        );
      });

      final service = GuideService(mockApi);
      final guide = await service.getGuideById('g1');

      expect(guide.pricingRules, isA<Map<String, dynamic>>());
    });
  });
}

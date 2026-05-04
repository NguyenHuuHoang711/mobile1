import 'package:dio/dio.dart';
import '../models/index.dart';
import 'api_client.dart';

class TripService {
  final ApiClient _apiClient;

  TripService(this._apiClient);

  Future<Trip> createTrip({
    required String title,
    required String location,
    required String date,
    required String startTime,
    required String endTime,
    required int travelerCount,
    required double fee,
    required String language,
    required List<String> attractions,
  }) async {
    try {
      final response = await _apiClient.post(
        '/trips',
        data: {
          'title': title,
          'location': location,
          'date': date,
          'start_time': startTime,
          'end_time': endTime,
          'traveler_count': travelerCount,
          'fee': fee,
          'language': language,
          'attractions': attractions,
        },
      );

      final data = response.data['data'] as Map<String, dynamic>;
      return Trip.fromJson(data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Trip>> getTrips({
    String? ownerId,
    String? status,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final response = await _apiClient.get(
        '/trips',
        queryParameters: {
          'owner_id': ownerId,
          'status': status,
          'page': page,
          'limit': limit,
        },
      );

      final trips = (response.data['data'] as List)
          .map((t) => Trip.fromJson(t as Map<String, dynamic>))
          .toList();
      return trips;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Trip> getTripById(String tripId) async {
    try {
      final response = await _apiClient.get('/trips/$tripId');
      final data = response.data['data'] as Map<String, dynamic>;
      return Trip.fromJson(data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Trip> updateTrip({
    required String tripId,
    String? title,
    int? travelerCount,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (title != null) data['title'] = title;
      if (travelerCount != null) data['traveler_count'] = travelerCount;

      final response = await _apiClient.patch('/trips/$tripId', data: data);

      final responseData = response.data['data'] as Map<String, dynamic>;
      return Trip.fromJson(responseData);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Trip> markTripFinished(String tripId) async {
    try {
      final response = await _apiClient.post(
        '/trips/$tripId/mark_finished',
        data: {},
      );

      final responseData = response.data['data'] as Map<String, dynamic>;
      return Trip.fromJson(responseData);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  String _handleError(DioException e) {
    if (e.response != null) {
      final error = e.response?.data['error'] as String?;
      return error ?? 'An error occurred';
    }
    return e.message ?? 'Network error';
  }
}

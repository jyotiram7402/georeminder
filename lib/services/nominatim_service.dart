import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config/app_config.dart';
import '../core/errors/exceptions.dart';
import '../features/locations/data/models/nominatim_result.dart';

class NominatimService {
  final Dio _dio;

  NominatimService([Dio? dio])
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: AppConfig.nominatimBaseUrl,
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
                headers: {
                  'User-Agent': AppConfig.nominatimUserAgent,
                  'Accept': 'application/json',
                },
              ),
            );

  Future<List<NominatimResult>> search(
    String query, {
    int limit = 10,
    String? countryCode,
  }) async {
    if (query.trim().isEmpty) return [];
    try {
      final response = await _dio.get<List<dynamic>>(
        '/search',
        queryParameters: {
          'q': query.trim(),
          'format': 'json',
          'addressdetails': 1,
          'limit': limit,
          'countrycodes': countryCode ?? AppConfig.countryCode,
        },
      );
      final data = response.data ?? [];
      return data
          .whereType<Map<String, dynamic>>()
          .map(NominatimResult.fromJson)
          .toList();
    } on DioException catch (e) {
      throw NetworkException('Search failed', e);
    } catch (e) {
      throw NetworkException('Search failed', e);
    }
  }

  Future<NominatimResult?> reverse({
    required double lat,
    required double lon,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/reverse',
        queryParameters: {
          'lat': lat,
          'lon': lon,
          'format': 'json',
          'addressdetails': 1,
        },
      );
      final data = response.data;
      if (data == null || data.isEmpty) return null;
      return NominatimResult.fromJson(data);
    } on DioException catch (e) {
      throw NetworkException('Reverse geocode failed', e);
    }
  }
}

final nominatimServiceProvider =
    Provider<NominatimService>((ref) => NominatimService());

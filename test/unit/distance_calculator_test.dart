import 'package:flutter_test/flutter_test.dart';
import 'package:georeminder/core/utils/distance_calculator.dart';

void main() {
  group('DistanceCalculator.haversine', () {
    test('returns 0 for identical points', () {
      final d = DistanceCalculator.haversine(
        lat1: 19.0760,
        lon1: 72.8777,
        lat2: 19.0760,
        lon2: 72.8777,
      );
      expect(d, closeTo(0, 0.001));
    });

    test('matches known distance Mumbai to Pune (~120 km)', () {
      final d = DistanceCalculator.haversine(
        lat1: 19.0760,
        lon1: 72.8777,
        lat2: 18.5204,
        lon2: 73.8567,
      );
      expect(d, greaterThan(115000));
      expect(d, lessThan(130000));
    });

    test('symmetric in the two coordinate pairs', () {
      final a = DistanceCalculator.haversine(
        lat1: 28.6139,
        lon1: 77.2090,
        lat2: 13.0827,
        lon2: 80.2707,
      );
      final b = DistanceCalculator.haversine(
        lat1: 13.0827,
        lon1: 80.2707,
        lat2: 28.6139,
        lon2: 77.2090,
      );
      expect(a, closeTo(b, 0.01));
    });
  });
}

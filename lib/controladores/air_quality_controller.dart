import '../modelos/city.dart';
import '../servicio/air_quality_service.dart';

enum RiskLevel { low, moderate, high }

class ExposureResult {
  final double index;
  final double avgPM25;
  final RiskLevel riskLevel;

  const ExposureResult({
    required this.index,
    required this.avgPM25,
    required this.riskLevel,
  });

  String get riskLabel {
    switch (riskLevel) {
      case RiskLevel.low:
        return 'Bajo';
      case RiskLevel.moderate:
        return 'Moderado';
      case RiskLevel.high:
        return 'Alto';
    }
  }
}

class AirQualityController {
  final AirQualityService _service;

  AirQualityController({AirQualityService? service})
      : _service = service ?? AirQualityService();

  Future<ExposureResult> calculateExposureIndex({
    required City city,
    required String date,
    required double exposureHours,
  }) async {
    final double avgPM25 = await _service.getDailyAveragePM25(
      latitude: city.latitude,
      longitude: city.longitude,
      date: date,
    );

    final double index = avgPM25 * exposureHours;

    final RiskLevel riskLevel;
    if (index < 100) {
      riskLevel = RiskLevel.low;
    } else if (index <= 200) {
      riskLevel = RiskLevel.moderate;
    } else {
      riskLevel = RiskLevel.high;
    }

    return ExposureResult(
      index: index,
      avgPM25: avgPM25,
      riskLevel: riskLevel,
    );
  }
}

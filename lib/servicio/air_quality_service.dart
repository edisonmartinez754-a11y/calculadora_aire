import 'dart:convert';
import 'package:http/http.dart' as http;

class AirQualityService {
  Future<double> getDailyAveragePM25({
    required double latitude,
    required double longitude,
    required String date,
  }) async {
    final Uri url = Uri.https(
      'air-quality-api.open-meteo.com',
      '/v1/air-quality',
      {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'hourly': 'pm2_5',
        'start_date': date,
        'end_date': date,
        'timezone': 'auto',
      },
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> pm25List = data['hourly']?['pm2_5'] ?? [];

        if (pm25List.isEmpty) {
          throw Exception('No hay datos disponibles para esta fecha. La API solo tiene registros desde 2022.');
        }

        final List<double> validValues = pm25List
            .where((value) => value != null)
            .map((value) => (value as num).toDouble())
            .toList();

        if (validValues.isEmpty) {
          throw Exception('No hay datos válidos de PM2.5 para esta fecha. Por favor selecciona otra fecha.');
        }

        return validValues.reduce((a, b) => a + b) / validValues.length;
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error al consultar la API: $e');
    }
  }
}

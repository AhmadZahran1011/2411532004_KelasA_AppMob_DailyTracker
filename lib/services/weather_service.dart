import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather_model.dart';

abstract class WeatherRepository {
  Future<WeatherModel> getCurrentWeather();
}

class WeatherService implements WeatherRepository {
  const WeatherService();

  static const String _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  @override
  Future<WeatherModel> getCurrentWeather() async {
    final uri = Uri.parse(_baseUrl).replace(
      queryParameters: {
        'latitude': '-0.9471',
        'longitude': '100.4172',
        'current':
            'temperature_2m,relative_humidity_2m,apparent_temperature,weather_code',
        'timezone': 'Asia/Jakarta',
      },
    );

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;

        final current = data['current'];

        if (current == null || current is! Map<String, dynamic>) {
          throw Exception('Data cuaca tidak tersedia.');
        }

        if (current['temperature_2m'] == null ||
            current['weather_code'] == null) {
          throw Exception('Informasi cuaca tidak lengkap.');
        }

        return WeatherModel.fromJson(current);
      } else {
        throw Exception(
          'Gagal mengambil data cuaca. '
          'Kode: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Tidak dapat mengambil data cuaca: $e');
    }
  }
}

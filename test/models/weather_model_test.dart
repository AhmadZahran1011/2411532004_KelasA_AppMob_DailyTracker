import 'package:dailytracker_2004/models/weather_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WeatherModel', () {
    test('Mengubah JSON menjadi WeatherModel dengan kondisi Cerah', () {
      final json = {
        'temperature_2m': 28.5,
        'apparent_temperature': 31.0,
        'relative_humidity_2m': 75,
        'weather_code': 0,
        'time': '2026-12-15T10:00',
      };

      final weather = WeatherModel.fromJson(json);

      expect(weather.temperature, 28.5);
      expect(weather.apparentTemperature, 31.0);
      expect(weather.humidity, 75);
      expect(weather.weatherCode, 0);
      expect(weather.time, '2026-12-15T10:00');
      expect(weather.condition, 'Cerah');
    });

    test('Memetakan weatherCode ke deskripsi kondisi bahasa Indonesia', () {
      expect(
        WeatherModel(
          temperature: 25,
          apparentTemperature: 26,
          humidity: 80,
          weatherCode: 61,
          time: '2026-12-15T12:00',
        ).condition,
        'Hujan',
      );
      expect(
        WeatherModel(
          temperature: 24,
          apparentTemperature: 25,
          humidity: 85,
          weatherCode: 95,
          time: '2026-12-15T15:00',
        ).condition,
        'Badai petir',
      );
      expect(
        WeatherModel(
          temperature: 27,
          apparentTemperature: 28,
          humidity: 70,
          weatherCode: 999,
          time: '2026-12-15T18:00',
        ).condition,
        'Kondisi tidak diketahui',
      );
    });
  });
}

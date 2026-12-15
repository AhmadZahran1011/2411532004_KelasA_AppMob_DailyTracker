import 'package:dailytracker_2004/models/weather_model.dart';
import 'package:dailytracker_2004/services/weather_service.dart';
import 'package:dailytracker_2004/widgets/weather_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeWeatherRepository implements WeatherRepository {
  @override
  Future<WeatherModel> getCurrentWeather() async {
    return WeatherModel(
      temperature: 28.5,
      apparentTemperature: 31.0,
      humidity: 75,
      weatherCode: 0,
      time: '2026-12-15T10:00',
    );
  }
}

class FailingWeatherRepository implements WeatherRepository {
  @override
  Future<WeatherModel> getCurrentWeather() async {
    throw Exception('Koneksi gagal');
  }
}

void main() {
  testWidgets('WeatherCard menampilkan data cuaca dari fake repository',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WeatherCard(
            weatherService: FakeWeatherRepository(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('28.5°C'), findsOneWidget);
    expect(find.text('Cerah'), findsOneWidget);
    expect(find.text('31.0°C'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
  });

  testWidgets('WeatherCard menampilkan pesan error dan tombol Coba lagi',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WeatherCard(
            weatherService: FailingWeatherRepository(),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Tidak dapat memuat data cuaca.'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';

import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../utils/app_theme.dart';

class WeatherCard extends StatefulWidget {
  final WeatherRepository weatherService;

  const WeatherCard({
    super.key,
    this.weatherService = const WeatherService(),
  });

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  late Future<WeatherModel> _weatherFuture;

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  void _loadWeather() {
    _weatherFuture = widget.weatherService.getCurrentWeather();
  }

  IconData _weatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny_rounded;
    if (code <= 2) return Icons.wb_cloudy_rounded;
    if (code == 3) return Icons.cloud_rounded;
    if (code == 45 || code == 48) {
      return Icons.foggy;
    }
    if (code >= 51 && code <= 67) {
      return Icons.grain_rounded;
    }
    if (code >= 80 && code <= 82) {
      return Icons.water_drop_rounded;
    }
    if (code >= 95) return Icons.thunderstorm_rounded;

    return Icons.cloud_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<WeatherModel>(
      future: _weatherFuture,
      builder: (context, snapshot) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: _buildContent(snapshot),
        );
      },
    );
  }

  Widget _buildContent(AsyncSnapshot<WeatherModel> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const SizedBox(
        height: 130,
        child: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    if (snapshot.hasError) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weather Today',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Tidak dapat memuat data cuaca.',
            style: TextStyle(color: Colors.white),
          ),
          TextButton.icon(
            onPressed: () {
              setState(() {
                _loadWeather();
              });
            },
            icon: const Icon(Icons.refresh, color: Colors.white),
            label: const Text(
              'Coba lagi',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      );
    }

    if (!snapshot.hasData) {
      return const SizedBox(
        height: 120,
        child: Center(
          child: Text(
            'Data cuaca belum tersedia.',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    final weather = snapshot.data!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.location_on_rounded, color: Colors.white70, size: 18),
            SizedBox(width: 5),
            Text(
              'Padang, Sumatera Barat',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            Spacer(),
            Icon(Icons.cloud_rounded, color: Colors.white70),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              _weatherIcon(weather.weatherCode),
              color: AppColors.accent,
              size: 48,
            ),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${weather.temperature.toStringAsFixed(1)}°C',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  weather.condition,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Divider(color: Colors.white24),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _weatherInfo(
                Icons.thermostat_rounded,
                'Terasa seperti',
                '${weather.apparentTemperature.toStringAsFixed(1)}°C',
              ),
            ),
            Expanded(
              child: _weatherInfo(
                Icons.water_drop_rounded,
                'Kelembapan',
                '${weather.humidity}%',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Diperbarui: ${weather.time.replaceFirst('T', ' ')}',
          style: const TextStyle(color: Colors.white60, fontSize: 11),
        ),
      ],
    );
  }

  Widget _weatherInfo(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 21),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: Colors.white60, fontSize: 11),
            ),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

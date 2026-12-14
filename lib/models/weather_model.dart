
class WeatherModel {
  final double temperature;
  final double apparentTemperature;
  final int humidity;
  final int weatherCode;
  final String time;

  WeatherModel({
    required this.temperature,
    required this.apparentTemperature,
    required this.humidity,
    required this.weatherCode,
    required this.time,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      temperature: (json['temperature_2m'] as num).toDouble(),
      apparentTemperature:
          (json['apparent_temperature'] as num).toDouble(),
      humidity: (json['relative_humidity_2m'] as num).toInt(),
      weatherCode: (json['weather_code'] as num).toInt(),
      time: json['time'] as String,
    );
  }

  String get condition {
    switch (weatherCode) {
      case 0:
        return 'Cerah';
      case 1:
        return 'Cerah berawan';
      case 2:
        return 'Berawan sebagian';
      case 3:
        return 'Mendung';
      case 45:
      case 48:
        return 'Berkabut';
      case 51:
      case 53:
      case 55:
        return 'Gerimis';
      case 61:
      case 63:
      case 65:
        return 'Hujan';
      case 80:
      case 81:
      case 82:
        return 'Hujan deras';
      case 95:
      case 96:
      case 99:
        return 'Badai petir';
      default:
        return 'Kondisi tidak diketahui';
    }
  }
}

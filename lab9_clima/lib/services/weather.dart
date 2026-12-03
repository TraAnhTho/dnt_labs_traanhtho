import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import 'networking.dart';

enum WeatherCondition {
  clear('Trời quang'),
  partlyCloudy('Có mây'),
  cloudy('Nhiều mây'),
  fog('Sương mù'),
  rain('Có mưa'),
  snow('Có tuyết'),
  storm('Có dông'),
  unknown('Chưa rõ tình trạng');

  const WeatherCondition(this.label);

  final String label;

  static WeatherCondition fromCode(int code) => switch (code) {
    0 => clear,
    1 || 2 => partlyCloudy,
    3 => cloudy,
    45 || 48 => fog,
    51 ||
    53 ||
    55 ||
    56 ||
    57 ||
    61 ||
    63 ||
    65 ||
    66 ||
    67 ||
    80 ||
    81 ||
    82 => rain,
    71 || 73 || 75 || 77 || 85 || 86 => snow,
    95 || 96 || 99 => storm,
    _ => unknown,
  };
}

class WeatherReading {
  const WeatherReading({
    required this.place,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.condition,
    required this.isDay,
    required this.localTime,
  });

  final String place;
  final num temperature;
  final num feelsLike;
  final num humidity;
  final num windSpeed;
  final WeatherCondition condition;
  final bool isDay;
  final String? localTime;
}

class WeatherModel {
  WeatherModel({http.Client? client})
    : _network = NetworkHelper(client: client);

  final NetworkHelper _network;

  Future<WeatherReading> getDefaultWeather() =>
      _getWeather(place: 'Hà Nội', latitude: 21.03, longitude: 105.85);

  Future<WeatherReading> getCityWeather(String city) async {
    final query = city.trim();
    if (query.length < 2) {
      throw const WeatherFailure('Nhập tên thành phố để tìm thời tiết.');
    }

    final data = await _network.getJson(
      Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
        'name': query,
        'count': '1',
        'language': 'vi',
      }),
    );
    final results = data['results'];
    if (results == null || (results is List && results.isEmpty)) {
      throw const WeatherFailure('Không tìm thấy thành phố. Hãy thử tên khác.');
    }
    if (results case [
      {
        'name': String name,
        'latitude': num latitude,
        'longitude': num longitude,
      },
      ...,
    ]) {
      return _getWeather(place: name, latitude: latitude, longitude: longitude);
    }
    throw const WeatherFailure('Không đọc được thông tin thành phố.');
  }

  Future<WeatherReading> getLocationWeather() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const WeatherFailure(
        'Định vị đang tắt. Hãy bật định vị hoặc tìm theo tên thành phố.',
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      throw const WeatherFailure(
        'Chưa có quyền vị trí. Bạn có thể tìm theo tên thành phố.',
      );
    }

    const locationTimeout = Duration(seconds: 12);
    final locationSettings =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? AndroidSettings(
            forceLocationManager: true,
            accuracy: LocationAccuracy.low,
            timeLimit: locationTimeout,
          )
        : const LocationSettings(
            accuracy: LocationAccuracy.low,
            timeLimit: locationTimeout,
          );

    final Position position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: locationSettings,
      );
    } on TimeoutException {
      throw const WeatherFailure(
        'Chưa lấy được vị trí. Hãy thử lại hoặc tìm theo tên thành phố.',
      );
    }
    return _getWeather(
      place: 'Vị trí hiện tại',
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }

  Future<WeatherReading> _getWeather({
    required String place,
    required num latitude,
    required num longitude,
  }) async {
    final data = await _network.getJson(
      Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': latitude.toStringAsFixed(2),
        'longitude': longitude.toStringAsFixed(2),
        'current':
            'temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code,is_day',
        'timezone': 'auto',
      }),
    );
    if (data['current'] case {
      'temperature_2m': num temperature,
      'apparent_temperature': num feelsLike,
      'relative_humidity_2m': num humidity,
      'wind_speed_10m': num windSpeed,
      'weather_code': int code,
      'is_day': int day,
      'time': String time,
    }) {
      return WeatherReading(
        place: place,
        temperature: temperature,
        feelsLike: feelsLike,
        humidity: humidity,
        windSpeed: windSpeed,
        condition: WeatherCondition.fromCode(code),
        isDay: day == 1,
        localTime: RegExp(r'T(\d{2}:\d{2})').firstMatch(time)?.group(1),
      );
    }
    throw const WeatherFailure(
      'Chưa có đủ dữ liệu thời tiết cho địa điểm này.',
    );
  }

  void close() => _network.close();
}

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab9_clima/main.dart';
import 'package:lab9_clima/services/networking.dart';
import 'package:lab9_clima/services/weather.dart';

http.Response jsonResponse(Map<String, Object?> body) => http.Response(
  jsonEncode(body),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

http.Response weatherResponse(num temperature) => jsonResponse({
  'current': {
    'temperature_2m': temperature,
    'apparent_temperature': temperature,
    'relative_humidity_2m': 72,
    'wind_speed_10m': 10.4,
    'weather_code': 2,
    'is_day': 1,
    'time': '2026-01-23T12:00',
  },
});

void main() {
  test('A city without a geocoding result does not request weather', () async {
    final model = WeatherModel(
      client: MockClient((request) async {
        expect(request.url.host, 'geocoding-api.open-meteo.com');
        expect(request.url.queryParameters['name'], 'zzzqxy');
        return jsonResponse({});
      }),
    );
    addTearDown(model.close);

    await expectLater(
      model.getCityWeather('  zzzqxy  '),
      throwsA(
        isA<WeatherFailure>().having(
          (error) => error.message,
          'message',
          contains('Không tìm thấy'),
        ),
      ),
    );
  });

  testWidgets(
    'Clima shows loading, reports a connection error, and retries the city',
    (tester) async {
      final firstForecast = Completer<http.Response>();
      var offline = false;
      final model = WeatherModel(
        client: MockClient((request) async {
          if (offline) throw http.ClientException('Offline');
          if (request.url.host == 'geocoding-api.open-meteo.com') {
            expect(request.url.queryParameters['name'], 'Đà Nẵng');
            return jsonResponse({
              'results': [
                {'name': 'Đà Nẵng', 'latitude': 16.07, 'longitude': 108.22},
              ],
            });
          }
          expect(request.url.host, 'api.open-meteo.com');
          expect(request.url.queryParameters['timezone'], 'auto');
          return request.url.queryParameters['latitude'] == '21.03'
              ? firstForecast.future
              : weatherResponse(27.5);
        }),
      );
      addTearDown(model.close);

      await tester.pumpWidget(WeatherApp(model: model));
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      firstForecast.complete(weatherResponse(22));
      await tester.pumpAndSettle();
      expect(find.text('Hà Nội'), findsOneWidget);

      offline = true;
      await tester.enterText(find.byType(TextField), 'Đà Nẵng');
      await tester.tap(find.byTooltip('Tìm thời tiết'));
      await tester.pumpAndSettle();
      expect(
        find.text('Không kết nối được. Hãy kiểm tra Internet.'),
        findsOneWidget,
      );
      expect(find.text('Hà Nội'), findsOneWidget);

      offline = false;
      await tester.tap(find.text('Thử lại'));
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (widget) => widget is Text && widget.data == 'Đà Nẵng',
        ),
        findsOneWidget,
      );
      expect(find.text('27,5°C'), findsOneWidget);
      expect(find.text('Có mây'), findsOneWidget);
      expect(find.text('72%'), findsOneWidget);
      expect(find.text('Thử lại'), findsNothing);
    },
  );
}

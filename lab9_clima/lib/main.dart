import 'package:flutter/material.dart';

import 'services/networking.dart';
import 'services/weather.dart';

const _sky = Color(0xFFEAF3FA);
const _ink = Color(0xFF143451);
const _muted = Color(0xFF4E6B83);
const _blue = Color(0xFF205B87);

void main() => runApp(const WeatherApp());

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key, this.model});

  final WeatherModel? model;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clima',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _blue),
        scaffoldBackgroundColor: _sky,
      ),
      home: WeatherScreen(model: model),
    );
  }
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key, this.model});

  final WeatherModel? model;

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late final _weather = widget.model ?? WeatherModel();
  final _city = TextEditingController();
  WeatherReading? _reading;
  String? _error;
  bool _loading = false;
  int _requestNumber = 0;
  Future<WeatherReading> Function()? _retry;

  @override
  void initState() {
    super.initState();
    _loadWeather(_weather.getDefaultWeather);
  }

  @override
  void dispose() {
    _city.dispose();
    if (widget.model == null) _weather.close();
    super.dispose();
  }

  Future<void> _loadWeather(Future<WeatherReading> Function() request) async {
    final requestNumber = ++_requestNumber;
    setState(() {
      _loading = true;
      _error = null;
      _retry = request;
    });

    try {
      final reading = await request();
      if (!mounted || requestNumber != _requestNumber) return;
      setState(() {
        _reading = reading;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || requestNumber != _requestNumber) return;
      setState(() {
        _error = error is WeatherFailure
            ? error.message
            : 'Chưa lấy được thời tiết. Hãy thử lại.';
        _loading = false;
      });
    }
  }

  void _search() {
    FocusScope.of(context).unfocus();
    final query = _city.text;
    _loadWeather(() => _weather.getCityWeather(query));
  }

  @override
  Widget build(BuildContext context) {
    final reading = _reading;
    final error = _error;
    final retry = _retry;

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(24, 36, 24, 30),
              children: [
                const Text(
                  'Clima',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 50,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _city,
                  textInputAction: TextInputAction.search,
                  textCapitalization: TextCapitalization.words,
                  onSubmitted: (_) => _search(),
                  decoration: InputDecoration(
                    hintText: 'Tìm thành phố',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFB6CDDF)),
                    ),
                    suffixIcon: IconButton(
                      tooltip: 'Tìm thời tiết',
                      onPressed: _search,
                      icon: const Icon(Icons.search_rounded, color: _blue),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () {
                      FocusScope.of(context).unfocus();
                      _loadWeather(_weather.getLocationWeather);
                    },
                    icon: const Icon(Icons.my_location_rounded, size: 18),
                    label: const Text('Dùng vị trí hiện tại'),
                  ),
                ),
                const SizedBox(height: 12),
                if (_loading) ...[
                  const LinearProgressIndicator(
                    semanticsLabel: 'Đang tải thời tiết',
                  ),
                  const SizedBox(height: 14),
                  if (reading == null)
                    const Text(
                      'Đang tải thời tiết…',
                      style: TextStyle(color: _muted),
                    ),
                  const SizedBox(height: 8),
                ],
                if (error != null) ...[
                  _ErrorCard(
                    message: error,
                    onRetry: retry == null ? null : () => _loadWeather(retry),
                  ),
                  const SizedBox(height: 14),
                ],
                if (reading != null) _WeatherCard(reading: reading),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFFECE7),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                style: const TextStyle(color: Color(0xFF7D3427), fontSize: 16),
              ),
            ),
            TextButton(onPressed: onRetry, child: const Text('Thử lại')),
          ],
        ),
      ),
    );
  }
}

class _WeatherCard extends StatelessWidget {
  const _WeatherCard({required this.reading});

  final WeatherReading reading;

  @override
  Widget build(BuildContext context) {
    final time = reading.localTime;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF183C60), Color(0xFF236487)],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reading.place,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${reading.temperature.toStringAsFixed(1).replaceAll('.', ',')}°C',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 52,
                          fontWeight: FontWeight.w800,
                          height: 1.05,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Icon(
                      _weatherIcon,
                      color: const Color(0xFFD9F1FF),
                      size: 54,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  reading.condition.label,
                  style: const TextStyle(
                    color: Color(0xFFD9F1FF),
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _Metric(
                label: 'Cảm giác',
                value: '${reading.feelsLike.round()}°C',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Metric(
                label: 'Độ ẩm',
                value: '${reading.humidity.round()}%',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Metric(
                label: 'Gió',
                value: '${reading.windSpeed.round()} km/h',
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          time == null
              ? 'Dữ liệu Open-Meteo'
              : 'Open-Meteo · $time (giờ địa phương)',
          style: const TextStyle(color: _muted, fontSize: 13),
        ),
      ],
    );
  }

  IconData get _weatherIcon => switch (reading.condition) {
    WeatherCondition.clear =>
      reading.isDay ? Icons.wb_sunny_outlined : Icons.nights_stay_outlined,
    WeatherCondition.partlyCloudy ||
    WeatherCondition.cloudy => Icons.cloud_outlined,
    WeatherCondition.fog => Icons.blur_on_rounded,
    WeatherCondition.rain => Icons.umbrella_outlined,
    WeatherCondition.snow => Icons.ac_unit_rounded,
    WeatherCondition.storm => Icons.thunderstorm_outlined,
    WeatherCondition.unknown => Icons.help_outline_rounded,
  };
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: _muted, fontSize: 13)),
            const SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(
                color: _ink,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

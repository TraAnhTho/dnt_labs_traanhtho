import 'dart:math';

import 'package:flutter/material.dart';

const _background = Color(0xFFF6F0FC);
const _ink = Color(0xFF28183E);
const _accent = Color(0xFF5F3987);

void main() => runApp(const MagicBallApp());

class MagicBallApp extends StatelessWidget {
  const MagicBallApp({super.key, this.random});

  final Random? random;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Magic 8 Ball',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _accent),
        scaffoldBackgroundColor: _background,
      ),
      home: BallPage(random: random),
    );
  }
}

class BallPage extends StatefulWidget {
  const BallPage({super.key, this.random});

  final Random? random;

  @override
  State<BallPage> createState() => _BallPageState();
}

class _BallPageState extends State<BallPage> {
  static const _answers = [
    'Có.',
    'Không.',
    'Hãy hỏi lại sau.',
    'Chắc chắn là có.',
    'Mình không biết.',
  ];

  late final Random _random = widget.random ?? Random();
  int? _answerIndex;

  void _askBall() {
    final previous = _answerIndex;
    var next = _random.nextInt(
      previous == null ? _answers.length : _answers.length - 1,
    );
    if (previous != null && next >= previous) {
      next++;
    }
    setState(() => _answerIndex = next);
  }

  @override
  Widget build(BuildContext context) {
    final answerIndex = _answerIndex;
    final answer = answerIndex == null
        ? 'Chưa có câu trả lời'
        : _answers[answerIndex];

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 380),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Magic 8 Ball',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _ink,
                            fontSize: 44,
                            fontWeight: FontWeight.w800,
                            height: 1.05,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Nghĩ một câu hỏi có hoặc không, rồi chạm vào quả cầu.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF57476C),
                            fontSize: 16,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 30),
                        Center(child: _FortuneBall(onPressed: _askBall)),
                        const SizedBox(height: 30),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: const Color(0xFFD9C8ED)),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                const Text(
                                  'Câu trả lời',
                                  style: TextStyle(
                                    color: _accent,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Semantics(
                                  liveRegion: true,
                                  child: Text(
                                    answer,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: answerIndex == null
                                          ? const Color(0xFF645475)
                                          : _ink,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FortuneBall extends StatelessWidget {
  const _FortuneBall({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    const orbDesign = BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        center: Alignment(-0.52, -0.62),
        radius: 1.05,
        colors: [Color(0xFF8A65B6), Color(0xFF422C68), Color(0xFF1D142E)],
        stops: [0, 0.48, 1],
      ),
      boxShadow: [
        BoxShadow(
          color: Color(0x42654A90),
          blurRadius: 28,
          offset: Offset(0, 15),
        ),
      ],
    );

    return Semantics(
      label: 'Hỏi quả cầu',
      button: true,
      onTap: onPressed,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 228),
        child: AspectRatio(
          aspectRatio: 1,
          child: DecoratedBox(
            decoration: orbDesign,
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed,
                customBorder: const CircleBorder(),
                splashColor: const Color(0x55FFFFFF),
                child: const Center(
                  child: FractionallySizedBox(
                    widthFactor: 0.38,
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFFFFF8FD),
                        ),
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(8),
                            child: FittedBox(
                              child: Text(
                                '8',
                                style: TextStyle(
                                  color: _ink,
                                  fontSize: 48,
                                  fontWeight: FontWeight.w800,
                                  height: 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

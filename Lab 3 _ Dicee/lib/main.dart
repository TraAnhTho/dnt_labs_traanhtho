import 'dart:math';

import 'package:flutter/material.dart';

const _background = Color(0xFF151729);
const _table = Color(0xFF22263F);
const _cream = Color(0xFFFFF1DB);
const _amber = Color(0xFFFFBF70);
const _muted = Color(0xFFB8BBD2);

void main() => runApp(const DiceApp());

class DiceApp extends StatelessWidget {
  const DiceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dicee',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _background,
      ),
      home: const DicePage(),
    );
  }
}

class DicePage extends StatefulWidget {
  const DicePage({super.key, this.random});

  final Random? random;

  @override
  State<DicePage> createState() => _DicePageState();
}

class _DicePageState extends State<DicePage> {
  late final Random _random = widget.random ?? Random();
  int _leftDice = 1;
  int _rightDice = 1;

  void _rollDice() {
    setState(() {
      _leftDice = _random.nextInt(6) + 1;
      _rightDice = _random.nextInt(6) + 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Dicee',
                          style: TextStyle(
                            color: _cream,
                            fontSize: 56,
                            fontWeight: FontWeight.w800,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 24),
                        _DiceTable(
                          left: _leftDice,
                          right: _rightDice,
                          onRoll: _rollDice,
                        ),
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: _rollDice,
                          style: FilledButton.styleFrom(
                            backgroundColor: _amber,
                            foregroundColor: _background,
                            minimumSize: const Size.fromHeight(56),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          child: const Text('Gieo xúc xắc'),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Bạn cũng có thể chạm vào một viên xúc xắc.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: _muted, fontSize: 14),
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

class _DiceTable extends StatelessWidget {
  const _DiceTable(
      {required this.left, required this.right, required this.onRoll});

  final int left;
  final int right;
  final VoidCallback onRoll;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _table,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF3F4563)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                    child: _Die(position: 1, value: left, onPressed: onRoll)),
                const SizedBox(width: 16),
                Expanded(
                    child: _Die(position: 2, value: right, onPressed: onRoll)),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(color: Color(0xFF3F4563), height: 1),
            const SizedBox(height: 16),
            const Text('Tổng điểm',
                style: TextStyle(color: _muted, fontSize: 15)),
            const SizedBox(height: 4),
            Semantics(
              liveRegion: true,
              child: Text(
                '${left + right}',
                style: const TextStyle(
                  color: _amber,
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Die extends StatelessWidget {
  const _Die(
      {required this.position, required this.value, required this.onPressed});

  final int position;
  final int value;
  final VoidCallback onPressed;

  static const _pipPositions = [
    [Alignment.center],
    [Alignment.topLeft, Alignment.bottomRight],
    [Alignment.topLeft, Alignment.center, Alignment.bottomRight],
    [
      Alignment.topLeft,
      Alignment.topRight,
      Alignment.bottomLeft,
      Alignment.bottomRight
    ],
    [
      Alignment.topLeft,
      Alignment.topRight,
      Alignment.center,
      Alignment.bottomLeft,
      Alignment.bottomRight
    ],
    [
      Alignment.topLeft,
      Alignment.topRight,
      Alignment.centerLeft,
      Alignment.centerRight,
      Alignment.bottomLeft,
      Alignment.bottomRight
    ],
  ];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Viên $position có $value chấm',
      button: true,
      onTap: onPressed,
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: 1,
        child: Material(
          color: _cream,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final side = constraints.maxWidth;
                return Padding(
                  padding: EdgeInsets.all(side * 0.19),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      for (final alignment in _pipPositions[value - 1])
                        Align(
                          alignment: alignment,
                          child: SizedBox.square(
                            dimension: side * 0.14,
                            child: const DecoratedBox(
                              decoration: BoxDecoration(
                                color: _table,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'story_brain.dart';

const _paper = Color(0xFFF7F3EA);
const _ink = Color(0xFF20352F);
const _pine = Color(0xFF285347);
const _muted = Color(0xFF59655C);

void main() => runApp(const Destini());

class Destini extends StatelessWidget {
  const Destini({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Destini',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: _paper,
        colorScheme: ColorScheme.fromSeed(seedColor: _pine),
      ),
      home: const StoryPage(),
    );
  }
}

class StoryPage extends StatefulWidget {
  const StoryPage({super.key});

  @override
  State<StoryPage> createState() => _StoryPageState();
}

class _StoryPageState extends State<StoryPage> {
  final _story = StoryBrain();

  @override
  Widget build(BuildContext context) {
    final scene = _story.current;

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: ListView(
              key: ValueKey(scene.title),
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              children: [
                const Text(
                  'Destini',
                  style: TextStyle(
                    color: _pine,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Chuyến tàu cuối',
                  style: TextStyle(
                    color: _ink,
                    fontFamily: 'serif',
                    fontSize: 40,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 18),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: AspectRatio(
                    aspectRatio: 1.8,
                    child: Image.asset(
                      'img/station-at-dusk.png',
                      fit: BoxFit.cover,
                      semanticLabel:
                          'Sân ga lúc chạng vạng với chiếc hộp gỗ trên ghế',
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (scene.isEnding) ...[
                  const Text(
                    'Kết thúc',
                    style: TextStyle(
                      color: _pine,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
                Semantics(
                  header: true,
                  child: Text(
                    scene.title,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      height: 1.12,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  scene.text,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 17,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 24),
                if (scene.isEnding)
                  _StoryButton(
                    label: 'Chơi lại',
                    icon: Icons.replay_rounded,
                    onPressed: () => setState(_story.restart),
                  )
                else
                  for (final choice in scene.choices) ...[
                    _StoryButton(
                      label: choice.label,
                      icon: Icons.arrow_forward_rounded,
                      onPressed: () => setState(() => _story.choose(choice)),
                    ),
                    const SizedBox(height: 8),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StoryButton extends StatelessWidget {
  const _StoryButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: _pine,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(54),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 12),
          Icon(icon, size: 20),
        ],
      ),
    );
  }
}

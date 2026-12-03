import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

const _paper = Color(0xFFFFF5E6);
const _ink = Color(0xFF253A31);

void main() => runApp(const XylophoneApp());

class XylophoneApp extends StatelessWidget {
  const XylophoneApp({super.key, this.onPlayNote});

  final Future<void> Function(String asset)? onPlayNote;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Xylophone',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _ink),
        scaffoldBackgroundColor: _paper,
      ),
      home: _XylophonePage(onPlayNote: onPlayNote),
    );
  }
}

class _XylophonePage extends StatefulWidget {
  const _XylophonePage({required this.onPlayNote});

  final Future<void> Function(String asset)? onPlayNote;

  @override
  State<_XylophonePage> createState() => _XylophonePageState();
}

class _XylophonePageState extends State<_XylophonePage> {
  static const _keys = [
    (label: 'Đô', color: Color(0xFFF3AD91)),
    (label: 'Rê', color: Color(0xFFF6C17D)),
    (label: 'Mi', color: Color(0xFFF4D775)),
    (label: 'Fa', color: Color(0xFFCCD989)),
    (label: 'Sol', color: Color(0xFFA6D9BD)),
    (label: 'La', color: Color(0xFFA9CEE0)),
    (label: 'Si', color: Color(0xFFC6B8E3)),
  ];

  final _players = <String, _NotePlayer>{};
  int? _selectedKey;

  Future<void> _playKey(int index) async {
    setState(() => _selectedKey = index);
    final asset = 'sounds/note${index + 1}.wav';

    try {
      final playNote = widget.onPlayNote;
      if (playNote != null) {
        await playNote(asset);
      } else {
        await _players.putIfAbsent(asset, () => _NotePlayer(asset)).play();
      }
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Không phát được nốt nhạc.')),
        );
    }
  }

  @override
  void dispose() {
    for (final player in _players.values) {
      unawaited(player.dispose());
    }
    super.dispose();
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
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'Xylophone',
                          style: TextStyle(
                            color: _ink,
                            fontSize: 48,
                            fontWeight: FontWeight.w800,
                            height: 1.05,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Chạm vào phím để phát nốt nhạc.',
                          style: TextStyle(
                            color: Color(0xFF52645A),
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 24),
                        for (var index = 0; index < _keys.length; index++)
                          Padding(
                            padding: EdgeInsets.only(top: index == 0 ? 0 : 8),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: 1 - index * 0.045,
                              child: _XylophoneKey(
                                label: _keys[index].label,
                                color: _keys[index].color,
                                selected: _selectedKey == index,
                                onPressed: () => _playKey(index),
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

class _XylophoneKey extends StatelessWidget {
  const _XylophoneKey({
    required this.label,
    required this.color,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: _ink,
          minimumSize: const Size.fromHeight(54),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          side: BorderSide(
            color: selected ? _ink : Colors.transparent,
            width: 2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
        ),
        child: Row(
          children: [
            Expanded(child: Text(label)),
            ExcludeSemantics(
              child: Icon(
                selected ? Icons.graphic_eq_rounded : Icons.circle,
                size: selected ? 22 : 9,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotePlayer {
  _NotePlayer(this.asset);

  final String asset;
  final _player = AudioPlayer();
  Future<void> _pending = Future<void>.value();
  bool _prepared = false;

  Future<void> play() {
    final next = _pending.then((_) async {
      if (_prepared) {
        await _player.stop();
      } else {
        await _player.setAudioContext(
          AudioContextConfig(
            focus: AudioContextConfigFocus.mixWithOthers,
          ).build(),
        );
        await _player.setReleaseMode(ReleaseMode.stop);
        await _player.setSource(AssetSource(asset));
        _prepared = true;
      }
      await _player.resume();
    });
    // A failed tap is reported to the caller and does not block the next tap.
    _pending = next.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return next;
  }

  Future<void> dispose() async {
    await _pending;
    await _player.dispose();
  }
}

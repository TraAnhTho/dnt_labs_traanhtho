import 'package:flutter_test/flutter_test.dart';
import 'package:lab5_xylophone/main.dart';

void main() {
  testWidgets('Each key plays its own audio asset', (tester) async {
    final played = <String>[];
    await tester.pumpWidget(
      XylophoneApp(onPlayNote: (asset) async => played.add(asset)),
    );

    const labels = ['Đô', 'Rê', 'Mi', 'Fa', 'Sol', 'La', 'Si'];
    for (final label in labels) {
      final key = find.text(label);
      await tester.ensureVisible(key);
      await tester.tap(key);
      await tester.pumpAndSettle();
    }

    expect(played, [
      for (var index = 1; index <= labels.length; index++)
        'sounds/note$index.wav',
    ]);

    await tester.tap(find.text('Si'));
    await tester.pumpAndSettle();
    expect(played.last, 'sounds/note7.wav');
    expect(played, hasLength(8));
  });
}

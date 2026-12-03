import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lab4_magic_8_ball/main.dart';

void main() {
  testWidgets('The ball reveals a different answer after each tap', (
    tester,
  ) async {
    await tester.pumpWidget(MagicBallApp(random: Random(8)));

    const answers = [
      'Có.',
      'Không.',
      'Hãy hỏi lại sau.',
      'Chắc chắn là có.',
      'Mình không biết.',
    ];
    final ball = find.bySemanticsLabel('Hỏi quả cầu');

    expect(find.text('Chưa có câu trả lời'), findsOneWidget);
    expect(ball, findsOneWidget);

    String? previous;
    for (var tap = 0; tap < 5; tap++) {
      await tester.tap(ball);
      await tester.pumpAndSettle();
      final visible = answers.where(
        (answer) => find.text(answer).evaluate().isNotEmpty,
      );
      expect(visible, hasLength(1));
      expect(visible.single, isNot(previous));
      previous = visible.single;
    }
  });
}

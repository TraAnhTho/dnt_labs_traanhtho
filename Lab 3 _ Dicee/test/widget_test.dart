import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab3_dicee/main.dart';

void main() {
  testWidgets('The roll button and both dice update the results',
      (tester) async {
    final expected = Random(42);
    await tester.pumpWidget(MaterialApp(home: DicePage(random: Random(42))));

    Finder die(int position, int value) =>
        find.bySemanticsLabel('Viên $position có $value chấm');

    expect(die(1, 1), findsOneWidget);
    expect(die(2, 1), findsOneWidget);
    expect(find.text('2'), findsOneWidget);

    var first = 1;
    var second = 1;

    Future<void> rollAndCheck(Finder trigger) async {
      await tester.tap(trigger);
      await tester.pumpAndSettle();
      first = expected.nextInt(6) + 1;
      second = expected.nextInt(6) + 1;
      expect(die(1, first), findsOneWidget);
      expect(die(2, second), findsOneWidget);
      expect(find.text('${first + second}'), findsOneWidget);
    }

    await rollAndCheck(find.widgetWithText(FilledButton, 'Gieo xúc xắc'));
    await rollAndCheck(die(1, first));
    await rollAndCheck(die(2, second));
  });
}

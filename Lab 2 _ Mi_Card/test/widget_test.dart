import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab2/main.dart';

void main() {
  testWidgets('MiCard displays the student profile', (tester) async {
    await tester.pumpWidget(const MiCardApp());

    expect(find.text('MiCard'), findsOneWidget);
    expect(find.text('Trà Anh Thơ'), findsOneWidget);
    expect(find.text('Sinh viên'), findsOneWidget);
    expect(find.text('github.com/TraAnhTho'), findsOneWidget);
    expect(find.byType(CircleAvatar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:lab6_quizzler/main.dart';

void main() {
  testWidgets('Quizzler gives feedback, keeps the final score, and resets', (
    tester,
  ) async {
    await tester.pumpWidget(const Quizzler());

    Future<void> tap(String label) async {
      final button = find.text(label);
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
    }

    expect(find.text('Câu 1 / 5'), findsOneWidget);
    await tap('Đúng');
    expect(find.text('Câu 2 / 5'), findsOneWidget);
    expect(find.text('Câu trước trả lời đúng.'), findsOneWidget);

    await tap('Đúng');
    expect(find.text('Câu 3 / 5'), findsOneWidget);
    expect(find.text('Câu trước trả lời sai.'), findsOneWidget);

    await tap('Đúng');
    await tap('Sai');
    await tap('Đúng');
    expect(find.text('Hoàn thành'), findsOneWidget);
    expect(find.text('4 / 5'), findsOneWidget);

    await tap('Chơi lại');
    expect(find.text('Câu 1 / 5'), findsOneWidget);
    expect(find.text('Đúng 0'), findsOneWidget);
    expect(find.text('Chơi lại'), findsNothing);
  });
}

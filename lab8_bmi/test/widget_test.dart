import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab8_bmi/bmi_result.dart';
import 'package:lab8_bmi/main.dart';

void main() {
  test('BMI categories use the unrounded value at each boundary', () {
    BmiResult at(double weightKg) =>
        BmiResult.calculate(heightCm: 100, weightKg: weightKg)!;

    expect(at(18.49).category, BmiCategory.underweight);
    expect(at(18.5).category, BmiCategory.healthyWeight);
    expect(at(24.99).category, BmiCategory.healthyWeight);
    expect(at(24.99).displayValue, '< 25,0');
    expect(at(25).category, BmiCategory.overweight);
    expect(at(29.99).category, BmiCategory.overweight);
    expect(at(30).category, BmiCategory.obesity);
    expect(BmiResult.calculate(heightCm: 0, weightKg: 60), isNull);
  });

  testWidgets(
    'BMI form validates input and lets the user edit the measurements',
    (tester) async {
      await tester.pumpWidget(const BMICalculator());
      final height = find.byType(TextFormField).first;
      final weight = find.byType(TextFormField).last;

      await tester.enterText(height, '0');
      await tester.tap(find.text('Tính BMI'));
      await tester.pumpAndSettle();
      expect(find.text('Nhập số lớn hơn 0.'), findsOneWidget);

      await tester.enterText(height, '170');
      await tester.enterText(weight, '70,0');
      await tester.tap(find.text('Tính BMI'));
      await tester.pumpAndSettle();
      expect(find.text('24,2'), findsOneWidget);
      expect(find.text('Trong khoảng khỏe mạnh'), findsOneWidget);

      await tester.tap(find.text('Chỉnh số đo'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextFormField>(height).controller?.text, '170');
      expect(tester.widget<TextFormField>(weight).controller?.text, '70,0');
    },
  );
}

enum BmiCategory {
  underweight('Thiếu cân'),
  healthyWeight('Trong khoảng khỏe mạnh'),
  overweight('Thừa cân'),
  obesity('Béo phì');

  const BmiCategory(this.label);

  final String label;

  static BmiCategory fromValue(double value) => switch (value) {
    < 18.5 => underweight,
    < 25 => healthyWeight,
    < 30 => overweight,
    _ => obesity,
  };
}

class BmiResult {
  const BmiResult._(this.value);

  final double value;

  BmiCategory get category => BmiCategory.fromValue(value);

  static BmiResult? calculate({
    required double heightCm,
    required double weightKg,
  }) {
    if (!heightCm.isFinite ||
        !weightKg.isFinite ||
        heightCm <= 0 ||
        weightKg <= 0) {
      return null;
    }
    final heightMeters = heightCm / 100;
    final bmi = weightKg / (heightMeters * heightMeters);
    return bmi.isFinite && bmi > 0 ? BmiResult._(bmi) : null;
  }

  String get displayValue {
    final rounded = value.toStringAsFixed(1);
    final label = rounded.replaceAll('.', ',');
    // Rounding just below a boundary must not suggest a different category.
    return BmiCategory.fromValue(double.parse(rounded)) == category
        ? label
        : '< $label';
  }
}

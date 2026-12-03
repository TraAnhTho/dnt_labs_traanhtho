import 'package:flutter/material.dart';

import 'bmi_result.dart';

const _background = Color(0xFFF0F6F3);
const _ink = Color(0xFF183631);
const _accent = Color(0xFF206557);
const _muted = Color(0xFF4D6861);
const _border = Color(0xFFCCDCD6);

void main() => runApp(const BMICalculator());

class BMICalculator extends StatelessWidget {
  const BMICalculator({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BMI Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _accent),
        scaffoldBackgroundColor: _background,
      ),
      home: const InputPage(),
    );
  }
}

class InputPage extends StatefulWidget {
  const InputPage({super.key});

  @override
  State<InputPage> createState() => _InputPageState();
}

class _InputPageState extends State<InputPage> {
  final _form = GlobalKey<FormState>();
  final _height = TextEditingController(text: '180');
  final _weight = TextEditingController(text: '60');

  void _calculate() {
    if (!_form.currentState!.validate()) return;

    final result = BmiResult.calculate(
      heightCm: _parseMeasurement(_height.text)!,
      weightKg: _parseMeasurement(_weight.text)!,
    );
    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hãy kiểm tra lại chiều cao và cân nặng.'),
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => _ResultPage(
          result: result,
          height: _height.text.trim().replaceAll('.', ','),
          weight: _weight.text.trim().replaceAll('.', ','),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _PageBody(
        children: [
          const _PageTitle('BMI Calculator'),
          const SizedBox(height: 12),
          const Text(
            'Tính chỉ số khối cơ thể từ chiều cao và cân nặng.',
            style: TextStyle(color: _muted, fontSize: 17, height: 1.4),
          ),
          const SizedBox(height: 26),
          Form(
            key: _form,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _border),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    _MeasurementField(
                      controller: _height,
                      label: 'Chiều cao',
                      unit: 'cm',
                      icon: Icons.straighten_rounded,
                      action: TextInputAction.next,
                    ),
                    const SizedBox(height: 18),
                    _MeasurementField(
                      controller: _weight,
                      label: 'Cân nặng',
                      unit: 'kg',
                      icon: Icons.monitor_weight_outlined,
                      action: TextInputAction.done,
                      onSubmitted: _calculate,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _calculate,
            style: _buttonStyle,
            icon: const Icon(Icons.calculate_outlined),
            label: const Text('Tính BMI'),
          ),
          const SizedBox(height: 12),
          const Text(
            'Dành cho người từ 20 tuổi.',
            style: TextStyle(color: _muted, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

double? _parseMeasurement(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  return value != null && value.isFinite && value > 0 ? value : null;
}

final _buttonStyle = FilledButton.styleFrom(
  minimumSize: const Size.fromHeight(56),
  backgroundColor: _accent,
  foregroundColor: Colors.white,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
);

class _MeasurementField extends StatelessWidget {
  const _MeasurementField({
    required this.controller,
    required this.label,
    required this.unit,
    required this.icon,
    required this.action,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final String unit;
  final IconData icon;
  final TextInputAction action;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: action,
      onFieldSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
      validator: (text) =>
          _parseMeasurement(text ?? '') == null ? 'Nhập số lớn hơn 0.' : null,
      style: const TextStyle(
        color: _ink,
        fontSize: 24,
        fontWeight: FontWeight.w700,
      ),
      decoration: InputDecoration(
        labelText: label,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        prefixIcon: Icon(icon, color: _accent),
        suffixText: unit,
        suffixStyle: const TextStyle(color: _muted, fontSize: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class _ResultPage extends StatelessWidget {
  const _ResultPage({
    required this.result,
    required this.height,
    required this.weight,
  });

  final BmiResult result;
  final String height;
  final String weight;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _PageBody(
        children: [
          const _PageTitle('Kết quả BMI'),
          const SizedBox(height: 12),
          Text(
            'Chiều cao $height cm  ·  Cân nặng $weight kg',
            style: const TextStyle(color: _muted, fontSize: 16, height: 1.4),
          ),
          const SizedBox(height: 26),
          DecoratedBox(
            decoration: BoxDecoration(
              color: _ink,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Chỉ số BMI',
                    style: TextStyle(
                      color: Color(0xFFB5DACE),
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    result.displayValue,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 64,
                      height: 1.05,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    result.category.label,
                    style: const TextStyle(
                      color: Color(0xFFC7F0DE),
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Phân loại theo CDC cho người từ 20 tuổi. BMI là chỉ số sàng lọc.',
            style: TextStyle(color: _muted, fontSize: 14, height: 1.45),
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            style: _buttonStyle,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Chỉnh số đo'),
          ),
        ],
      ),
    );
  }
}

class _PageTitle extends StatelessWidget {
  const _PageTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        title,
        style: const TextStyle(
          color: _ink,
          fontSize: 42,
          height: 1.08,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _PageBody extends StatelessWidget {
  const _PageBody({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 28),
            children: children,
          ),
        ),
      ),
    );
  }
}

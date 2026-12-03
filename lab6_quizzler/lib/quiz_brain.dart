import 'question.dart';

class QuizBrain {
  static const _questions = [
    Question('Khi trời quang đãng, bầu trời thường có màu xanh.', true),
    Question('Mèo có thể bay.', false),
    Question('Flutter được phát triển bởi Google.', true),
    Question('2 + 2 = 5.', false),
    Question('Trái Đất có dạng gần hình cầu.', true),
  ];

  final _results = <bool>[];

  int get totalQuestions => _questions.length;
  int get answeredCount => _results.length;
  int get correctCount => _results.where((isCorrect) => isCorrect).length;
  bool? get lastResult => _results.isEmpty ? null : _results.last;

  Question? get currentQuestion =>
      answeredCount == totalQuestions ? null : _questions[answeredCount];

  bool? resultAt(int index) => index < answeredCount ? _results[index] : null;

  void answer(bool choice) {
    final question = currentQuestion;
    if (question != null) {
      _results.add(choice == question.questionAnswer);
    }
  }

  void reset() => _results.clear();
}

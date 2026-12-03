import 'package:flutter/material.dart';

import 'quiz_brain.dart';

const _paper = Color(0xFFF5F6FC);
const _ink = Color(0xFF20284B);
const _accent = Color(0xFF3F51AD);
const _correct = Color(0xFF18664B);
const _incorrect = Color(0xFF9F383F);

void main() => runApp(const Quizzler());

class Quizzler extends StatelessWidget {
  const Quizzler({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quizzler',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _accent),
        scaffoldBackgroundColor: _paper,
      ),
      home: const QuizPage(),
    );
  }
}

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  final _quiz = QuizBrain();

  @override
  Widget build(BuildContext context) {
    final question = _quiz.currentQuestion;
    final lastResult = _quiz.lastResult;

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 32),
              children: [
                const Text(
                  'Quizzler',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 48,
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 26),
                _QuizProgress(quiz: _quiz),
                const SizedBox(height: 24),
                if (question == null) ...[
                  _QuizPanel(
                    title: 'Hoàn thành',
                    content: '${_quiz.correctCount} / ${_quiz.totalQuestions}',
                    detail: 'Câu trả lời đúng',
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () => setState(_quiz.reset),
                    style: _actionStyle,
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text('Chơi lại'),
                  ),
                ] else ...[
                  _QuizPanel(
                    title: 'Đúng hay sai?',
                    content: question.questionText,
                  ),
                  const SizedBox(height: 18),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => setState(() => _quiz.answer(true)),
                          style: _actionStyle,
                          icon: const Icon(Icons.check_rounded),
                          label: const Text('Đúng'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => setState(() => _quiz.answer(false)),
                          style: _actionStyle,
                          icon: const Icon(Icons.close_rounded),
                          label: const Text('Sai'),
                        ),
                      ),
                    ],
                  ),
                  if (lastResult != null) ...[
                    const SizedBox(height: 16),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        lastResult
                            ? 'Câu trước trả lời đúng.'
                            : 'Câu trước trả lời sai.',
                        style: TextStyle(
                          color: lastResult ? _correct : _incorrect,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final _actionStyle = FilledButton.styleFrom(
  backgroundColor: _accent,
  foregroundColor: Colors.white,
  minimumSize: const Size.fromHeight(56),
  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
);

class _QuizProgress extends StatelessWidget {
  const _QuizProgress({required this.quiz});

  final QuizBrain quiz;

  @override
  Widget build(BuildContext context) {
    final total = quiz.totalQuestions;
    final progressLabel = quiz.currentQuestion == null
        ? 'Đã trả lời $total / $total'
        : 'Câu ${quiz.answeredCount + 1} / $total';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 18,
            runSpacing: 6,
            children: [
              Text(
                progressLabel,
                style: const TextStyle(
                  color: _ink,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
              Text(
                'Đúng ${quiz.correctCount}',
                style: const TextStyle(
                  color: _correct,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var index = 0; index < total; index++) ...[
              if (index > 0) const SizedBox(width: 6),
              Expanded(
                child: _ResultMark(
                  result: quiz.resultAt(index),
                  position: index + 1,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _ResultMark extends StatelessWidget {
  const _ResultMark({required this.result, required this.position});

  final bool? result;
  final int position;

  @override
  Widget build(BuildContext context) {
    final outcome = result;
    return Semantics(
      label: outcome == null
          ? 'Câu $position chưa trả lời'
          : (outcome ? 'Câu $position đúng' : 'Câu $position sai'),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: outcome == null
              ? const Color(0xFFE4E7F5)
              : (outcome ? _correct : _incorrect),
          borderRadius: BorderRadius.circular(6),
        ),
        child: SizedBox(
          height: 26,
          child: outcome == null
              ? null
              : Icon(
                  outcome ? Icons.check_rounded : Icons.close_rounded,
                  size: 17,
                  color: Colors.white,
                ),
        ),
      ),
    );
  }
}

class _QuizPanel extends StatelessWidget {
  const _QuizPanel({required this.title, required this.content, this.detail});

  final String title;
  final String content;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _ink,
        borderRadius: BorderRadius.circular(24),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 220),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFFBCC9FF),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                content,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: detail == null ? 32 : 58,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (detail case final summary?) ...[
                const SizedBox(height: 6),
                Text(
                  summary,
                  style: const TextStyle(
                    color: Color(0xFFD8DFFB),
                    fontSize: 16,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

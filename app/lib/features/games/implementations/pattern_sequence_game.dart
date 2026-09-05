import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../core/cognitive_game.dart';

class PatternSequenceGame implements CognitiveGame {
  @override
  String get gameId => 'pattern-sequence';
  @override
  String get category => 'pattern';
  @override
  String get version => '1.0.0';

  @override
  GameHelpContent getHelp(AppLocalizations l10n) => GameHelpContent(
    purpose: l10n.helpPatternPurpose,
    whatToDo: l10n.helpPatternWhat,
    rules: l10n.helpPatternRules,
    example: l10n.helpPatternExample,
    howItEnds: l10n.helpPatternEnds,
  );

  @override
  Widget buildGame({
    required int difficulty,
    required void Function(GameOutcome outcome) onComplete,
    required bool reducedAnimation,
  }) => _PatternWidget(onComplete: onComplete);
}

class _PatternWidget extends StatefulWidget {
  final void Function(GameOutcome outcome) onComplete;
  const _PatternWidget({required this.onComplete});

  @override
  State<_PatternWidget> createState() => _PatternWidgetState();
}

class _PatternWidgetState extends State<_PatternWidget> {
  int round = 0;
  int correct = 0;
  int errors = 0;
  final _start = DateTime.now();
  final _rounds = 5;

  final _patterns = [
    _Pattern([Colors.red, Colors.blue, Colors.red, Colors.blue], Colors.red),
    _Pattern([
      Colors.green,
      Colors.green,
      Colors.orange,
      Colors.green,
      Colors.green,
    ], Colors.orange),
    _Pattern([
      Colors.purple,
      Colors.yellow,
      Colors.purple,
      Colors.yellow,
      Colors.purple,
    ], Colors.yellow),
    _Pattern([Colors.teal, Colors.teal, Colors.teal, Colors.pink], Colors.pink),
    _Pattern([
      Colors.amber,
      Colors.cyan,
      Colors.amber,
      Colors.cyan,
      Colors.amber,
    ], Colors.cyan),
  ];

  void _answer(Color choice) {
    final pattern = _patterns[round % _patterns.length];
    if (choice == pattern.answer) {
      correct++;
    } else {
      errors++;
    }
    round++;
    if (round >= _rounds) {
      _finish();
    } else {
      setState(() {});
    }
  }

  void _finish() {
    final duration = DateTime.now().difference(_start).inMilliseconds;
    widget.onComplete(
      GameOutcome(
        score: (correct / _rounds * 100),
        accuracy: correct / _rounds,
        errors: errors,
        attempts: _rounds,
        durationMs: duration,
        completionStatus: 'completed',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pattern = _patterns[round % _patterns.length];
    final options = {
      pattern.answer,
      ...pattern.sequence.take(2).where((c) => c != pattern.answer),
    }.take(3).toList();
    options.shuffle();

    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Text(
          l10n.patternLabel(round + 1, _rounds),
          style: const TextStyle(fontSize: 20),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ...pattern.sequence.map(
              (c) => Padding(
                padding: const EdgeInsets.all(4),
                child: Container(width: 40, height: 40, color: c),
              ),
            ),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black, width: 2),
              ),
              child: const Icon(Icons.question_mark),
            ),
          ],
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 16,
          children: options
              .map(
                (c) => GestureDetector(
                  onTap: () => _answer(c),
                  child: Container(width: 60, height: 60, color: c),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _Pattern {
  final List<Color> sequence;
  final Color answer;
  _Pattern(this.sequence, this.answer);
}

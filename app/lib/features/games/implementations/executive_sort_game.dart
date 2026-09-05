import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../core/cognitive_game.dart';

class ExecutiveSortGame implements CognitiveGame {
  @override
  String get gameId => 'executive-sort';
  @override
  String get category => 'executive';
  @override
  String get version => '1.0.0';

  @override
  GameHelpContent getHelp(AppLocalizations l10n) => GameHelpContent(
        purpose: l10n.helpExecutivePurpose,
        whatToDo: l10n.helpExecutiveWhat,
        rules: l10n.helpExecutiveRules,
        example: l10n.helpExecutiveExample,
        howItEnds: l10n.helpExecutiveEnds,
      );

  @override
  Widget buildGame({
    required int difficulty,
    required void Function(GameOutcome outcome) onComplete,
    required bool reducedAnimation,
  }) =>
      _ExecutiveSortWidget(onComplete: onComplete);
}

class _ExecutiveSortWidget extends StatefulWidget {
  final void Function(GameOutcome outcome) onComplete;
  const _ExecutiveSortWidget({required this.onComplete});

  @override
  State<_ExecutiveSortWidget> createState() => _ExecutiveSortWidgetState();
}

class _ExecutiveSortWidgetState extends State<_ExecutiveSortWidget> {
  int index = 0;
  int correct = 0;
  int errors = 0;
  final _start = DateTime.now();
  final _numbers = [2, 7, 4, 9, 6, 3, 8, 5];

  void _sort(bool left) {
    final n = _numbers[index];
    final isEven = n % 2 == 0;
    if ((left && isEven) || (!left && !isEven)) {
      correct++;
    } else {
      errors++;
    }
    index++;
    if (index >= _numbers.length) {
      _finish();
    } else {
      setState(() {});
    }
  }

  void _finish() {
    widget.onComplete(GameOutcome(
      score: correct / _numbers.length * 100,
      accuracy: correct / _numbers.length,
      errors: errors,
      attempts: _numbers.length,
      durationMs: DateTime.now().difference(_start).inMilliseconds,
      completionStatus: 'completed',
    ));
  }

  @override
  Widget build(BuildContext context) {
    if (index >= _numbers.length) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(l10n.evenLeftOddRight, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 32),
        Text('${_numbers[index]}', style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold)),
        const SizedBox(height: 48),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton(onPressed: () => _sort(true), child: Text('← ${l10n.sortLeft}')),
            ElevatedButton(onPressed: () => _sort(false), child: Text('${l10n.sortRight} →')),
          ],
        ),
        const SizedBox(height: 16),
        Text('${index + 1} / ${_numbers.length}'),
      ],
    );
  }
}

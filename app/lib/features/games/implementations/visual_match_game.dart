import 'dart:math';
import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../core/cognitive_game.dart';

class VisualMatchGame implements CognitiveGame {
  @override
  String get gameId => 'visual-match';
  @override
  String get category => 'visual';
  @override
  String get version => '1.0.0';

  @override
  GameHelpContent getHelp(AppLocalizations l10n) => GameHelpContent(
        purpose: l10n.helpVisualPurpose,
        whatToDo: l10n.helpVisualWhat,
        rules: l10n.helpVisualRules,
        example: l10n.helpVisualExample,
        howItEnds: l10n.helpVisualEnds,
      );

  @override
  Widget buildGame({
    required int difficulty,
    required void Function(GameOutcome outcome) onComplete,
    required bool reducedAnimation,
  }) =>
      _VisualMatchWidget(onComplete: onComplete);
}

class _VisualMatchWidget extends StatefulWidget {
  final void Function(GameOutcome outcome) onComplete;
  const _VisualMatchWidget({required this.onComplete});

  @override
  State<_VisualMatchWidget> createState() => _VisualMatchWidgetState();
}

class _VisualMatchWidgetState extends State<_VisualMatchWidget> {
  int round = 0;
  int correct = 0;
  int errors = 0;
  late double targetAngle;
  late List<double> options;
  final _start = DateTime.now();

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _newRound() {
    targetAngle = [0.0, 90.0, 180.0, 270.0][Random().nextInt(4)];
    options = [targetAngle, ...([0.0, 90.0, 180.0, 270.0]..remove(targetAngle)).take(2)]..shuffle();
  }

  void _select(double angle) {
    if (angle == targetAngle) {
      correct++;
    } else {
      errors++;
    }
    round++;
    if (round >= 5) {
      _finish();
    } else {
      setState(() => _newRound());
    }
  }

  void _finish() {
    widget.onComplete(GameOutcome(
      score: correct / 5 * 100,
      accuracy: correct / 5,
      errors: errors,
      attempts: 5,
      durationMs: DateTime.now().difference(_start).inMilliseconds,
      completionStatus: 'completed',
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Text(l10n.roundOf(round + 1, 5)),
        const SizedBox(height: 24),
        Transform.rotate(
          angle: targetAngle * pi / 180,
          child: const Icon(Icons.navigation, size: 64),
        ),
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: options.map((a) => GestureDetector(
                onTap: () => _select(a),
                child: Transform.rotate(
                  angle: a * pi / 180,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.navigation, size: 48),
                  ),
                ),
              )).toList(),
        ),
      ],
    );
  }
}

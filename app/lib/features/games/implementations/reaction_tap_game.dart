import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../core/cognitive_game.dart';

class ReactionTapGame implements CognitiveGame {
  @override
  String get gameId => 'reaction-tap';
  @override
  String get category => 'reaction';
  @override
  String get version => '1.0.0';

  @override
  GameHelpContent getHelp(AppLocalizations l10n) => GameHelpContent(
        purpose: l10n.helpReactionPurpose,
        whatToDo: l10n.helpReactionWhat,
        rules: l10n.helpReactionRules,
        example: l10n.helpReactionExample,
        howItEnds: l10n.helpReactionEnds,
      );

  @override
  Widget buildGame({
    required int difficulty,
    required void Function(GameOutcome outcome) onComplete,
    required bool reducedAnimation,
  }) =>
      _ReactionTapWidget(onComplete: onComplete);
}

enum _Phase { waiting, ready, tapped, tooEarly }

class _ReactionTapWidget extends StatefulWidget {
  final void Function(GameOutcome outcome) onComplete;
  const _ReactionTapWidget({required this.onComplete});

  @override
  State<_ReactionTapWidget> createState() => _ReactionTapWidgetState();
}

class _ReactionTapWidgetState extends State<_ReactionTapWidget> {
  _Phase phase = _Phase.waiting;
  int round = 0;
  int errors = 0;
  final List<int> times = [];
  DateTime? greenTime;
  Timer? _timer;
  final _rounds = 5;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startRound() {
    setState(() => phase = _Phase.waiting);
    final delay = 1500 + Random().nextInt(3000);
    _timer = Timer(Duration(milliseconds: delay), () {
      if (!mounted) return;
      setState(() {
        phase = _Phase.ready;
        greenTime = DateTime.now();
      });
    });
  }

  void _tap() {
    if (phase == _Phase.waiting) {
      _timer?.cancel();
      setState(() {
        phase = _Phase.tooEarly;
        errors++;
      });
      Future.delayed(const Duration(seconds: 1), _startRound);
      return;
    }
    if (phase != _Phase.ready) return;
    final ms = DateTime.now().difference(greenTime!).inMilliseconds;
    times.add(ms);
    round++;
    if (round >= _rounds) {
      _finish();
    } else {
      _startRound();
    }
  }

  void _finish() {
    final avg = times.isEmpty ? 0 : times.reduce((a, b) => a + b) / times.length;
    final score = (1000 - avg).clamp(0, 1000) / 10;
    widget.onComplete(GameOutcome(
      score: score,
      accuracy: errors == 0 ? 1.0 : ( _rounds - errors) / _rounds,
      errors: errors,
      attempts: _rounds,
      durationMs: times.fold(0, (a, b) => a + b),
      completionStatus: 'completed',
    ));
  }

  @override
  void initState() {
    super.initState();
    _startRound();
  }

  Color get _color {
    switch (phase) {
      case _Phase.waiting:
        return Colors.grey;
      case _Phase.ready:
        return Colors.green;
      case _Phase.tooEarly:
        return Colors.red;
      case _Phase.tapped:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(l10n.roundOf(round, _rounds), style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 24),
        GestureDetector(
          onTap: _tap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 200,
            height: 200,
            decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
          ),
        ),
        const SizedBox(height: 24),
        if (phase == _Phase.tooEarly)
          Text(l10n.tooEarly, style: const TextStyle(color: Colors.red)),
        if (phase == _Phase.waiting)
          Text(l10n.waitForGreen),
        if (phase == _Phase.ready)
          Text(l10n.tapNow, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

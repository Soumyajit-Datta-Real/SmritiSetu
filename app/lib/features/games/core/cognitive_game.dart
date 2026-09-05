import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';

abstract class CognitiveGame {
  String get gameId;
  String get category;
  String get version;

  GameHelpContent getHelp(AppLocalizations l10n);

  Widget buildGame({
    required int difficulty,
    required void Function(GameOutcome outcome) onComplete,
    required bool reducedAnimation,
  });
}

class GameHelpContent {
  final String purpose;
  final String whatToDo;
  final String rules;
  final String example;
  final String howItEnds;

  const GameHelpContent({
    required this.purpose,
    required this.whatToDo,
    required this.rules,
    required this.example,
    required this.howItEnds,
  });
}

class GameOutcome {
  final double score;
  final double accuracy;
  final int errors;
  final int attempts;
  final int durationMs;
  final String completionStatus;

  const GameOutcome({
    required this.score,
    required this.accuracy,
    required this.errors,
    required this.attempts,
    required this.durationMs,
    required this.completionStatus,
  });
}

class GameRegistry {
  static final Map<String, CognitiveGame Function()> _games = {};

  static void register(String id, CognitiveGame Function() factory) {
    _games[id] = factory;
  }

  static CognitiveGame? get(String id) => _games[id]?.call();

  static List<String> get allIds => _games.keys.toList();
}

import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../core/cognitive_game.dart';

class LanguageCategoryGame implements CognitiveGame {
  @override
  String get gameId => 'language-category';
  @override
  String get category => 'language';
  @override
  String get version => '1.0.0';

  @override
  GameHelpContent getHelp(AppLocalizations l10n) => GameHelpContent(
        purpose: l10n.helpLanguagePurpose,
        whatToDo: l10n.helpLanguageWhat,
        rules: l10n.helpLanguageRules,
        example: l10n.helpLanguageExample,
        howItEnds: l10n.helpLanguageEnds,
      );

  @override
  Widget buildGame({
    required int difficulty,
    required void Function(GameOutcome outcome) onComplete,
    required bool reducedAnimation,
  }) =>
      _LanguageCategoryWidget(onComplete: onComplete);
}

class _LanguageCategoryWidget extends StatefulWidget {
  final void Function(GameOutcome outcome) onComplete;
  const _LanguageCategoryWidget({required this.onComplete});

  @override
  State<_LanguageCategoryWidget> createState() => _LanguageCategoryWidgetState();
}

class _LanguageCategoryWidgetState extends State<_LanguageCategoryWidget> {
  int index = 0;
  int correct = 0;
  int errors = 0;
  final _start = DateTime.now();

  final _words = [
    ('Apple', 'fruits'),
    ('Dog', 'animals'),
    ('Red', 'colors'),
    ('Banana', 'fruits'),
    ('Cat', 'animals'),
    ('Blue', 'colors'),
  ];

  void _pick(String category) {
    if (_words[index].$2 == category) {
      correct++;
    } else {
      errors++;
    }
    index++;
    if (index >= _words.length) {
      _finish();
    } else {
      setState(() {});
    }
  }

  void _finish() {
    widget.onComplete(GameOutcome(
      score: correct / _words.length * 100,
      accuracy: correct / _words.length,
      errors: errors,
      attempts: _words.length,
      durationMs: DateTime.now().difference(_start).inMilliseconds,
      completionStatus: 'completed',
    ));
  }

  @override
  Widget build(BuildContext context) {
    if (index >= _words.length) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final word = _words[index];
    final categories = {
      'fruits': l10n.categoryFruits,
      'animals': l10n.categoryAnimals,
      'colors': l10n.categoryColors,
    };
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('${index + 1} / ${_words.length}', style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 24),
        Text(word.$1, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
        const SizedBox(height: 32),
        ...categories.entries.map((e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: SizedBox(
                width: 200,
                child: ElevatedButton(
                  onPressed: () => _pick(e.key),
                  child: Text(e.value),
                ),
              ),
            )),
      ],
    );
  }
}

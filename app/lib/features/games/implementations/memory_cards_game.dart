import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../core/cognitive_game.dart';

class MemoryCardsGame implements CognitiveGame {
  @override
  String get gameId => 'memory-cards';
  @override
  String get category => 'memory';
  @override
  String get version => '1.0.0';

  @override
  GameHelpContent getHelp(AppLocalizations l10n) => GameHelpContent(
    purpose: l10n.helpMemoryPurpose,
    whatToDo: l10n.helpMemoryWhat,
    rules: l10n.helpMemoryRules,
    example: l10n.helpMemoryExample,
    howItEnds: l10n.helpMemoryEnds,
  );

  @override
  Widget buildGame({
    required int difficulty,
    required void Function(GameOutcome outcome) onComplete,
    required bool reducedAnimation,
  }) => _MemoryCardsWidget(
    pairCount: 4 + difficulty,
    onComplete: onComplete,
    reducedAnimation: reducedAnimation,
  );
}

class _MemoryCardsWidget extends StatefulWidget {
  final int pairCount;
  final void Function(GameOutcome outcome) onComplete;
  final bool reducedAnimation;

  const _MemoryCardsWidget({
    required this.pairCount,
    required this.onComplete,
    required this.reducedAnimation,
  });

  @override
  State<_MemoryCardsWidget> createState() => _MemoryCardsWidgetState();
}

class _MemoryCardsWidgetState extends State<_MemoryCardsWidget> {
  late List<_Card> cards;
  int? firstIndex;
  int? secondIndex;
  int matches = 0;
  int errors = 0;
  int attempts = 0;
  final _startTime = DateTime.now();
  final _icons = [
    Icons.star,
    Icons.favorite,
    Icons.home,
    Icons.pets,
    Icons.eco,
    Icons.wb_sunny,
    Icons.cloud,
    Icons.music_note,
  ];

  @override
  void initState() {
    super.initState();
    _initCards();
  }

  void _initCards() {
    final rng = Random();
    final symbols = _icons.take(widget.pairCount).toList();
    final deck = [...symbols, ...symbols]..shuffle(rng);
    cards = deck.map((icon) => _Card(icon: icon)).toList();
  }

  void _onTap(int index) {
    if (cards[index].matched || firstIndex == index) return;
    if (secondIndex != null) return;

    setState(() => cards[index].flipped = true);

    if (firstIndex == null) {
      firstIndex = index;
      return;
    }

    secondIndex = index;
    attempts++;
    final match = cards[firstIndex!].icon == cards[secondIndex!].icon;

    if (match) {
      setState(() {
        cards[firstIndex!].matched = true;
        cards[secondIndex!].matched = true;
        matches++;
      });
      _resetSelection();
      if (matches == widget.pairCount) _finish();
    } else {
      errors++;
      final delay = widget.reducedAnimation ? 300 : 800;
      Future.delayed(Duration(milliseconds: delay), () {
        if (!mounted) return;
        setState(() {
          cards[firstIndex!].flipped = false;
          cards[secondIndex!].flipped = false;
        });
        _resetSelection();
      });
    }
  }

  void _resetSelection() {
    firstIndex = null;
    secondIndex = null;
  }

  void _finish() {
    final duration = DateTime.now().difference(_startTime).inMilliseconds;
    final accuracy = attempts > 0 ? (matches / attempts).toDouble() : 1.0;
    final score = (accuracy * 100).clamp(0, 100).toDouble();
    widget.onComplete(
      GameOutcome(
        score: score,
        accuracy: accuracy,
        errors: errors,
        attempts: attempts,
        durationMs: duration,
        completionStatus: 'completed',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cols = widget.pairCount <= 4 ? 4 : 4;
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: cards.length,
      itemBuilder: (_, i) {
        final card = cards[i];
        return GestureDetector(
          onTap: () => _onTap(i),
          child: AnimatedContainer(
            duration: widget.reducedAnimation
                ? Duration.zero
                : const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              color: card.matched
                  ? Colors.green.shade100
                  : card.flipped
                  ? Colors.white
                  : Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: card.flipped || card.matched
                  ? Icon(
                      card.icon,
                      size: 36,
                      color: Theme.of(context).colorScheme.primary,
                    )
                  : const Icon(
                      Icons.help_outline,
                      color: Colors.white,
                      size: 28,
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _Card {
  final IconData icon;
  bool flipped = false;
  bool matched = false;
  _Card({required this.icon});
}

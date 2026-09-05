import 'dart:math';
import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../core/cognitive_game.dart';

class AttentionFindGame implements CognitiveGame {
  @override
  String get gameId => 'attention-find';
  @override
  String get category => 'attention';
  @override
  String get version => '1.0.0';

  @override
  GameHelpContent getHelp(AppLocalizations l10n) => GameHelpContent(
        purpose: l10n.helpAttentionPurpose,
        whatToDo: l10n.helpAttentionWhat,
        rules: l10n.helpAttentionRules,
        example: l10n.helpAttentionExample,
        howItEnds: l10n.helpAttentionEnds,
      );

  @override
  Widget buildGame({
    required int difficulty,
    required void Function(GameOutcome outcome) onComplete,
    required bool reducedAnimation,
  }) =>
      _AttentionFindWidget(difficulty: difficulty, onComplete: onComplete);
}

class _AttentionFindWidget extends StatefulWidget {
  final int difficulty;
  final void Function(GameOutcome outcome) onComplete;

  const _AttentionFindWidget({required this.difficulty, required this.onComplete});

  @override
  State<_AttentionFindWidget> createState() => _AttentionFindWidgetState();
}

class _AttentionFindWidgetState extends State<_AttentionFindWidget> {
  late List<_Item> items;
  late IconData target;
  int found = 0;
  int errors = 0;
  int targets = 3;
  final _start = DateTime.now();

  @override
  void initState() {
    super.initState();
    targets = 2 + widget.difficulty;
    _generate();
  }

  void _generate() {
    final icons = [Icons.circle, Icons.square, Icons.change_history, Icons.pentagon, Icons.star];
    target = icons[Random().nextInt(icons.length)];
    final others = icons.where((i) => i != target).toList();
    items = [];
    for (var i = 0; i < targets; i++) {
      items.add(_Item(icon: target, isTarget: true));
    }
    for (var i = 0; i < 12 + widget.difficulty * 3; i++) {
      items.add(_Item(icon: others[Random().nextInt(others.length)], isTarget: false));
    }
    items.shuffle();
  }

  void _tap(int index) {
    if (items[index].tapped) return;
    setState(() => items[index].tapped = true);
    if (items[index].isTarget) {
      found++;
      if (found >= targets) _finish();
    } else {
      errors++;
    }
  }

  void _finish() {
    final duration = DateTime.now().difference(_start).inMilliseconds;
    final total = found + errors;
    final accuracy = total > 0 ? found / total : 1.0;
    widget.onComplete(GameOutcome(
      score: (accuracy * 100).clamp(0, 100),
      accuracy: accuracy,
      errors: errors,
      attempts: found + errors,
      durationMs: duration,
      completionStatus: 'completed',
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('${l10n.findLabel}: ', style: const TextStyle(fontSize: 20)),
              Icon(target, size: 40, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 16),
              Text('$found / $targets'),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final item = items[i];
              return GestureDetector(
                onTap: () => _tap(i),
                child: Container(
                  decoration: BoxDecoration(
                    color: item.tapped
                        ? (item.isTarget ? Colors.green.shade100 : Colors.red.shade100)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Icon(item.icon, size: 28),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Item {
  final IconData icon;
  final bool isTarget;
  bool tapped = false;
  _Item({required this.icon, required this.isTarget});
}

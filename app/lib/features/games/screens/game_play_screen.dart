import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/providers/providers.dart';
import '../../../domain/models/models.dart';
import '../core/cognitive_game.dart';
import '../game_registry.dart';

class GamePlayScreen extends ConsumerStatefulWidget {
  final String gameId;
  final String? assignmentId;
  final int difficulty;

  const GamePlayScreen({
    super.key,
    required this.gameId,
    this.assignmentId,
    this.difficulty = 1,
  });

  @override
  ConsumerState<GamePlayScreen> createState() => _GamePlayScreenState();
}

class _GamePlayScreenState extends ConsumerState<GamePlayScreen> {
  bool _showHelp = true;
  GameOutcome? _outcome;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final game = GameRegistry.get(widget.gameId);
    if (game == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.activities)),
        body: Center(child: Text(l10n.noDataAvailable)),
      );
    }

    final help = game.getHelp(l10n);
    final reduced = ref.watch(settingsProvider).reducedAnimation;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizedGameName(l10n, widget.gameId)),
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () => setState(() => _showHelp = true),
            tooltip: l10n.howToPlay,
          ),
        ],
      ),
      body: _outcome != null
          ? _ResultView(outcome: _outcome!, onDone: () => context.pop())
          : _showHelp
              ? _HelpView(
                  help: help,
                  onStart: () => setState(() => _showHelp = false),
                )
              : game.buildGame(
                  difficulty: widget.difficulty,
                  reducedAnimation: reduced,
                  onComplete: (outcome) async {
                    final session = ref.read(sessionProvider)!;
                    final result = GameResult(
                      id: const Uuid().v4(),
                      patientId: session.userId,
                      gameId: widget.gameId,
                      assignmentId: widget.assignmentId,
                      timestamp: DateTime.now(),
                      durationMs: outcome.durationMs,
                      score: outcome.score,
                      accuracy: outcome.accuracy,
                      errors: outcome.errors,
                      attempts: outcome.attempts,
                      difficulty: widget.difficulty,
                      completionStatus: outcome.completionStatus,
                      gameVersion: game.version,
                    );
                    await ref.read(syncEngineProvider).saveGameResult(result);
                    if (mounted) setState(() => _outcome = outcome);
                  },
                ),
    );
  }
}

class _HelpView extends StatelessWidget {
  final GameHelpContent help;
  final VoidCallback onStart;

  const _HelpView({required this.help, required this.onStart});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(l10n.howToPlay, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        _section(l10n.purpose, help.purpose),
        _section(l10n.whatToDo, help.whatToDo),
        _section(l10n.rules, help.rules),
        _section(l10n.example, help.example),
        _section(l10n.howItEnds, help.howItEnds),
        const SizedBox(height: 24),
        ElevatedButton(onPressed: onStart, child: Text(l10n.startGame)),
      ],
    );
  }

  Widget _section(String title, String body) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 4),
            Text(body, style: const TextStyle(fontSize: 16)),
          ],
        ),
      );
}

class _ResultView extends StatelessWidget {
  final GameOutcome outcome;
  final VoidCallback onDone;

  const _ResultView({required this.outcome, required this.onDone});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(l10n.statusCompleted, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            Text('${l10n.score}: ${outcome.score.toStringAsFixed(0)}'),
            Text('${l10n.accuracy}: ${(outcome.accuracy * 100).toStringAsFixed(0)}%'),
            Text('${l10n.duration}: ${(outcome.durationMs / 1000).toStringAsFixed(1)}s'),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: onDone, child: Text(l10n.finish)),
          ],
        ),
      ),
    );
  }
}

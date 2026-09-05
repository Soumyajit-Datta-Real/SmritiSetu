import '../../../l10n/app_localizations.dart';
import 'core/cognitive_game.dart';
import 'implementations/memory_cards_game.dart';
import 'implementations/attention_find_game.dart';
import 'implementations/reaction_tap_game.dart';
import 'implementations/pattern_sequence_game.dart';
import 'implementations/visual_match_game.dart';
import 'implementations/language_category_game.dart';
import 'implementations/executive_sort_game.dart';

void registerAllGames() {
  GameRegistry.register('memory-cards', () => MemoryCardsGame());
  GameRegistry.register('attention-find', () => AttentionFindGame());
  GameRegistry.register('reaction-tap', () => ReactionTapGame());
  GameRegistry.register('pattern-sequence', () => PatternSequenceGame());
  GameRegistry.register('visual-match', () => VisualMatchGame());
  GameRegistry.register('language-category', () => LanguageCategoryGame());
  GameRegistry.register('executive-sort', () => ExecutiveSortGame());
}

String gameNameKey(String gameId) {
  const map = {
    'memory-cards': 'gameMemoryCards',
    'attention-find': 'gameAttentionFind',
    'reaction-tap': 'gameReactionTap',
    'pattern-sequence': 'gamePatternSequence',
    'visual-match': 'gameVisualMatch',
    'language-category': 'gameLanguageCategory',
    'executive-sort': 'gameExecutiveSort',
  };
  return map[gameId] ?? gameId;
}

String localizedGameName(AppLocalizations l10n, String gameId) {
  switch (gameId) {
    case 'memory-cards':
      return l10n.gameMemoryCards;
    case 'attention-find':
      return l10n.gameAttentionFind;
    case 'reaction-tap':
      return l10n.gameReactionTap;
    case 'pattern-sequence':
      return l10n.gamePatternSequence;
    case 'visual-match':
      return l10n.gameVisualMatch;
    case 'language-category':
      return l10n.gameLanguageCategory;
    case 'executive-sort':
      return l10n.gameExecutiveSort;
    default:
      return gameId;
  }
}

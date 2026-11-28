import '../../cards/models/cards.dart';
import '../../players/models/player.dart';
import '../models/game_rules.dart';
import '../models/game_state.dart';
import '../validators/game_rule_validation_result.dart';

abstract interface class GameRuleInterface<TGameState> {
  /// Configuration used by this game.
  GameRules get rules;

  /// Creates the initial game-specific state.
  TGameState createInitialState({
    required GameState matchState,
    required List<Player> players,
  });

  /// Validates the combinations arranged by a player.
  GameRuleValidationResult validateCombinations({
    required GameState matchState,
    required TGameState gameState,
    required Player player,
    required List<List<Card>> combinations,
  });

  /// Checks whether a player satisfies the game's qualification rules.
  GameRuleValidationResult validateQualification({
    required GameState matchState,
    required TGameState gameState,
    required Player player,
    required List<List<Card>> combinations,
  });

  /// Checks whether a player can finish the current round.
  GameRuleValidationResult validateRoundFinish({
    required GameState matchState,
    required TGameState gameState,
    required Player player,
    required List<List<Card>> combinations,
  });
}

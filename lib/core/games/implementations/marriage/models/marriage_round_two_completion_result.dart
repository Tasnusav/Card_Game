import '../../../../game_engine/validators/game_rule_validation_result.dart';
import '../marriage_game_state.dart';

class MarriageRoundTwoCompletionResult {
  final GameRuleValidationResult validationResult;
  final MarriageGameState gameState;

  const MarriageRoundTwoCompletionResult({
    required this.validationResult,
    required this.gameState,
  });

  bool get isSuccessful => validationResult.isValid;
}

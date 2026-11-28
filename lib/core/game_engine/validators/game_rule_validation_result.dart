class GameRuleValidationResult {
  final bool isValid;
  final String? reason;

  const GameRuleValidationResult._({required this.isValid, this.reason});

  const GameRuleValidationResult.valid() : this._(isValid: true);

  const GameRuleValidationResult.invalid(String reason)
    : this._(isValid: false, reason: reason);
}

//EXAMPLE

// final rules = GameRules(
//   gameId: 'game_001',
//   gameName: 'Example Game',
//   minPlayers: 2,
//   maxPlayers: 6,
//   cardsPerPlayer: 5,
//   allowMultipleCardThrowing: true,
//   maxCardsPerThrow: 3,
//   discardPickupMode: DiscardPickupMode.topOnly,
//   canPickupOwnDiscard: false,
//   canPickupOpponentDiscard: true,
// );

import '../../../game_engine/enums/dealer_dealing_position.dart';
import '../../../game_engine/enums/dealer_rotation.dart';
import '../../../game_engine/enums/dealing_direction.dart';
import '../../../game_engine/enums/discard_pickup_mode.dart';
import '../../../game_engine/models/game_rules.dart';
import 'enums/marriage_phase.dart';
import 'marriage_game_state.dart';

class MarriageGame {
  static const GameRules rules = GameRules(
    gameId: 'marriage',
    gameName: 'Marriage',

    minPlayers: 2,
    maxPlayers: 5,

    cardsPerPlayer: 21,

    dealingDirection: DealingDirection.counterClockwise,
    dealerRotation: DealerRotation.counterClockwise,
    dealerDealingPosition: DealerDealingPosition.last,

    discardPickupMode: DiscardPickupMode.topOnly,
    canPickupOwnDiscard: false,
    canPickupOpponentDiscard: true,

    numberOfDecks: 3,
    jokerCount: 3,
    supermanCount: 1,
  );

  const MarriageGame();

  MarriageGameState createInitialState({required String dealId}) {
    if (dealId.trim().isEmpty) {
      throw ArgumentError('Deal ID cannot be empty.');
    }

    return MarriageGameState(dealId: dealId, phase: MarriagePhase.firstRound);
  }
}

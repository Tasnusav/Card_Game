import '../enums/dealing_direction.dart';
import '../enums/dealer_rotation.dart';
import '../enums/discard_pickup_mode.dart';
import '../enums/dealer_dealing_position.dart';

class GameRules {
  final String gameId;
  final String gameName;
  final DealerDealingPosition dealerDealingPosition;
  // Player limits
  final int minPlayers;
  final int maxPlayers;

  // Card distribution
  final int cardsPerPlayer;
  final DealingDirection dealingDirection;
  final DealerRotation dealerRotation;

  // Throwing rules
  final bool allowMultipleCardThrowing;
  final int maxCardsPerThrow;

  // Discard pickup rules
  final DiscardPickupMode discardPickupMode;
  final bool canPickupOwnDiscard;
  final bool canPickupOpponentDiscard;

  // Wild card configuration
  final int numberOfDecks;
  final int jokerCount;
  final int supermanCount;

  const GameRules({
    required this.gameId,
    required this.gameName,
    required this.minPlayers,
    required this.maxPlayers,
    required this.cardsPerPlayer,
    this.dealerDealingPosition = DealerDealingPosition.first,
    this.dealingDirection = DealingDirection.clockwise,
    this.dealerRotation = DealerRotation.clockwise,
    this.allowMultipleCardThrowing = false,
    this.maxCardsPerThrow = 1,
    this.discardPickupMode = DiscardPickupMode.none,
    this.canPickupOwnDiscard = false,
    this.canPickupOpponentDiscard = true,
    this.numberOfDecks = 1,
    this.jokerCount = 0,
    this.supermanCount = 0,
  }) : assert(minPlayers >= 2),
       assert(maxPlayers >= minPlayers),
       assert(cardsPerPlayer > 0),
       assert(maxCardsPerThrow > 0),
       assert(allowMultipleCardThrowing || maxCardsPerThrow == 1),
       assert(numberOfDecks > 0),
       assert(jokerCount >= 0),
       assert(supermanCount >= 0);

  bool isValidPlayerCount(int count) {
    return count >= minPlayers && count <= maxPlayers;
  }

  int get totalAvailableCards {
    return (numberOfDecks * 52) + jokerCount + supermanCount;
  }

  bool canDistributeTo(int playerCount) {
    return isValidPlayerCount(playerCount) &&
        (playerCount * cardsPerPlayer <= totalAvailableCards);
  }
}

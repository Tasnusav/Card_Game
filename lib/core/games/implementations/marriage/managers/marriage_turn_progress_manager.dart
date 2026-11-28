import '../enums/marriage_turn_stage.dart';

class MarriageTurnProgressManager {
  String? _playerId;
  MarriageTurnStage _stage = MarriageTurnStage.awaitingDraw;

  String? get playerId => _playerId;

  MarriageTurnStage get stage => _stage;

  bool get isInitialized => _playerId != null;

  void beginTurn(String playerId) {
    if (playerId.trim().isEmpty) {
      throw ArgumentError('Player ID cannot be empty.');
    }

    _playerId = playerId;
    _stage = MarriageTurnStage.awaitingDraw;
  }

  bool isPlayersTurn(String playerId) {
    return _playerId == playerId;
  }

  bool canDraw(String playerId) {
    return isPlayersTurn(playerId) && _stage == MarriageTurnStage.awaitingDraw;
  }

  bool canDiscard(String playerId) {
    return isPlayersTurn(playerId) &&
        _stage == MarriageTurnStage.awaitingDiscard;
  }

  bool canEndTurn(String playerId) {
    return isPlayersTurn(playerId) &&
        _stage == MarriageTurnStage.awaitingEndTurn;
  }

  bool markDrawCompleted(String playerId) {
    if (!canDraw(playerId)) {
      return false;
    }

    _stage = MarriageTurnStage.awaitingDiscard;
    return true;
  }

  bool markDiscardCompleted(String playerId) {
    if (!canDiscard(playerId)) {
      return false;
    }

    _stage = MarriageTurnStage.awaitingEndTurn;
    return true;
  }

  void reset() {
    _playerId = null;
    _stage = MarriageTurnStage.awaitingDraw;
  }
}

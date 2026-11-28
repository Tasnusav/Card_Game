import 'game_state.dart';

class GameSession<TGameState> {
  final GameState matchState;
  final TGameState gameState;

  const GameSession({required this.matchState, required this.gameState});
}

class MarriageWinnerPaymentCalculator {
  const MarriageWinnerPaymentCalculator();

  Map<String, int> calculate({
    required List<String> playerIds,
    required String? winnerPlayerId,
    required Set<String> playersWhoHaveSeenMaal,
  }) {
    if (winnerPlayerId == null) {
      return Map.unmodifiable({for (final playerId in playerIds) playerId: 0});
    }

    if (!playerIds.contains(winnerPlayerId)) {
      throw ArgumentError('Winner is not part of this match.');
    }

    final payments = <String, int>{
      for (final playerId in playerIds) playerId: 0,
    };

    var winnerTotal = 0;

    for (final playerId in playerIds) {
      if (playerId == winnerPlayerId) {
        continue;
      }

      final payment = playersWhoHaveSeenMaal.contains(playerId) ? 3 : 10;

      payments[playerId] = -payment;
      winnerTotal += payment;
    }

    payments[winnerPlayerId] = winnerTotal;

    return Map.unmodifiable(payments);
  }
}

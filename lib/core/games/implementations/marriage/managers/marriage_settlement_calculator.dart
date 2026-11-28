class MarriageSettlementCalculator {
  const MarriageSettlementCalculator();

  Map<String, int> calculate({
    required List<String> playerIds,
    required Map<String, int> effectiveMaalValuesByPlayer,
  }) {
    final totalMaalValue = playerIds.fold<int>(
      0,
      (total, playerId) => total + (effectiveMaalValuesByPlayer[playerId] ?? 0),
    );

    final playerCount = playerIds.length;

    return Map.unmodifiable({
      for (final playerId in playerIds)
        playerId:
            ((effectiveMaalValuesByPlayer[playerId] ?? 0) * playerCount) -
            totalMaalValue,
    });
  }
}

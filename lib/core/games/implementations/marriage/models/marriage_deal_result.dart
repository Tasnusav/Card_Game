enum MarriageDealEndReason {
  successfulShow,
  lastPlayerRemaining,
  noActivePlayers,
}

class MarriageDealResult {
  final List<String> activePlayerIds;
  final List<String> resignedPlayerIds;
  final Map<String, int> discardPenaltiesByPlayer;
  final String? lastActivePlayerId;
  final MarriageDealEndReason endReason;
  final Map<String, int> maalDiscardPenaltiesByPlayer;
  final Map<String, int> effectiveMaalValuesByPlayer;
  final Map<String, int> settlementPointsByPlayer;
  final int totalEffectiveMaalValue;
  final Map<String, int> winnerPaymentsByPlayer;
  final Map<String, int> finalScoresByPlayer;
  final int eightDubleeBonus;
  final Map<String, int> marriageBonusesByPlayer;
  final Map<String, int> normalTunnelaBonusesByPlayer;
  // This is the total Joker Tunnela value (45 initially dealt, 25 later),
  // not an extra amount on top of the normal three-Joker value.
  final Map<String, int> jokerTunnelaValuesByPlayer;
  final String dealId;

  const MarriageDealResult({
    required this.activePlayerIds,
    this.discardPenaltiesByPlayer = const {},
    this.settlementPointsByPlayer = const {},
    this.totalEffectiveMaalValue = 0,
    required this.resignedPlayerIds,
    required this.lastActivePlayerId,
    required this.endReason,
    this.maalDiscardPenaltiesByPlayer = const {},
    this.effectiveMaalValuesByPlayer = const {},
    this.winnerPaymentsByPlayer = const {},
    this.finalScoresByPlayer = const {},
    this.eightDubleeBonus = 0,
    this.marriageBonusesByPlayer = const {},
    this.normalTunnelaBonusesByPlayer = const {},
    this.jokerTunnelaValuesByPlayer = const {},
    required this.dealId,
  });

  String? get winnerPlayerId => lastActivePlayerId;

  bool get hasWinner => endReason != MarriageDealEndReason.noActivePlayers;

  bool get endedWithoutActivePlayers =>
      endReason == MarriageDealEndReason.noActivePlayers;
}

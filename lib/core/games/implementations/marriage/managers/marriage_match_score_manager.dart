import '../models/marriage_deal_result.dart';

class MarriageMatchScoreManager {
  final Map<String, int> _scoresByPlayer = {};
  final Set<String> _appliedDealIds = {};

  Map<String, int> get scoresByPlayer => Map.unmodifiable(_scoresByPlayer);

  Set<String> get appliedDealIds => Set.unmodifiable(_appliedDealIds);

  bool hasAppliedDeal(String dealId) {
    return _appliedDealIds.contains(dealId);
  }

  int getPlayerScore(String playerId) {
    return _scoresByPlayer[playerId] ?? 0;
  }

  int get totalAppliedDeals => _appliedDealIds.length;

  bool applyDealResult(MarriageDealResult result) {
    if (result.dealId.trim().isEmpty) {
      throw ArgumentError('Deal ID cannot be empty.');
    }

    if (_appliedDealIds.contains(result.dealId)) {
      return false;
    }

    for (final entry in result.finalScoresByPlayer.entries) {
      _scoresByPlayer.update(
        entry.key,
        (currentScore) => currentScore + entry.value,
        ifAbsent: () => entry.value,
      );
    }

    _appliedDealIds.add(result.dealId);

    return true;
  }

  void reset() {
    _scoresByPlayer.clear();
    _appliedDealIds.clear();
  }
}

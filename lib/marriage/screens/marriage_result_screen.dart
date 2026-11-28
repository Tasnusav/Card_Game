import 'package:material_ui/material_ui.dart';

import '../../core/games/implementations/marriage/models/marriage_deal_result.dart';
import '../../core/games/implementations/marriage/models/marriage_maal.dart';
import '../../core/players/models/player.dart';
import '../theme/marriage_theme.dart';
import '../widgets/controls/gold_button.dart';
import '../widgets/results/player_score_widget.dart';
import '../widgets/results/settlement_summary_widget.dart';
import '../widgets/results/winner_widget.dart';

/// Deal settlement & results overlay shown when a Marriage deal ends.
class MarriageResultScreen extends StatelessWidget {
  final MarriageDealResult result;
  final List<Player> players;
  final Map<String, int> matchScores;
  final MarriageMaal? maal;
  final VoidCallback onNextDeal;
  final VoidCallback onExit;

  const MarriageResultScreen({
    super.key,
    required this.result,
    required this.players,
    required this.matchScores,
    required this.maal,
    required this.onNextDeal,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    final namesById = {for (final p in players) p.id: p.name};
    final winnerName = result.winnerPlayerId != null
        ? namesById[result.winnerPlayerId]
        : null;

    return Container(
      color: Colors.black.withAlpha(185),
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640, maxHeight: 420),
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: MarriageTheme.modalPanelDecoration,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              WinnerWidget(
                winnerName: winnerName,
                endReason: result.endReason,
                maal: maal,
              ),
              const SizedBox(height: 10),
              SettlementSummaryWidget(
                result: result,
                playerNamesById: namesById,
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView(
                  children: [
                    for (final p in players)
                      PlayerScoreWidget(
                        playerName: p.name,
                        isWinner: p.id == result.winnerPlayerId,
                        isResigned: result.resignedPlayerIds.contains(p.id),
                        effectiveMaal:
                            result.effectiveMaalValuesByPlayer[p.id] ?? 0,
                        settlementPoints:
                            result.settlementPointsByPlayer[p.id] ?? 0,
                        winnerPayment: result.winnerPaymentsByPlayer[p.id] ?? 0,
                        finalScore: result.finalScoresByPlayer[p.id] ?? 0,
                        totalMatchScore: matchScores[p.id] ?? 0,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: onExit,
                    child: const Text(
                      'Exit',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GoldButton(
                    label: 'Next Deal',
                    icon: Icons.replay,
                    compact: true,
                    onTap: onNextDeal,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

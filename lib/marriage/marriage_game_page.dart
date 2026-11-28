import 'package:material_ui/material_ui.dart';

import 'managers/marriage_game_controller.dart';
import 'screens/marriage_game_screen.dart';

/// Entry-point page for the Nepali Marriage game route.
class MarriageGamePage extends StatefulWidget {
  final int playerCount;
  final String playerName;

  const MarriageGamePage({
    super.key,
    this.playerCount = 4,
    this.playerName = 'You',
  });

  @override
  State<MarriageGamePage> createState() => _MarriageGamePageState();
}

class _MarriageGamePageState extends State<MarriageGamePage> {
  late final MarriageGameController _controller;

  @override
  void initState() {
    super.initState();
    _controller = MarriageGameController(
      playerCount: widget.playerCount,
      humanPlayerName: widget.playerName,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MarriageGameScreen(controller: _controller);
  }
}

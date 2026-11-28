# card_game

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

// 
// Standalone game engine: MARRIAGE (Traditional Nepali ruleset)
// -----------------------------------------------------------------------------
// * Pure Dart (only dart:async + dart:math). NO Flutter imports, so you can
//   unit-test it and plug any UI on top later.
// * Every public action returns an [ActionResult] (ok + message) instead of
//   throwing, so the UI can simply show `result.message` in a SnackBar/toast.
// * Anything the UI must react to is also pushed on [MarriageGame.events].
//
// -----------------------------------------------------------------------------
// RULE DECISIONS
// -----------------------------------------------------------------------------
//   Decks ............ 3            Players .......... 3-5
//   Cards / player ... 21           Deck size ........ 160 cards
//   Showing .......... both         (sequences OR dublees can unlock Maal)
//   Joker system ..... standard     Maal scoring ..... standard
//   Unseen maal ...... murder       Finishing ........ 8 dublee (+ normal melds)
//   Tunnela bonus .... deal         Drawing .......... either (stock or discard)
//
// -----------------------------------------------------------------------------
// ASSUMPTIONS I MADE (the "remaining ambiguities") - ALL ARE EDITABLE in
// [MarriageConfig] below, so change a number there instead of touching logic.
// -----------------------------------------------------------------------------
//  1. 160 cards = 3 x 52 + 4 printed jokers (3 decks would normally have 6,
//     which is 162, so I used 4 to match your 160). Change `printedJokers`.
//  2. TIPLU = the hidden "joker card". One card is taken from the stock after
//     the deal and kept face-down. Its rank+suit is the Tiplu. A player may only
//     SEE it after they have "shown" (see 4). If a printed joker comes up, it is
//     skipped and the next normal card is used.
//  3. STANDARD JOKERS (wild cards that can replace any card in a meld):
//        - printed Jokers
//        - every Tiplu copy (the other 2 copies of the Tiplu face)
//     A Tiplu can ALSO be used as its natural card (needed for a "Marriage").
//     Poplu / Jhiplu / Alter are NOT wild: they are normal cards worth Maal.
//  4. SHOWING (unlocking Maal + seeing the Tiplu). Either:
//        a) 3 PURE melds (no wild used): pure sequences (3+ same suit in a row,
//           Ace low or high) and/or Tunnelas (3 identical cards), OR
//        b) 7 DUBLEES (a dublee = 2 identical cards: same rank AND suit).
//  5. FINISHING (you must be shown, or qualify to show in the same move):
//        After drawing you hold 22 cards. You put 1 face-down (finish card) and
//        the remaining 21 must be EITHER
//        a) fully grouped into melds: sequences (3+), sets (3-4 same rank,
//           different suits) or Tunnelas, wilds allowed, OR
//        b) contain 8 DUBLEES (8 dublee finish; the other 5 cards are free).
//  6. MAAL (standard):  Tiplu 3, Poplu (rank+1, same suit) 2, Jhiplu (rank-1,
//     same suit) 2, Alter (same rank, same colour, other suit) 5, printed
//     Joker 5, "Marriage" (Poplu+Tiplu+Jhiplu together) +10 each.
//  7. TUNNELA BONUS = "deal": only Tunnelas that were in your ORIGINAL 21 dealt
//     cards earn a bonus (3 pts, or 9 pts if it is a Tunnela of the Tiplu).
//     Paid at settlement, only to players who are not murdered.
//     (Switch to TunnelaBonusTiming.atShow to count Tunnelas in the final hand.)
//  8. UNSEEN MAAL = MURDER: a player who never "showed" when someone finishes is
//     murdered: their Maal counts as 0 and they pay the winner an extra
//     `murderPenalty` on top of the normal `finishBonus`.
//  9. SETTLEMENT (zero-sum): every pair of players exchanges the DIFFERENCE of
//     their Maal. Then every loser pays the winner `finishBonus`.
// 10. DRAWING = either: you may take the top of the stock or the top discard.
//     (First turn of a round the discard pile is empty, so you draw stock.)
// 11. Stock runs out -> discard pile (except its top card) is reshuffled.
//
// -----------------------------------------------------------------------------
// UI COMPONENT MAP  (search for "[UI]" in this file for the exact spots)
// -----------------------------------------------------------------------------
//   Player hand ............ horizontal ListView of card widgets (long-press/
//                            drag to reorder; the engine only keeps the cards)
//   Stock pile ............. tappable face-down card  -> game.drawFromStock()
//   Discard pile ........... tappable top card         -> game.drawFromDiscard()
//   Discard action ......... drag a hand card onto the discard pile / "Discard"
//                            button after selecting   -> game.discardCard(id)
//   "Show" button .......... enable when status.canShow -> game.declareShow()
//   "Finish" button ........ enable when finishingDiscards not empty
//                            -> game.declareFinish(cardId)
//   Tiplu slot ............. a face-down card that FLIPS when
//                            game.visibleTipluFor(me) != null
//   Maal highlight ......... glow/badge on cards where game.maalKindFor() != null
//   Turn indicator ......... highlight player where game.currentPlayer
//   Opponent seats ......... name + card count + "Shown" badge (player.hasShown)
//   Toast/SnackBar ......... show ActionResult.message on every failed action
//   Tunnela popup .......... listen to GameEventType.dealTunnela
//   Result dialog .......... when phase == GamePhase.finished -> show game.result
//   Scoreboard ............. players[i].score (cumulative over rounds)
//
// -----------------------------------------------------------------------------
// QUICK START
// -----------------------------------------------------------------------------
//   final game = MarriageGame(playerNames: ['Rishab', 'Sita', 'Ram']);
//   game.events.listen((e) => debugPrint(e.message));   // [UI] setState/notify
//   game.startRound();
//   game.drawFromStock();                   // current player draws
//   game.discardCard(game.currentPlayer.hand.first.id);
// =============================================================================

// =============================================================================
// card_table_ui.dart
// Reusable CARD + TABLE widgets for ALL your card games (Marriage, Rummy, ...).
// -----------------------------------------------------------------------------
// * Contains NO game rules and does NOT import any game engine.
// * A game page converts its own card type into [UiCard] and passes it in.
// * Styling comes from your shared AppTheme (gold / emerald).
//
// WHAT IS IN HERE
//   UiCard ................. plain data for drawing one card
//   CardBadge .............. small coloured tag on a card (e.g. "T" for Tiplu)
//   PlayingCardWidget ...... one card (face up or face down)
//   CardPile ............... stock / discard pile (drag-and-drop target)
//   CardHandView ........... single-row hand: tap-select, drag-reorder, drag-discard
//   SeatView ............... opponent seat (avatar, card count, turn glow, bot indicator)
//   FlipCardSlot ........... slot that flips when a card is revealed (Tiplu)
//   GoldButton ............. gold action button
//   ContextualActionBar .... animated top-center Show/Finish bar
//   CardTableBoard ......... table image background + seat/center/top/bottom layout
// =============================================================================


// =============================================================================
// marriage_game_page.dart
// Gameplay screen for MARRIAGE. Connects marriage_engine.dart (rules) to
// card_table_ui.dart (widgets) on top of your table image.
// -----------------------------------------------------------------------------
// HOW TO OPEN IT
//   Navigator.push(context, MaterialPageRoute(
//     builder: (_) => const MarriageGamePage(playerCount: 4, playerName: 'Rishab')));
//
// DRAG-AND-DROP INTERACTION MODEL (destination-based)
//   Drag hand card → drop on another hand card  → reorder (always allowed)
//   Drag hand card → drop on discard pile       → discard (must-discard phase)
//   Tap stock pile                              → draw from stock
//   Tap discard pile (must-draw phase)          → pick top discard card
//
// CONTEXTUAL ACTIONS (top-center bar)
//   Show   → visible when player can declare Show (after draw)
//   Finish → visible when player can declare Finish (gold-outlined cards)
//
// MAAL DISPLAY TIMING
//   Maal badges are only revealed after the player has discarded a card
//   (not immediately after drawing), matching real Marriage gameplay.
// =============================================================================
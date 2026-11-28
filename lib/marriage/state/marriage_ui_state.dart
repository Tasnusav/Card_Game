/// Pure UI-only state for the Nepali Marriage screen.
///
/// Game rules, hands, turns, Maal, and scores live exclusively in `lib/core`.
class MarriageUiState {
  final List<String> handOrderIds;
  final String? selectedCardId;
  final String? thinkingBotId;
  final String? bannerMessage;
  final bool showModalOpen;
  final bool showDubleeMode;
  final Set<String> modalCardIds;
  final bool isBusy;
  final bool resultDialogShown;

  const MarriageUiState({
    this.handOrderIds = const [],
    this.selectedCardId,
    this.thinkingBotId,
    this.bannerMessage,
    this.showModalOpen = false,
    this.showDubleeMode = false,
    this.modalCardIds = const {},
    this.isBusy = false,
    this.resultDialogShown = false,
  });

  MarriageUiState copyWith({
    List<String>? handOrderIds,
    String? selectedCardId,
    bool clearSelectedCard = false,
    String? thinkingBotId,
    bool clearThinkingBot = false,
    String? bannerMessage,
    bool clearBanner = false,
    bool? showModalOpen,
    bool? showDubleeMode,
    Set<String>? modalCardIds,
    bool? isBusy,
    bool? resultDialogShown,
  }) {
    return MarriageUiState(
      handOrderIds: handOrderIds ?? this.handOrderIds,
      selectedCardId: clearSelectedCard
          ? null
          : (selectedCardId ?? this.selectedCardId),
      thinkingBotId: clearThinkingBot
          ? null
          : (thinkingBotId ?? this.thinkingBotId),
      bannerMessage: clearBanner ? null : (bannerMessage ?? this.bannerMessage),
      showModalOpen: showModalOpen ?? this.showModalOpen,
      showDubleeMode: showDubleeMode ?? this.showDubleeMode,
      modalCardIds: modalCardIds ?? this.modalCardIds,
      isBusy: isBusy ?? this.isBusy,
      resultDialogShown: resultDialogShown ?? this.resultDialogShown,
    );
  }
}

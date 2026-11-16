/// Persistent Story Mode progression for Suroy.
///
/// This state intentionally has no dependency on Dula match/controller state.
/// Encounter/runtime state belongs in [SuroyEncounterState], not here.
class SuroyCampaignState {
  const SuroyCampaignState({
    required this.campaignId,
    required this.currentChapterId,
    required this.currentStoryNodeId,
    this.completedStoryNodeIds = const <String>{},
    this.storyFlags = const <String>{},
    this.unlockedCourtIds = const <String>{},
    this.inventoryItemIds = const <String>{},
    this.consumedCoinIds = const <String>{},
    this.freeSuroyUnlocked = false,
    this.campaignCompleted = false,
    this.epilogueReady = false,
    this.activeCheckpointId,
    this.endgameResult,
  });

  static const int schemaVersion = 1;
  static const String persistenceNamespace = 'pisonet.suroy.campaign.v1';

  final String campaignId;
  final String currentChapterId;
  final String currentStoryNodeId;
  final Set<String> completedStoryNodeIds;
  final Set<String> storyFlags;
  final Set<String> unlockedCourtIds;
  final Set<String> inventoryItemIds;
  final Set<String> consumedCoinIds;
  final bool freeSuroyUnlocked;
  final bool campaignCompleted;
  final bool epilogueReady;
  final String? activeCheckpointId;
  final String? endgameResult;

  bool hasStoryFlag(String flagId) => storyFlags.contains(flagId);

  bool hasInventoryItem(String itemId) => inventoryItemIds.contains(itemId);

  SuroyCampaignState copyWith({
    String? campaignId,
    String? currentChapterId,
    String? currentStoryNodeId,
    Set<String>? completedStoryNodeIds,
    Set<String>? storyFlags,
    Set<String>? unlockedCourtIds,
    Set<String>? inventoryItemIds,
    Set<String>? consumedCoinIds,
    bool? freeSuroyUnlocked,
    bool? campaignCompleted,
    bool? epilogueReady,
    String? activeCheckpointId,
    bool clearActiveCheckpoint = false,
    String? endgameResult,
    bool clearEndgameResult = false,
  }) {
    return SuroyCampaignState(
      campaignId: campaignId ?? this.campaignId,
      currentChapterId: currentChapterId ?? this.currentChapterId,
      currentStoryNodeId: currentStoryNodeId ?? this.currentStoryNodeId,
      completedStoryNodeIds:
          completedStoryNodeIds ?? this.completedStoryNodeIds,
      storyFlags: storyFlags ?? this.storyFlags,
      unlockedCourtIds: unlockedCourtIds ?? this.unlockedCourtIds,
      inventoryItemIds: inventoryItemIds ?? this.inventoryItemIds,
      consumedCoinIds: consumedCoinIds ?? this.consumedCoinIds,
      freeSuroyUnlocked: freeSuroyUnlocked ?? this.freeSuroyUnlocked,
      campaignCompleted: campaignCompleted ?? this.campaignCompleted,
      epilogueReady: epilogueReady ?? this.epilogueReady,
      activeCheckpointId: clearActiveCheckpoint
          ? null
          : (activeCheckpointId ?? this.activeCheckpointId),
      endgameResult:
          clearEndgameResult ? null : (endgameResult ?? this.endgameResult),
    );
  }
}

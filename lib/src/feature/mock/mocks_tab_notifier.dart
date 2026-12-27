import 'package:apptrace_flutter/src/data/di/apptrace_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Events the Mocks tab can emit, mirroring Android's `MocksEvent`.
sealed class MocksEvent {
  const MocksEvent();
}

class ToggleRuleEvent extends MocksEvent {
  final String id;
  const ToggleRuleEvent(this.id);
}

class DeleteRuleEvent extends MocksEvent {
  final String id;
  const DeleteRuleEvent(this.id);
}

/// Routes Mocks tab events to the mock rule controller, mirroring Android's
/// `MocksViewModel.onEvent` which dispatches inspector intents.
class MocksActions {
  final void Function(String id) onToggle;
  final void Function(String id) onDelete;

  const MocksActions({required this.onToggle, required this.onDelete});

  void onEvent(MocksEvent event) {
    switch (event) {
      case ToggleRuleEvent(:final id):
        onToggle(id);
      case DeleteRuleEvent(:final id):
        onDelete(id);
    }
  }
}

final mocksActionsProvider = Provider<MocksActions>((ref) {
  final controller = ref.watch(mockRulesControllerProvider);
  return MocksActions(onToggle: controller.toggle, onDelete: controller.remove);
});

/// UI-only Mocks tab state: multi-select IDs and per-endpoint expansion overrides.
class MocksTabState {
  final Set<String> selectedIds;
  final Map<String, bool> expandedOverrides;
  final bool composerOpen;

  const MocksTabState({
    this.selectedIds = const {},
    this.expandedOverrides = const {},
    this.composerOpen = false,
  });

  bool get isSelecting => selectedIds.isNotEmpty;

  MocksTabState copyWith({
    Set<String>? selectedIds,
    Map<String, bool>? expandedOverrides,
    bool? composerOpen,
  }) {
    return MocksTabState(
      selectedIds: selectedIds ?? this.selectedIds,
      expandedOverrides: expandedOverrides ?? this.expandedOverrides,
      composerOpen: composerOpen ?? this.composerOpen,
    );
  }
}

class MocksTabNotifier extends Notifier<MocksTabState> {
  @override
  MocksTabState build() => const MocksTabState();

  void toggleSelection(String id) {
    final next = {...state.selectedIds};
    if (!next.add(id)) next.remove(id);
    state = state.copyWith(selectedIds: next);
  }

  void selectOnly(String id) {
    state = state.copyWith(selectedIds: {id});
  }

  /// Selects every id in [allIds], or clears the selection when all are already selected.
  void toggleSelectAll(Set<String> allIds) {
    final allSelected =
        allIds.isNotEmpty && state.selectedIds.containsAll(allIds);
    state = state.copyWith(selectedIds: allSelected ? {} : {...allIds});
  }

  void clearSelection() {
    if (state.selectedIds.isEmpty) return;
    state = state.copyWith(selectedIds: {});
  }

  /// Drops selected IDs that no longer exist in [validIds].
  void pruneStale(Set<String> validIds) {
    final pruned = state.selectedIds.intersection(validIds);
    if (pruned.length == state.selectedIds.length) return;
    state = state.copyWith(selectedIds: pruned);
  }

  void setComposerOpen(bool open) {
    if (state.composerOpen == open) return;
    state = state.copyWith(composerOpen: open);
  }

  void setExpanded(String endpointKey, bool expanded) {
    state = state.copyWith(
      expandedOverrides: {...state.expandedOverrides, endpointKey: expanded},
    );
  }
}

final mocksTabProvider = NotifierProvider<MocksTabNotifier, MocksTabState>(
  MocksTabNotifier.new,
);

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:allflow/models/task.dart';

class CaptureDraftState {
  const CaptureDraftState({
    this.drafts = const [],
    this.isProcessing = false,
    this.sourceText,
  });

  final List<Task> drafts;
  final bool isProcessing;
  final String? sourceText;

  CaptureDraftState copyWith({
    List<Task>? drafts,
    bool? isProcessing,
    String? sourceText,
  }) {
    return CaptureDraftState(
      drafts: drafts ?? this.drafts,
      isProcessing: isProcessing ?? this.isProcessing,
      sourceText: sourceText ?? this.sourceText,
    );
  }
}

final captureDraftsProvider =
    NotifierProvider<CaptureDraftsNotifier, CaptureDraftState>(
  CaptureDraftsNotifier.new,
);

class CaptureDraftsNotifier extends Notifier<CaptureDraftState> {
  @override
  CaptureDraftState build() => const CaptureDraftState();

  void setDrafts(List<Task> drafts, {String? sourceText}) {
    state = state.copyWith(
      drafts: drafts,
      sourceText: sourceText,
      isProcessing: false,
    );
  }

  void setProcessing(bool value) {
    state = state.copyWith(isProcessing: value);
  }

  void clearDrafts() {
    state = const CaptureDraftState();
  }

  void removeDraft(int index) {
    final updated = List<Task>.from(state.drafts)..removeAt(index);
    state = state.copyWith(drafts: updated);
  }
}

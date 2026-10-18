part of 'app_diff_task_list_motion.dart';

mixin AppDiffMotionTracking<T, W extends StatefulWidget> on State<W> {
  final diffOutgoing = <String, _DiffOutgoingItem<T>>{};
  final diffInsertedIds = <String>{};
  final diffSettledOutgoingIds = <String>{};
  final diffTimers = <String, Timer>{};
  late Map<String, T> diffPreviousItems;
  bool? diffLastOutgoingNotification;

  AppDiffItemKey<T> get diffItemKey;
  List<T> get diffItems;
  List<T> get diffOutgoingItems;
  bool get diffAnimateInsert;
  bool get diffAnimateRemove;
  Duration? Function(T item)? get diffOutgoingHoldDurationFor;
  ValueChanged<bool>? get diffOnOutgoingChanged;
  ValueChanged<T>? get diffOnOutgoingComplete;

  List<_DiffEntry<T>> _buildEntries() {
    return <_DiffEntry<T>>[
      for (var index = 0; index < diffItems.length; index += 1)
        _DiffEntry.current(
          item: diffItems[index],
          id: diffItemKey(diffItems[index]),
          index: index,
        ),
      for (final outgoing in diffOutgoing.values)
        _DiffEntry.outgoing(
          item: outgoing.item,
          id: outgoing.id,
          index: outgoing.index,
          holdDuration: outgoing.holdDuration,
        ),
    ]..sort((a, b) {
        final byIndex = a.index.compareTo(b.index);
        if (byIndex != 0) return byIndex;
        // The row below shifts up into a removed row's index; keep the
        // outgoing row above it so it collapses in place.
        if (a.isOutgoing == b.isOutgoing) return 0;
        return a.isOutgoing ? -1 : 1;
      });
  }

  Widget _buildMotionItem(
    _DiffEntry<T> entry,
    AppDiffItemBuilder<T> builder,
  ) {
    return Builder(
      builder: (itemContext) => AppTaskListMotionItem(
        key: ValueKey('diff-${entry.id}'),
        animate: entry.isOutgoing
            ? diffAnimateRemove
            : diffAnimateInsert && diffInsertedIds.contains(entry.id),
        visible: !entry.isOutgoing,
        fade: !entry.isOutgoing,
        outgoingHoldDuration: entry.isOutgoing ? entry.holdDuration : null,
        child: builder(itemContext, entry.item),
      ),
    );
  }

  Widget buildDiffSliver(
    AppDiffItemBuilder<T> builder,
    Widget Function(
      int itemCount,
      NullableIndexedWidgetBuilder itemBuilder,
      Object revision,
    ) sliverBuilder,
  ) {
    final entries = _buildEntries();
    return sliverBuilder(
      entries.length,
      (context, index) => _buildMotionItem(entries[index], builder),
      Object.hashAll(
        entries.map((entry) => Object.hash(entry.id, entry.isOutgoing)),
      ),
    );
  }

  Map<String, T> mapItems(List<T> items) {
    return {for (final item in items) diffItemKey(item): item};
  }

  void diffDidUpdateWidget() {
    final previous = diffPreviousItems;
    final current = mapItems(diffItems);
    final requestedOutgoingIds = diffOutgoingItems.map(diffItemKey).toSet();
    diffSettledOutgoingIds
        .removeWhere((id) => !requestedOutgoingIds.contains(id));

    if (!AppMotion.systemReduced(context)) {
      trackRequestedOutgoing(previous, current);
      trackRemoved(previous, current);
      trackInserted(previous, current);
    }

    diffPreviousItems = current;
    notifyOutgoingChanged();
  }

  void diffDispose() {
    for (final timer in diffTimers.values) {
      timer.cancel();
    }
  }

  void trackRemoved(Map<String, T> previous, Map<String, T> current) {
    if (!diffAnimateRemove) return;
    final delay = AppMotion.duration(context, AppMotion.taskStateFade);
    if (delay == Duration.zero) return;

    var index = 0;
    for (final entry in previous.entries) {
      final id = entry.key;
      if (current.containsKey(id) || diffOutgoing.containsKey(id)) {
        index += 1;
        continue;
      }
      addOutgoing(
        id: id,
        item: entry.value,
        index: index,
        holdDuration: diffOutgoingHoldDurationFor?.call(entry.value),
      );
      index += 1;
    }
  }

  void trackRequestedOutgoing(
    Map<String, T> previous,
    Map<String, T> current,
  ) {
    if (!diffAnimateRemove) return;
    final delay = AppMotion.duration(context, AppMotion.taskStateFade);
    if (delay == Duration.zero) return;

    final previousIds = previous.keys.toList(growable: false);
    for (final item in diffOutgoingItems) {
      final id = diffItemKey(item);
      if (current.containsKey(id) ||
          diffOutgoing.containsKey(id) ||
          diffSettledOutgoingIds.contains(id)) {
        continue;
      }
      final index = previousIds.indexOf(id);
      if (index < 0) continue;
      addOutgoing(
        id: id,
        item: previous[id] ?? item,
        index: index,
        holdDuration: diffOutgoingHoldDurationFor?.call(item),
      );
    }
  }

  void addOutgoing({
    required String id,
    required T item,
    required int index,
    Duration? holdDuration,
  }) {
    final delay = AppMotion.duration(context, AppMotion.taskStateFade) +
        (holdDuration ?? Duration.zero);
    if (delay == Duration.zero) return;
    setState(() {
      diffOutgoing[id] = _DiffOutgoingItem(
        id: id,
        item: item,
        index: index,
        holdDuration: holdDuration,
      );
    });
    notifyOutgoingChanged();
    diffTimers[id]?.cancel();
    diffTimers[id] = Timer(delay, () {
      if (!mounted) return;
      setState(() {
        diffOutgoing.remove(id);
        diffTimers.remove(id);
        diffSettledOutgoingIds.add(id);
      });
      diffOnOutgoingComplete?.call(item);
      notifyOutgoingChanged();
    });
  }

  void trackInserted(Map<String, T> previous, Map<String, T> current) {
    if (!diffAnimateInsert) return;
    final delay = AppMotion.duration(context, AppMotion.taskStateFade);
    if (delay == Duration.zero) return;

    for (final id in current.keys) {
      if (previous.containsKey(id)) continue;
      diffInsertedIds.add(id);
      diffTimers[id]?.cancel();
      diffTimers[id] = Timer(delay, () {
        if (!mounted) return;
        setState(() {
          diffInsertedIds.remove(id);
          diffTimers.remove(id);
        });
      });
    }
  }

  void notifyOutgoingChanged() {
    final hasOutgoing = diffOutgoing.isNotEmpty;
    if (diffLastOutgoingNotification == hasOutgoing) return;
    diffLastOutgoingNotification = hasOutgoing;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      diffOnOutgoingChanged?.call(hasOutgoing);
    });
  }
}

import 'dart:async';

import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/shared/widgets/app_task_list_motion_item.dart';
import 'package:flutter/material.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

typedef AppDiffItemKey<T> = String Function(T item);
typedef AppDiffItemBuilder<T> = Widget Function(BuildContext context, T item);

class AppDiffTaskListMotionController<T> {
  _AppDiffTaskListMotionState<T>? _state;

  void removeNow(T item) {
    _state?._trackRemovedItem(item);
  }
}

class AppDiffTaskListMotion<T> extends StatefulWidget {
  const AppDiffTaskListMotion({
    super.key,
    required this.items,
    required this.itemKey,
    required this.builder,
    this.outgoingItems = const [],
    this.animateInsert = true,
    this.animateRemove = true,
    this.onOutgoingChanged,
    this.onOutgoingComplete,
    this.controller,
  });

  final List<T> items;
  final List<T> outgoingItems;
  final AppDiffItemKey<T> itemKey;
  final AppDiffItemBuilder<T> builder;
  final bool animateInsert;
  final bool animateRemove;
  final ValueChanged<bool>? onOutgoingChanged;
  final ValueChanged<T>? onOutgoingComplete;
  final AppDiffTaskListMotionController<T>? controller;

  @override
  State<AppDiffTaskListMotion<T>> createState() =>
      _AppDiffTaskListMotionState<T>();
}

class AppDiffTaskSliverListMotion<T> extends StatefulWidget {
  const AppDiffTaskSliverListMotion({
    super.key,
    required this.items,
    required this.itemKey,
    required this.builder,
    this.outgoingItems = const [],
    this.animateInsert = true,
    this.animateRemove = true,
    this.estimatedExtent,
    this.onOutgoingChanged,
    this.onOutgoingComplete,
  });

  final List<T> items;
  final List<T> outgoingItems;
  final AppDiffItemKey<T> itemKey;
  final AppDiffItemBuilder<T> builder;
  final bool animateInsert;
  final bool animateRemove;
  final double? estimatedExtent;
  final ValueChanged<bool>? onOutgoingChanged;
  final ValueChanged<T>? onOutgoingComplete;

  @override
  State<AppDiffTaskSliverListMotion<T>> createState() =>
      _AppDiffTaskSliverListMotionState<T>();
}

class _AppDiffTaskSliverListMotionState<T>
    extends State<AppDiffTaskSliverListMotion<T>> {
  final _outgoing = <String, _DiffOutgoingItem<T>>{};
  final _insertedIds = <String>{};
  final _settledOutgoingIds = <String>{};
  final _timers = <String, Timer>{};
  late Map<String, T> _previousItems;
  bool? _lastOutgoingNotification;

  @override
  void initState() {
    super.initState();
    _previousItems = _mapItems(widget.items);
  }

  @override
  void didUpdateWidget(covariant AppDiffTaskSliverListMotion<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final previous = _previousItems;
    final current = _mapItems(widget.items);
    final requestedOutgoingIds =
        widget.outgoingItems.map(widget.itemKey).toSet();
    _settledOutgoingIds.removeWhere((id) => !requestedOutgoingIds.contains(id));

    if (!AppMotion.systemReduced(context)) {
      _trackRequestedOutgoing(previous, current);
      _trackRemoved(previous, current);
      _trackInserted(previous, current);
    }

    _previousItems = current;
    _notifyOutgoingChanged();
  }

  @override
  void dispose() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entries = <_DiffEntry<T>>[
      for (var index = 0; index < widget.items.length; index += 1)
        _DiffEntry.current(
          item: widget.items[index],
          id: widget.itemKey(widget.items[index]),
          index: index,
        ),
      for (final outgoing in _outgoing.values)
        _DiffEntry.outgoing(
          item: outgoing.item,
          id: outgoing.id,
          index: outgoing.index,
        ),
    ]..sort((a, b) => a.index.compareTo(b.index));

    return SuperSliverList(
      extentEstimation: widget.estimatedExtent == null
          ? null
          : (_, __) => widget.estimatedExtent!,
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final entry = entries[index];
          return AppTaskListMotionItem(
            key: ValueKey('diff-${entry.id}-${entry.isOutgoing}'),
            animate: entry.isOutgoing
                ? widget.animateRemove
                : widget.animateInsert && _insertedIds.contains(entry.id),
            visible: !entry.isOutgoing,
            fade: !entry.isOutgoing,
            child: widget.builder(context, entry.item),
          );
        },
        childCount: entries.length,
      ),
    );
  }

  Map<String, T> _mapItems(List<T> items) {
    return {
      for (final item in items) widget.itemKey(item): item,
    };
  }

  void _trackRemoved(Map<String, T> previous, Map<String, T> current) {
    if (!widget.animateRemove) return;
    final delay = AppMotion.duration(context, AppMotion.taskStateFade);
    if (delay == Duration.zero) return;

    var index = 0;
    for (final entry in previous.entries) {
      final id = entry.key;
      if (current.containsKey(id) || _outgoing.containsKey(id)) {
        index += 1;
        continue;
      }
      _addOutgoing(id: id, item: entry.value, index: index);
      index += 1;
    }
  }

  void _trackRequestedOutgoing(
    Map<String, T> previous,
    Map<String, T> current,
  ) {
    if (!widget.animateRemove) return;
    final delay = AppMotion.duration(context, AppMotion.taskStateFade);
    if (delay == Duration.zero) return;

    final previousIds = previous.keys.toList(growable: false);
    for (final item in widget.outgoingItems) {
      final id = widget.itemKey(item);
      if (current.containsKey(id) ||
          _outgoing.containsKey(id) ||
          _settledOutgoingIds.contains(id)) {
        continue;
      }
      final index = previousIds.indexOf(id);
      if (index < 0) continue;
      _addOutgoing(
        id: id,
        item: previous[id] ?? item,
        index: index,
      );
    }
  }

  void _addOutgoing({
    required String id,
    required T item,
    required int index,
  }) {
    final delay = AppMotion.duration(context, AppMotion.taskStateFade);
    if (delay == Duration.zero) return;
    setState(() {
      _outgoing[id] = _DiffOutgoingItem(
        id: id,
        item: item,
        index: index,
      );
    });
    _notifyOutgoingChanged();
    _timers[id]?.cancel();
    _timers[id] = Timer(delay, () {
      if (!mounted) return;
      setState(() {
        _outgoing.remove(id);
        _timers.remove(id);
        _settledOutgoingIds.add(id);
      });
      widget.onOutgoingComplete?.call(item);
      _notifyOutgoingChanged();
    });
  }

  void _trackInserted(Map<String, T> previous, Map<String, T> current) {
    if (!widget.animateInsert) return;
    final delay = AppMotion.duration(context, AppMotion.taskStateFade);
    if (delay == Duration.zero) return;

    for (final id in current.keys) {
      if (previous.containsKey(id)) continue;
      _insertedIds.add(id);
      _timers[id]?.cancel();
      _timers[id] = Timer(delay, () {
        if (!mounted) return;
        setState(() {
          _insertedIds.remove(id);
          _timers.remove(id);
        });
      });
    }
  }

  void _notifyOutgoingChanged() {
    final hasOutgoing = _outgoing.isNotEmpty;
    if (_lastOutgoingNotification == hasOutgoing) return;
    _lastOutgoingNotification = hasOutgoing;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onOutgoingChanged?.call(hasOutgoing);
    });
  }
}

class _AppDiffTaskListMotionState<T> extends State<AppDiffTaskListMotion<T>> {
  final _outgoing = <String, _DiffOutgoingItem<T>>{};
  final _insertedIds = <String>{};
  final _settledOutgoingIds = <String>{};
  final _timers = <String, Timer>{};
  late Map<String, T> _previousItems;
  bool? _lastOutgoingNotification;

  @override
  void initState() {
    super.initState();
    widget.controller?._state = this;
    _previousItems = _mapItems(widget.items);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    widget.controller?._state = this;
  }

  @override
  void didUpdateWidget(covariant AppDiffTaskListMotion<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._state = null;
      widget.controller?._state = this;
    }
    final previous = _previousItems;
    final current = _mapItems(widget.items);
    final requestedOutgoingIds =
        widget.outgoingItems.map(widget.itemKey).toSet();
    _settledOutgoingIds.removeWhere((id) => !requestedOutgoingIds.contains(id));

    if (!AppMotion.systemReduced(context)) {
      _trackRequestedOutgoing(previous, current);
      _trackRemoved(previous, current);
      _trackInserted(previous, current);
    }

    _previousItems = current;
    _notifyOutgoingChanged();
  }

  @override
  void dispose() {
    widget.controller?._state = null;
    for (final timer in _timers.values) {
      timer.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entries = <_DiffEntry<T>>[
      for (var index = 0; index < widget.items.length; index += 1)
        _DiffEntry.current(
          item: widget.items[index],
          id: widget.itemKey(widget.items[index]),
          index: index,
        ),
      for (final outgoing in _outgoing.values)
        _DiffEntry.outgoing(
          item: outgoing.item,
          id: outgoing.id,
          index: outgoing.index,
        ),
    ]..sort((a, b) => a.index.compareTo(b.index));

    return Column(
      children: [
        for (final entry in entries)
          AppTaskListMotionItem(
            key: ValueKey('diff-${entry.id}-${entry.isOutgoing}'),
            animate: entry.isOutgoing
                ? widget.animateRemove
                : widget.animateInsert && _insertedIds.contains(entry.id),
            visible: !entry.isOutgoing,
            fade: !entry.isOutgoing,
            child: widget.builder(context, entry.item),
          ),
      ],
    );
  }

  Map<String, T> _mapItems(List<T> items) {
    return {
      for (final item in items) widget.itemKey(item): item,
    };
  }

  void _trackRemoved(Map<String, T> previous, Map<String, T> current) {
    if (!widget.animateRemove) return;
    final delay = AppMotion.duration(context, AppMotion.taskStateFade);
    if (delay == Duration.zero) return;

    var index = 0;
    for (final entry in previous.entries) {
      final id = entry.key;
      if (current.containsKey(id) || _outgoing.containsKey(id)) {
        index += 1;
        continue;
      }
      _addOutgoing(id: id, item: entry.value, index: index);
      index += 1;
    }
  }

  void _trackRequestedOutgoing(
      Map<String, T> previous, Map<String, T> current) {
    if (!widget.animateRemove) return;
    final delay = AppMotion.duration(context, AppMotion.taskStateFade);
    if (delay == Duration.zero) return;

    final previousIds = previous.keys.toList(growable: false);
    for (final item in widget.outgoingItems) {
      final id = widget.itemKey(item);
      if (current.containsKey(id) ||
          _outgoing.containsKey(id) ||
          _settledOutgoingIds.contains(id)) {
        continue;
      }
      final index = previousIds.indexOf(id);
      if (index < 0) continue;
      _addOutgoing(
        id: id,
        item: previous[id] ?? item,
        index: index,
      );
    }
  }

  void _trackRemovedItem(T item) {
    if (!widget.animateRemove || AppMotion.systemReduced(context)) return;
    final id = widget.itemKey(item);
    if (_outgoing.containsKey(id)) return;
    final index =
        widget.items.indexWhere((value) => widget.itemKey(value) == id);
    if (index < 0) return;
    _addOutgoing(id: id, item: item, index: index);
  }

  void _addOutgoing({
    required String id,
    required T item,
    required int index,
  }) {
    final delay = AppMotion.duration(context, AppMotion.taskStateFade);
    if (delay == Duration.zero) return;
    setState(() {
      _outgoing[id] = _DiffOutgoingItem(
        id: id,
        item: item,
        index: index,
      );
    });
    _notifyOutgoingChanged();
    _timers[id]?.cancel();
    _timers[id] = Timer(delay, () {
      if (!mounted) return;
      setState(() {
        _outgoing.remove(id);
        _timers.remove(id);
        _settledOutgoingIds.add(id);
      });
      widget.onOutgoingComplete?.call(item);
      _notifyOutgoingChanged();
    });
  }

  void _trackInserted(Map<String, T> previous, Map<String, T> current) {
    if (!widget.animateInsert) return;
    final delay = AppMotion.duration(context, AppMotion.taskStateFade);
    if (delay == Duration.zero) return;

    for (final id in current.keys) {
      if (previous.containsKey(id)) continue;
      _insertedIds.add(id);
      _timers[id]?.cancel();
      _timers[id] = Timer(delay, () {
        if (!mounted) return;
        setState(() {
          _insertedIds.remove(id);
          _timers.remove(id);
        });
      });
    }
  }

  void _notifyOutgoingChanged() {
    final hasOutgoing = _outgoing.isNotEmpty;
    if (_lastOutgoingNotification == hasOutgoing) return;
    _lastOutgoingNotification = hasOutgoing;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.onOutgoingChanged?.call(hasOutgoing);
    });
  }
}

class _DiffOutgoingItem<T> {
  const _DiffOutgoingItem({
    required this.id,
    required this.item,
    required this.index,
  });

  final String id;
  final T item;
  final int index;
}

class _DiffEntry<T> {
  const _DiffEntry._({
    required this.item,
    required this.id,
    required this.index,
    required this.isOutgoing,
  });

  factory _DiffEntry.current({
    required T item,
    required String id,
    required int index,
  }) {
    return _DiffEntry._(
      item: item,
      id: id,
      index: index,
      isOutgoing: false,
    );
  }

  factory _DiffEntry.outgoing({
    required T item,
    required String id,
    required int index,
  }) {
    return _DiffEntry._(
      item: item,
      id: id,
      index: index,
      isOutgoing: true,
    );
  }

  final T item;
  final String id;
  final int index;
  final bool isOutgoing;
}

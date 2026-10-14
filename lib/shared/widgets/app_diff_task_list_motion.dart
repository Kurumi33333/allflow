import 'dart:async';

import 'package:allflow/core/theme/app_motion.dart';
import 'package:allflow/shared/widgets/app_task_list_motion_item.dart';
import 'package:flutter/material.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

part '_diff_task_list_motion_mixin.dart';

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
    this.outgoingHoldDurationFor,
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
  final Duration? Function(T item)? outgoingHoldDurationFor;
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
    this.outgoingHoldDurationFor,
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
  final Duration? Function(T item)? outgoingHoldDurationFor;
  final double? estimatedExtent;
  final ValueChanged<bool>? onOutgoingChanged;
  final ValueChanged<T>? onOutgoingComplete;

  @override
  State<AppDiffTaskSliverListMotion<T>> createState() =>
      _AppDiffTaskSliverListMotionState<T>();
}

class _AppDiffTaskSliverListMotionState<T>
    extends State<AppDiffTaskSliverListMotion<T>>
    with AppDiffMotionTracking<T, AppDiffTaskSliverListMotion<T>> {
  @override
  AppDiffItemKey<T> get diffItemKey => widget.itemKey;
  @override
  List<T> get diffItems => widget.items;
  @override
  List<T> get diffOutgoingItems => widget.outgoingItems;
  @override
  bool get diffAnimateInsert => widget.animateInsert;
  @override
  bool get diffAnimateRemove => widget.animateRemove;
  @override
  Duration? Function(T item)? get diffOutgoingHoldDurationFor =>
      widget.outgoingHoldDurationFor;
  @override
  ValueChanged<bool>? get diffOnOutgoingChanged => widget.onOutgoingChanged;
  @override
  ValueChanged<T>? get diffOnOutgoingComplete => widget.onOutgoingComplete;

  @override
  void initState() {
    super.initState();
    diffPreviousItems = mapItems(widget.items);
  }

  @override
  void didUpdateWidget(covariant AppDiffTaskSliverListMotion<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    diffDidUpdateWidget();
  }

  @override
  void dispose() {
    diffDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entries = _buildEntries();
    return SuperSliverList(
      extentEstimation: widget.estimatedExtent == null
          ? null
          : (_, __) => widget.estimatedExtent!,
      delegate: SliverChildBuilderDelegate(
        (context, index) => _buildMotionItem(entries[index], widget.builder),
        childCount: entries.length,
      ),
    );
  }
}

class _AppDiffTaskListMotionState<T> extends State<AppDiffTaskListMotion<T>>
    with AppDiffMotionTracking<T, AppDiffTaskListMotion<T>> {
  @override
  AppDiffItemKey<T> get diffItemKey => widget.itemKey;
  @override
  List<T> get diffItems => widget.items;
  @override
  List<T> get diffOutgoingItems => widget.outgoingItems;
  @override
  bool get diffAnimateInsert => widget.animateInsert;
  @override
  bool get diffAnimateRemove => widget.animateRemove;
  @override
  Duration? Function(T item)? get diffOutgoingHoldDurationFor =>
      widget.outgoingHoldDurationFor;
  @override
  ValueChanged<bool>? get diffOnOutgoingChanged => widget.onOutgoingChanged;
  @override
  ValueChanged<T>? get diffOnOutgoingComplete => widget.onOutgoingComplete;

  @override
  void initState() {
    super.initState();
    widget.controller?._state = this;
    diffPreviousItems = mapItems(widget.items);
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
    diffDidUpdateWidget();
  }

  @override
  void dispose() {
    widget.controller?._state = null;
    diffDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entries = _buildEntries();
    return Column(
      children: [
        for (final entry in entries) _buildMotionItem(entry, widget.builder),
      ],
    );
  }

  void _trackRemovedItem(T item) {
    if (!widget.animateRemove || AppMotion.systemReduced(context)) return;
    final id = widget.itemKey(item);
    if (diffOutgoing.containsKey(id)) return;
    final index =
        widget.items.indexWhere((value) => widget.itemKey(value) == id);
    if (index < 0) return;
    addOutgoing(id: id, item: item, index: index);
  }
}

class _DiffOutgoingItem<T> {
  const _DiffOutgoingItem({
    required this.id,
    required this.item,
    required this.index,
    this.holdDuration,
  });

  final String id;
  final T item;
  final int index;
  final Duration? holdDuration;
}

class _DiffEntry<T> {
  const _DiffEntry._({
    required this.item,
    required this.id,
    required this.index,
    required this.isOutgoing,
    this.holdDuration,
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
    Duration? holdDuration,
  }) {
    return _DiffEntry._(
      item: item,
      id: id,
      index: index,
      isOutgoing: true,
      holdDuration: holdDuration,
    );
  }

  final T item;
  final String id;
  final int index;
  final bool isOutgoing;
  final Duration? holdDuration;
}

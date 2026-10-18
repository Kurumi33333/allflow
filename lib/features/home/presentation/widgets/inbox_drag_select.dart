import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

class _InboxRowId {
  const _InboxRowId(this.taskId);

  final String taskId;
}

/// Tags a row so a drag-select gesture can tell which task is under the finger.
class InboxSelectionRowMarker extends StatelessWidget {
  const InboxSelectionRowMarker({
    super.key,
    required this.taskId,
    required this.child,
  });

  final String taskId;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MetaData(
      metaData: _InboxRowId(taskId),
      behavior: HitTestBehavior.translucent,
      child: child,
    );
  }
}

/// Task id of the marked row at [globalPosition], or null when none is there.
String? inboxTaskIdAt(BuildContext context, Offset globalPosition) {
  final result = HitTestResult();
  WidgetsBinding.instance.hitTestInView(
    result,
    globalPosition,
    View.of(context).viewId,
  );
  for (final entry in result.path) {
    final target = entry.target;
    if (target is RenderMetaData && target.metaData is _InboxRowId) {
      return (target.metaData as _InboxRowId).taskId;
    }
  }
  return null;
}

/// Callbacks of the iOS-style slide-to-select gesture, shared with the rows.
class InboxDragSelectScope extends InheritedWidget {
  const InboxDragSelectScope({
    super.key,
    required this.onStart,
    required this.onUpdate,
    required this.onEnd,
    required super.child,
  });

  final void Function(String taskId, Offset globalPosition) onStart;
  final ValueChanged<Offset> onUpdate;
  final VoidCallback onEnd;

  static InboxDragSelectScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<InboxDragSelectScope>();

  @override
  bool updateShouldNotify(InboxDragSelectScope oldWidget) => false;
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:uuid/uuid.dart';

final sharedCaptureQueueProvider = StateNotifierProvider<
    SharedCaptureQueueNotifier, List<SharedCapturePayload>>((ref) {
  return SharedCaptureQueueNotifier();
});

class SharedCapturePayload {
  SharedCapturePayload({
    required this.id,
    required this.text,
    required this.imagePaths,
  });

  factory SharedCapturePayload.fromMedia(List<SharedMediaFile> media) {
    final texts = <String>[];
    final imagePaths = <String>[];
    for (final item in media) {
      switch (item.type) {
        case SharedMediaType.image:
          final path = item.path.trim();
          if (path.isNotEmpty) imagePaths.add(path);
          _addText(texts, item.message);
          break;
        case SharedMediaType.text:
        case SharedMediaType.url:
          _addText(texts, item.path);
          _addText(texts, item.message);
          break;
        case SharedMediaType.video:
        case SharedMediaType.file:
          break;
      }
    }
    return SharedCapturePayload(
      id: const Uuid().v4(),
      text: texts.isEmpty ? null : texts.join('\n'),
      imagePaths: List.unmodifiable(imagePaths),
    );
  }

  final String id;
  final String? text;
  final List<String> imagePaths;

  bool get isEmpty =>
      (text == null || text!.trim().isEmpty) && imagePaths.isEmpty;

  static void _addText(List<String> texts, String? value) {
    final text = value?.trim();
    if (text != null && text.isNotEmpty && !texts.contains(text)) {
      texts.add(text);
    }
  }
}

class SharedCaptureQueueNotifier
    extends StateNotifier<List<SharedCapturePayload>> {
  SharedCaptureQueueNotifier() : super(const []);

  void enqueue(SharedCapturePayload payload) {
    if (payload.isEmpty) return;
    state = [...state, payload];
  }

  SharedCapturePayload? takeNext() {
    if (state.isEmpty) return null;
    final next = state.first;
    state = state.skip(1).toList(growable: false);
    return next;
  }
}

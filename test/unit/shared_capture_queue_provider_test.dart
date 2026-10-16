import 'package:allflow/features/capture/presentation/providers/shared_capture_queue_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

void main() {
  test('normalizes shared text, URL, image, and image caption', () {
    final payload = SharedCapturePayload.fromMedia([
      SharedMediaFile(path: '  明天下午交报告  ', type: SharedMediaType.text),
      SharedMediaFile(
          path: 'https://example.com/task', type: SharedMediaType.url),
      SharedMediaFile(
        path: '/cache/schedule.jpg',
        type: SharedMediaType.image,
        message: '  周五小组讨论  ',
      ),
    ]);

    expect(payload.text, '明天下午交报告\nhttps://example.com/task\n周五小组讨论');
    expect(payload.imagePaths, ['/cache/schedule.jpg']);
    expect(payload.isEmpty, isFalse);
  });

  test('queues accepted shares in order and ignores unsupported files', () {
    final queue = SharedCaptureQueueNotifier();
    final unsupported = SharedCapturePayload.fromMedia([
      SharedMediaFile(path: '/cache/video.mp4', type: SharedMediaType.video),
      SharedMediaFile(path: '/cache/document.pdf', type: SharedMediaType.file),
    ]);
    final first = SharedCapturePayload.fromMedia([
      SharedMediaFile(path: 'first', type: SharedMediaType.text),
    ]);
    final second = SharedCapturePayload.fromMedia([
      SharedMediaFile(path: 'second', type: SharedMediaType.text),
    ]);

    queue.enqueue(unsupported);
    queue.enqueue(first);
    queue.enqueue(second);

    expect(queue.takeNext()?.id, first.id);
    expect(queue.takeNext()?.id, second.id);
    expect(queue.takeNext(), isNull);
  });
}

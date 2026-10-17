import 'dart:async';
import 'dart:io';

import 'package:allflow/core/logging/app_log.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

abstract interface class CaptureSpeechService {
  Future<bool> initialize();

  Future<bool> startListening({
    required ValueChanged<String> onResult,
    ValueChanged<String>? onPartial,
    ValueChanged<bool>? onListeningChanged,
    ValueChanged<String>? onError,
  });

  Future<void> stopListening();

  Future<void> cancelListening();

  bool get isListening;
}

class SpeechService implements CaptureSpeechService {
  SpeechService._();
  static final SpeechService instance = SpeechService._();

  static const int _sampleRate = 16000;
  static const String _modelAssetDirectory =
      'assets/speech/zipformer-small-ctc-zh-int8-2025-04-01/'
      'sherpa-onnx-streaming-zipformer-small-ctc-zh-int8-2025-04-01';
  static const Map<String, int> _modelAssetSizes = {
    'model.int8.onnx': 26342340,
    'tokens.txt': 13366,
  };

  final AudioRecorder _recorder = AudioRecorder();
  sherpa.OnlineRecognizer? _recognizer;
  sherpa.OnlineStream? _stream;
  StreamSubscription<Uint8List>? _audioSubscription;
  Future<bool>? _initializeFuture;
  Future<void>? _stopFuture;
  ValueChanged<String>? _onResult;
  ValueChanged<String>? _onPartial;
  ValueChanged<bool>? _onListeningChanged;
  ValueChanged<String>? _onError;
  String _lastPartialText = '';
  bool _isListening = false;

  @override
  Future<bool> initialize() async {
    if (_recognizer != null) return true;
    final pendingInitialization = _initializeFuture;
    if (pendingInitialization != null) return pendingInitialization;

    late final Future<bool> initialization;
    initialization = _loadRecognizer().whenComplete(() {
      if (identical(_initializeFuture, initialization)) {
        _initializeFuture = null;
      }
    });
    _initializeFuture = initialization;
    return initialization;
  }

  Future<bool> _loadRecognizer() async {
    _log('initialize local sherpa-onnx model');
    try {
      await sherpa.initBindingsAsync();
      final modelPath = await _copyModelAsset('model.int8.onnx');
      final tokensPath = await _copyModelAsset('tokens.txt');
      _recognizer = sherpa.OnlineRecognizer(
        sherpa.OnlineRecognizerConfig(
          model: sherpa.OnlineModelConfig(
            zipformer2Ctc:
                sherpa.OnlineZipformer2CtcModelConfig(model: modelPath),
            tokens: tokensPath,
            numThreads: 1,
            provider: 'cpu',
            debug: false,
          ),
        ),
      );
      _log('local sherpa-onnx model ready');
      return true;
    } catch (error, stackTrace) {
      _log('local sherpa-onnx initialization failed: $error\n$stackTrace');
      return false;
    }
  }

  Future<String> _copyModelAsset(String fileName) async {
    final assetPath = '$_modelAssetDirectory/$fileName';
    final expectedSize = _modelAssetSizes[fileName];
    if (expectedSize == null) {
      throw ArgumentError.value(fileName, 'fileName', 'Unknown model asset');
    }
    final supportDirectory = await getApplicationSupportDirectory();
    final target = File(p.join(
      supportDirectory.path,
      'allflow',
      'speech',
      'zipformer-small-ctc-zh-int8-2025-04-01',
      fileName,
    ));
    if (await target.exists() && await target.length() == expectedSize) {
      return target.path;
    }

    final data = await rootBundle.load(assetPath);
    if (data.lengthInBytes != expectedSize) {
      throw StateError('Unexpected size for sherpa-onnx asset: $fileName');
    }
    await target.parent.create(recursive: true);
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    await target.writeAsBytes(bytes, flush: true);
    return target.path;
  }

  @override
  Future<bool> startListening({
    required ValueChanged<String> onResult,
    ValueChanged<String>? onPartial,
    ValueChanged<bool>? onListeningChanged,
    ValueChanged<String>? onError,
  }) async {
    _onResult = onResult;
    _onPartial = onPartial;
    _onListeningChanged = onListeningChanged;
    _onError = onError;
    if (_isListening) return true;

    final pendingStop = _stopFuture;
    if (pendingStop != null) await pendingStop;
    if (_recognizer == null && !await initialize()) {
      _log('start blocked because local model initialization failed');
      return false;
    }

    try {
      if (!await _recorder.hasPermission()) {
        _log('start blocked because microphone permission is unavailable');
        return false;
      }

      final recognizer = _recognizer!;
      final stream = recognizer.createStream();
      _stream = stream;
      final audioStream = await _recorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: _sampleRate,
          numChannels: 1,
        ),
      );
      _isListening = true;
      _audioSubscription = audioStream.listen(
        _processAudioChunk,
        onError: _handleAudioError,
        onDone: _handleAudioDone,
        cancelOnError: true,
      );
      _log('microphone stream started at ${_sampleRate}Hz');
      _notifyListeningChanged(true);
      return true;
    } catch (error, stackTrace) {
      _log('microphone stream failed to start: $error\n$stackTrace');
      _isListening = false;
      _stream?.free();
      _stream = null;
      try {
        await _recorder.stop();
      } catch (stopError) {
        _log('recorder cleanup after startup failure failed: $stopError');
      }
      return false;
    }
  }

  void _processAudioChunk(Uint8List bytes) {
    final recognizer = _recognizer;
    final stream = _stream;
    if (!_isListening || recognizer == null || stream == null) return;

    try {
      final samples = _pcm16ToFloat32(bytes);
      if (samples.isEmpty) return;
      stream.acceptWaveform(samples: samples, sampleRate: _sampleRate);
      while (recognizer.isReady(stream)) {
        recognizer.decode(stream);
      }

      final text = recognizer.getResult(stream).text.trim();
      if (text.isNotEmpty && text != _lastPartialText) {
        _lastPartialText = text;
        _onPartial?.call(text);
      }
      if (!recognizer.isEndpoint(stream)) return;

      _log('recognition endpoint received ${text.length} characters');
      if (text.isEmpty) {
        _onError?.call('error_no_match');
      } else {
        _onResult?.call(text);
      }
      recognizer.reset(stream);
      _lastPartialText = '';
    } catch (error, stackTrace) {
      _log('local speech decoding failed: $error\n$stackTrace');
      _onError?.call('recognition_failed');
      AppLog.fireAndReport(
        _endListening(),
        module: 'speech',
        operation: 'end listening',
      );
    }
  }

  Float32List _pcm16ToFloat32(Uint8List bytes) {
    final sampleCount = bytes.lengthInBytes ~/ 2;
    final samples = Float32List(sampleCount);
    final data = ByteData.sublistView(bytes);
    for (var i = 0; i < sampleCount; i++) {
      samples[i] = data.getInt16(i * 2, Endian.little) / 32768.0;
    }
    return samples;
  }

  void _handleAudioError(Object error, StackTrace stackTrace) {
    if (!_isListening) return;
    _log('microphone stream error: $error\n$stackTrace');
    _onError?.call('audio_stream_failed');
    AppLog.fireAndReport(
      _endListening(),
      module: 'speech',
      operation: 'end listening',
    );
  }

  void _handleAudioDone() {
    if (!_isListening) return;
    _log('microphone stream ended unexpectedly');
    _onError?.call('audio_stream_ended');
    AppLog.fireAndReport(
      _endListening(),
      module: 'speech',
      operation: 'end listening',
    );
  }

  @override
  Future<void> stopListening() => _endListening();

  @override
  Future<void> cancelListening() => _endListening();

  Future<void> _endListening() {
    final pendingStop = _stopFuture;
    if (pendingStop != null) return pendingStop;
    if (!_isListening && _audioSubscription == null && _stream == null) {
      _notifyListeningChanged(false);
      return Future<void>.value();
    }

    late final Future<void> stopping;
    stopping = _releaseAudioSession().whenComplete(() {
      if (identical(_stopFuture, stopping)) _stopFuture = null;
    });
    _stopFuture = stopping;
    return stopping;
  }

  Future<void> _releaseAudioSession() async {
    _isListening = false;
    final subscription = _audioSubscription;
    _audioSubscription = null;
    try {
      await subscription?.cancel();
      await _recorder.stop();
    } catch (error, stackTrace) {
      _log('microphone stream cleanup failed: $error\n$stackTrace');
    } finally {
      _stream?.free();
      _stream = null;
      _lastPartialText = '';
      _notifyListeningChanged(false);
    }
  }

  @override
  bool get isListening => _isListening;

  void _notifyListeningChanged(bool listening) {
    _onListeningChanged?.call(listening);
  }

  String _platformLabel() => kIsWeb ? 'web' : defaultTargetPlatform.name;

  void _log(String message) {
    AppLog.info('speech', 'platform=${_platformLabel()} $message');
  }
}

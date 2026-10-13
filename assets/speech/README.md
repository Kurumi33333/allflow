# Offline Chinese speech model

This app bundles `sherpa-onnx-streaming-zipformer-small-ctc-zh-int8-2025-04-01` for local streaming speech recognition.

- Model release: [sherpa-onnx model archive](https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/sherpa-onnx-streaming-zipformer-small-ctc-zh-int8-2025-04-01.tar.bz2)
- Model details: [Zipformer CTC models](https://k2-fsa.github.io/sherpa/onnx/pretrained_models/online-ctc/zipformer-ctc-models.html)
- Original model card and license metadata: [Hugging Face](https://huggingface.co/csukuangfj/icefall-streaming-zipformer-small-ctc-zh-2025-04-01)
- License: Apache-2.0, as listed by the original model card.

The bundled runtime files are `model.int8.onnx`, `tokens.txt`, and `bbpe.model`. Test audio from the upstream archive is not included.

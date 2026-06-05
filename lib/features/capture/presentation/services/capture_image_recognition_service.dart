import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

abstract interface class CaptureImagePicker {
  bool supportsCamera();

  bool supportsGallery();

  Future<String?> pickFromCamera();

  Future<String?> pickFromGallery();
}

abstract interface class CaptureImageRecognitionService {
  Future<String> recognizeText(String imagePath);
}

abstract interface class CaptureGalleryFilePicker {
  Future<String?> pickImageFile();
}

class FilePickerCaptureGalleryFilePicker implements CaptureGalleryFilePicker {
  const FilePickerCaptureGalleryFilePicker();

  @override
  Future<String?> pickImageFile() async {
    final result = await FilePicker.pickFiles(type: FileType.image);
    return result?.files.firstOrNull?.path;
  }
}

class ImagePickerCaptureImagePicker implements CaptureImagePicker {
  ImagePickerCaptureImagePicker({
    ImagePicker? imagePicker,
    CaptureGalleryFilePicker? galleryFilePicker,
  })  : _imagePicker = imagePicker ?? ImagePicker(),
        _galleryFilePicker =
            galleryFilePicker ?? const FilePickerCaptureGalleryFilePicker();

  final ImagePicker _imagePicker;
  final CaptureGalleryFilePicker _galleryFilePicker;

  @override
  bool supportsCamera() => _imagePicker.supportsImageSource(ImageSource.camera);

  @override
  bool supportsGallery() =>
      _imagePicker.supportsImageSource(ImageSource.gallery);

  @override
  Future<String?> pickFromCamera() => _pick(ImageSource.camera);

  @override
  Future<String?> pickFromGallery() async {
    try {
      return await _pick(ImageSource.gallery);
    } on MissingPluginException {
      rethrow;
    } on PlatformException catch (error, stackTrace) {
      debugPrint(
        'Image picker gallery failed; falling back to file picker: '
        '${error.code} ${error.message}',
      );
      return _pickGalleryFileFallback(error, stackTrace);
    }
  }

  Future<String?> _pickGalleryFileFallback(
    Object primaryError,
    StackTrace primaryStackTrace,
  ) async {
    try {
      return await _galleryFilePicker.pickImageFile();
    } catch (fallbackError, fallbackStackTrace) {
      debugPrint(
        'File picker gallery fallback failed after image picker failure: '
        '$fallbackError\n$fallbackStackTrace\n'
        'Primary error: $primaryError\n$primaryStackTrace',
      );
      Error.throwWithStackTrace(primaryError, primaryStackTrace);
    }
  }

  Future<String?> _pick(ImageSource source) async {
    final image = await _imagePicker.pickImage(source: source);
    return image?.path;
  }
}

class MlKitCaptureImageRecognitionService
    implements CaptureImageRecognitionService {
  const MlKitCaptureImageRecognitionService();

  @override
  Future<String> recognizeText(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    final recognizer = TextRecognizer(script: TextRecognitionScript.chinese);
    try {
      final result = await recognizer.processImage(inputImage);
      return result.text.trim();
    } finally {
      await recognizer.close();
    }
  }
}

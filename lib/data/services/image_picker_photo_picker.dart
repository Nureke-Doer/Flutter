import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';

import '../../domain/repositories/photo_repository.dart';

/// Камера и галерея через image_picker. Фото сразу уменьшается
/// и сжимается, чтобы фотодневник не занимал много места.
class ImagePickerPhotoPicker implements PhotoPicker {
  ImagePickerPhotoPicker([ImagePicker? picker])
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<Uint8List?> pick({required bool fromCamera}) async {
    final file = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 70,
    );
    return file?.readAsBytes();
  }
}

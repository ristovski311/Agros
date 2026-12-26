import 'dart:typed_data';

class PostDraft {
  String title;
  String? description;
  Uint8List? imageBytes;
  String? imageExtension;

  PostDraft({
    required this.title,
    this.description,
    this.imageBytes,
    this.imageExtension,
  });

  bool get hasImage => imageBytes != null && imageExtension != null;
}

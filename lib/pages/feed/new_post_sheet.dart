import 'dart:typed_data';

import 'package:agros/classes/models/post_draft.dart';
import 'package:agros/main.dart';
import 'package:agros/pages/feed/controller.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oktoast/oktoast.dart';

class NewPostSheet extends StatefulWidget {
  final FeedController controller;

  const NewPostSheet({super.key, required this.controller});

  @override
  State<NewPostSheet> createState() => _NewPostSheetState();
}

class _NewPostSheetState extends State<NewPostSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  Uint8List? _imageBytes;
  String? _imageExtension;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      setState(() {
        _imageBytes = bytes;
        _imageExtension = file.name.contains('.')
            ? file.name.split('.').last.toLowerCase()
            : 'jpg';
      });
    } catch (e) {
      debugPrint('$e');
      showToast('Could not open the gallery'.tr);
    }
  }

  void _removeImage() => setState(() {
    _imageBytes = null;
    _imageExtension = null;
  });

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      PostDraft(
        title: _titleController.text,
        description: _descriptionController.text,
        imageBytes: _imageBytes,
        imageExtension: _imageExtension,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('New post'.tr, style: text.headlineSmall),
              const SizedBox(height: 4),
              Text('Share news from your farm'.tr, style: text.bodyMedium),
              const SizedBox(height: 24),
              TextFormField(
                controller: _titleController,
                validator: widget.controller.validateTitle,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                maxLength: 200,
                decoration: InputDecoration(
                  labelText: 'Title'.tr,
                  counterText: '',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                validator: widget.controller.validateDescription,
                textCapitalization: TextCapitalization.sentences,
                minLines: 3,
                maxLines: 8,
                decoration: InputDecoration(
                  labelText: 'What would you like to share?'.tr,
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),
              if (_imageBytes == null)
                OutlinedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: Text('Add photo'.tr),
                )
              else
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Stack(
                    children: [
                      AspectRatio(
                        aspectRatio: 4 / 3,
                        child: Image.memory(_imageBytes!, fit: BoxFit.cover),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: IconButton.filled(
                          tooltip: 'Remove photo'.tr,
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black.withValues(
                              alpha: 0.5,
                            ),
                            foregroundColor: colorScheme.surface,
                          ),
                          onPressed: _removeImage,
                          icon: const Icon(Icons.close),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              FilledButton(onPressed: _submit, child: Text('Publish'.tr)),
            ],
          ),
        ),
      ),
    );
  }
}

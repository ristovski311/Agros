import 'package:agros/classes/database/database.dart';
import 'package:agros/classes/models/country.dart';
import 'package:agros/classes/models/profile.dart';
import 'package:agros/classes/models/tag.dart';
import 'package:agros/main.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

enum PictureAction { choose, remove }

class ProfileController extends ChangeNotifier {
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();

  String? selectedCountry;
  Set<int> selectedTagIDs = {};
  bool isSaving = false;

  ProfileController() {
    currentUser.addListener(notifyListeners);
  }

  Profile get profile => currentUser.profile;

  List<Tag> get tags => currentUser.tags;

  List<Tag> get availableTags => currentUser.availableTags;

  bool get isLoadingTags => currentUser.isLoadingTags;

  String? get pictureURL => currentUser.pictureURL;

  bool get isLoadingPictureURL => currentUser.isLoadingPictureURL;

  bool get isUploadingPicture => currentUser.isUploadingPicture;

  bool get hasPicture => currentUser.hasPicture;

  String? get pictureCacheKey {
    final path = profile.imagePath;
    return path == null ? null : Database().profilePictureCacheKey(path);
  }

  Country? get country => Country.fromCode(profile.country);

  Country? get selectedCountryData => Country.fromCode(selectedCountry);

  Future<void> init() => currentUser.load();

  void startEditing() {
    firstNameController.text = profile.firstName ?? '';
    lastNameController.text = profile.lastName ?? '';
    selectedCountry = profile.country;
    selectedTagIDs = tags.map((t) => t.id).whereType<int>().toSet();
    if (availableTags.isEmpty) currentUser.reloadTags();
    notifyListeners();
  }

  void selectCountry(String? code) {
    selectedCountry = code;
    notifyListeners();
  }

  bool isTagSelected(Tag tag) => selectedTagIDs.contains(tag.id);

  void toggleTag(Tag tag) {
    final id = tag.id;
    if (id == null) return;
    if (!selectedTagIDs.remove(id)) selectedTagIDs.add(id);
    notifyListeners();
  }

  String? validateName(String? v) {
    if ((v?.trim().length ?? 0) > 100) return 'Too long'.tr;
    return null;
  }

  Future<bool> saveProfile() async {
    String? clean(String text) => text.trim().isEmpty ? null : text.trim();
    final updated = Profile(
      id: profile.id,
      username: profile.username,
      firstName: clean(firstNameController.text),
      lastName: clean(lastNameController.text),
      country: selectedCountry,
      imagePath: profile.imagePath,
    );
    isSaving = true;
    notifyListeners();
    final profileSaved = await currentUser.updateProfile(updated);
    final tagsSaved = await currentUser.updateTags(selectedTagIDs);
    isSaving = false;
    notifyListeners();
    return profileSaved && tagsSaved;
  }

  Future<bool?> pickAndUploadPicture() async {
    final XFile? file;
    try {
      file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
    } catch (e) {
      debugPrint('$e');
      return false;
    }
    if (file == null) return null;
    final extension = file.name.contains('.')
        ? file.name.split('.').last.toLowerCase()
        : 'jpg';
    return currentUser.uploadPicture(await file.readAsBytes(), extension);
  }

  Future<bool> removePicture() => currentUser.removePicture();

  @override
  void dispose() {
    currentUser.removeListener(notifyListeners);
    firstNameController.dispose();
    lastNameController.dispose();
    super.dispose();
  }
}

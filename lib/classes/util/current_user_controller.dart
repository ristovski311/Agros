import 'package:agros/classes/database/database.dart';
import 'package:agros/classes/models/profile.dart';
import 'package:agros/classes/models/tag.dart';
import 'package:flutter/foundation.dart';

class CurrentUserController extends ChangeNotifier {
  final Profile profile;

  List<Tag> tags = [];
  List<Tag> availableTags = [];
  bool isLoadingTags = false;
  bool _tagsLoaded = false;

  String? pictureURL;
  bool isLoadingPictureURL = false;
  bool isUploadingPicture = false;
  String? _pictureURLPath;

  CurrentUserController({required this.profile});

  String get id => profile.id!;

  bool get hasPicture => profile.imagePath?.isNotEmpty ?? false;

  Future<void> load() async {
    await Future.wait([if (!_tagsLoaded) reloadTags(), _loadPictureURL()]);
  }

  Future<void> reloadTags({bool notify = true}) async {
    if (isLoadingTags) return;
    isLoadingTags = true;
    if (notify) notifyListeners();
    try {
      final results = await Future.wait([
        Database().fetchTagsForUserID(id),
        Database().fetchTags(),
      ]);
      tags = results[0];
      availableTags = results[1];
      _tagsLoaded = true;
    } catch (e) {
      debugPrint('$e');
    }
    isLoadingTags = false;
    if (notify) notifyListeners();
  }

  Future<void> _loadPictureURL() async {
    final path = profile.imagePath;
    if (path == _pictureURLPath) return;
    _pictureURLPath = path;
    if (path == null || path.isEmpty) {
      pictureURL = null;
      isLoadingPictureURL = false;
      notifyListeners();
      return;
    }
    isLoadingPictureURL = true;
    notifyListeners();
    try {
      final url = await Database().fetchProfilePictureURL(path);
      if (_pictureURLPath == path) pictureURL = url;
    } catch (e) {
      debugPrint('$e');
      if (_pictureURLPath == path) pictureURL = null;
    }
    if (_pictureURLPath == path) isLoadingPictureURL = false;
    notifyListeners();
  }

  Future<bool> updateProfile(Profile updated) async {
    try {
      await Database().updateProfile(updated);
      profile.updateFrom(updated);
      notifyListeners();
      _loadPictureURL();
      return true;
    } catch (e) {
      debugPrint('$e');
      return false;
    }
  }

  Future<bool> updateTags(Set<int> tagIDs) async {
    final currentIDs = tags.map((t) => t.id).whereType<int>().toSet();
    if (setEquals(currentIDs, tagIDs)) return true;
    try {
      await Database().updateTagsForUserID(id, tagIDs);
      tags = availableTags.where((t) => tagIDs.contains(t.id)).toList();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('$e');
      return false;
    }
  }

  Future<bool> uploadPicture(Uint8List bytes, String extension) async {
    isUploadingPicture = true;
    notifyListeners();
    final oldPath = profile.imagePath;
    try {
      final path = await Database().uploadProfilePicture(
        userID: id,
        bytes: bytes,
        extension: extension,
      );
      final saved = await updateProfile(_copyWithImagePath(path));
      if (saved && oldPath != null) await _deleteQuietly(oldPath);
      return saved;
    } catch (e) {
      debugPrint('$e');
      return false;
    } finally {
      isUploadingPicture = false;
      notifyListeners();
    }
  }

  Future<bool> removePicture() async {
    final oldPath = profile.imagePath;
    if (oldPath == null) return true;
    isUploadingPicture = true;
    notifyListeners();
    try {
      final saved = await updateProfile(_copyWithImagePath(null));
      if (saved) await _deleteQuietly(oldPath);
      return saved;
    } finally {
      isUploadingPicture = false;
      notifyListeners();
    }
  }

  Profile _copyWithImagePath(String? path) => Profile(
    id: profile.id,
    username: profile.username,
    firstName: profile.firstName,
    lastName: profile.lastName,
    country: profile.country,
    imagePath: path,
  );

  Future<void> _deleteQuietly(String path) async {
    try {
      await Database().deleteProfilePicture(path);
    } catch (e) {
      debugPrint('$e');
    }
  }
}

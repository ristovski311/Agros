import 'package:agros/classes/database/database.dart';
import 'package:agros/classes/models/post.dart';
import 'package:agros/classes/models/post_draft.dart';
import 'package:agros/classes/models/profile.dart';
import 'package:agros/main.dart';
import 'package:material_ui/material_ui.dart';

class FeedController extends ChangeNotifier {
  static const pageSize = 20;

  final posts = <Post>[];
  final _avatarURLs = <String, String>{};
  final _imageURLs = <String, String>{};

  bool isLoading = false;
  bool isLoadingMore = false;
  bool isPosting = false;
  bool hasMore = true;
  bool loadFailed = false;

  Future<void> init() => refresh();

  Future<void> refresh() async {
    isLoading = true;
    loadFailed = false;
    notifyListeners();
    try {
      final page = await Database().fetchPosts(limit: pageSize);
      await _resolveURLs(page);
      posts
        ..clear()
        ..addAll(page);
      hasMore = page.length == pageSize;
    } catch (e) {
      debugPrint('$e');
      loadFailed = true;
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> loadMore() async {
    if (isLoading || isLoadingMore || !hasMore || loadFailed) return;
    isLoadingMore = true;
    notifyListeners();
    try {
      final page = await Database().fetchPosts(
        offset: posts.length,
        limit: pageSize,
      );
      await _resolveURLs(page);
      final known = posts.map((p) => p.id).toSet();
      posts.addAll(page.where((p) => !known.contains(p.id)));
      hasMore = page.length == pageSize;
    } catch (e) {
      debugPrint('$e');
    }
    isLoadingMore = false;
    notifyListeners();
  }

  Future<void> _resolveURLs(List<Post> page) async {
    final results = await Future.wait([
      Database().fetchProfilePictureURLs(
        page.map((p) => p.author?.imagePath).whereType<String>(),
      ),
      Database().fetchPostImageURLs(
        page.map((p) => p.imagePath).whereType<String>(),
      ),
    ]);
    _avatarURLs.addAll(results[0]);
    _imageURLs.addAll(results[1]);
  }

  String? avatarURLFor(Profile? author) {
    final path = author?.imagePath;
    return path == null ? null : _avatarURLs[path];
  }

  String? imageURLFor(Post post) {
    final path = post.imagePath;
    return path == null ? null : _imageURLs[path];
  }

  bool isOwnPost(Post post) => post.userID == currentUser.id;

  String? validateTitle(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return 'Enter a title'.tr;
    if (value.length > 200) return 'Too long'.tr;
    return null;
  }

  String? validateDescription(String? v) {
    if ((v?.length ?? 0) > 10000) return 'Too long'.tr;
    return null;
  }

  Future<bool> createPost(PostDraft draft) async {
    isPosting = true;
    notifyListeners();
    String? imagePath;
    try {
      if (draft.hasImage) {
        imagePath = await Database().uploadPostImage(
          userID: currentUser.id,
          bytes: draft.imageBytes!,
          extension: draft.imageExtension!,
        );
      }
      final description = draft.description?.trim();
      final post = await Database().createPost(
        Post(
          timePosted: DateTime.now(),
          title: draft.title.trim(),
          description: description == null || description.isEmpty
              ? null
              : description,
          imagePath: imagePath,
          userID: currentUser.id,
        ),
      );
      await _resolveURLs([post]);
      posts.insert(0, post);
      return true;
    } catch (e) {
      debugPrint('$e');
      if (imagePath != null) await _deleteImageQuietly(imagePath);
      return false;
    } finally {
      isPosting = false;
      notifyListeners();
    }
  }

  Future<bool> deletePost(Post post) async {
    try {
      await Database().deletePost(post);
      removePost(post);
      return true;
    } catch (e) {
      debugPrint('$e');
      return false;
    }
  }

  void removePost(Post post) {
    posts.removeWhere((p) => p.id == post.id);
    notifyListeners();
  }

  void postChanged() => notifyListeners();

  Future<void> _deleteImageQuietly(String path) async {
    try {
      await Database().deletePostImage(path);
    } catch (e) {
      debugPrint('$e');
    }
  }
}

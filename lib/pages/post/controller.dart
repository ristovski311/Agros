import 'package:agros/classes/database/database.dart';
import 'package:agros/classes/models/comment.dart';
import 'package:agros/classes/models/post.dart';
import 'package:agros/classes/models/profile.dart';
import 'package:agros/main.dart';
import 'package:material_ui/material_ui.dart';

typedef ThreadEntry = ({Comment comment, int depth});

class PostController extends ChangeNotifier {
  static const maxCommentLength = 5000;

  final Post post;
  final commentController = TextEditingController();
  final comments = <Comment>[];
  final _avatarURLs = <String, String>{};
  String? imageURL;

  bool isLoading = false;
  bool loadFailed = false;
  bool isSending = false;
  Comment? replyingTo;

  PostController({required this.post, String? authorAvatarURL, this.imageURL}) {
    final path = post.author?.imagePath;
    if (path != null && authorAvatarURL != null) {
      _avatarURLs[path] = authorAvatarURL;
    }
    commentController.addListener(notifyListeners);
  }

  bool get isOwnPost => post.userID == currentUser.id;

  bool get canSend =>
      !isSending &&
      commentController.text.trim().isNotEmpty &&
      commentController.text.trim().length <= maxCommentLength;

  bool isOwnComment(Comment comment) => comment.userID == currentUser.id;

  Future<void> init() => loadComments();

  Future<void> loadComments() async {
    isLoading = true;
    loadFailed = false;
    notifyListeners();
    try {
      final results = await Future.wait([
        Database().fetchCommentsForPostID(post.id!),
        _resolvePostImage(),
      ]);
      final loaded = results[0] as List<Comment>;
      await _resolveAvatars([
        post.author?.imagePath,
        ...loaded.map((c) => c.author?.imagePath),
      ]);
      comments
        ..clear()
        ..addAll(loaded);
      _updateCount();
    } catch (e) {
      debugPrint('$e');
      loadFailed = true;
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> _resolvePostImage() async {
    final path = post.imagePath;
    if (imageURL != null || path == null) return;
    final urls = await Database().fetchPostImageURLs([path]);
    imageURL = urls[path];
  }

  Future<void> _resolveAvatars(Iterable<String?> paths) async {
    final missing = paths.whereType<String>().where(
      (p) => !_avatarURLs.containsKey(p),
    );
    _avatarURLs.addAll(await Database().fetchProfilePictureURLs(missing));
  }

  String? avatarURLFor(Profile? author) {
    final path = author?.imagePath;
    return path == null ? null : _avatarURLs[path];
  }

  List<ThreadEntry> get thread {
    final children = <int?, List<Comment>>{};
    final ids = comments.map((c) => c.id).toSet();
    for (final comment in comments) {
      final parent = ids.contains(comment.parentID) ? comment.parentID : null;
      children.putIfAbsent(parent, () => []).add(comment);
    }
    final result = <ThreadEntry>[];
    bool visit(int? parentID, int depth) {
      var added = false;
      for (final comment in children[parentID] ?? const <Comment>[]) {
        final index = result.length;
        result.add((comment: comment, depth: depth));
        final hasReplies = visit(comment.id, depth + 1);
        if (comment.deleted && !hasReplies) {
          result.removeAt(index);
        } else {
          added = true;
        }
      }
      return added;
    }

    visit(null, 0);
    return result;
  }

  void replyTo(Comment? comment) {
    replyingTo = comment;
    notifyListeners();
  }

  Future<bool> sendComment() async {
    if (!canSend) return false;
    isSending = true;
    notifyListeners();
    try {
      final comment = await Database().createComment(
        Comment(
          timePosted: DateTime.now(),
          text: commentController.text.trim(),
          userID: currentUser.id,
          postID: post.id!,
          parentID: replyingTo?.id,
        ),
      );
      await _resolveAvatars([comment.author?.imagePath]);
      comments.add(comment);
      commentController.clear();
      replyingTo = null;
      _updateCount();
      return true;
    } catch (e) {
      debugPrint('$e');
      return false;
    } finally {
      isSending = false;
      notifyListeners();
    }
  }

  Future<bool> deleteComment(Comment comment) async {
    try {
      await Database().deleteComment(comment);
      comment
        ..deleted = true
        ..text = '';
      if (replyingTo?.id == comment.id) replyingTo = null;
      _updateCount();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('$e');
      return false;
    }
  }

  Future<bool> deletePost() async {
    try {
      await Database().deletePost(post);
      return true;
    } catch (e) {
      debugPrint('$e');
      return false;
    }
  }

  void _updateCount() {
    post.commentCount = comments.where((c) => !c.deleted).length;
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }
}

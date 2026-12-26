import 'package:agros/classes/models/comment.dart';
import 'package:agros/classes/models/post.dart';
import 'package:agros/components/post_card.dart';
import 'package:agros/main.dart';
import 'package:agros/pages/post/components/comment_input.dart';
import 'package:agros/pages/post/components/comment_tile.dart';
import 'package:agros/pages/post/controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oktoast/oktoast.dart';

class PostMainPage extends StatefulWidget {
  final Post post;
  final String? authorAvatarURL;
  final String? imageURL;
  final bool focusComment;

  const PostMainPage({
    super.key,
    required this.post,
    this.authorAvatarURL,
    this.imageURL,
    this.focusComment = false,
  });

  @override
  State<PostMainPage> createState() => _PostMainPageState();
}

class _PostMainPageState extends State<PostMainPage> {
  late final PostController controller;
  final _commentFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    controller = PostController(
      post: widget.post,
      authorAvatarURL: widget.authorAvatarURL,
      imageURL: widget.imageURL,
    );
    controller.init();
    if (widget.focusComment) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _commentFocus.requestFocus(),
      );
    }
  }

  @override
  void dispose() {
    _commentFocus.dispose();
    controller.dispose();
    super.dispose();
  }

  void _reply(Comment comment) {
    controller.replyTo(comment);
    _commentFocus.requestFocus();
  }

  Future<void> _send() async {
    final ok = await controller.sendComment();
    if (!ok) showToast('Could not send the comment'.tr);
  }

  Future<bool> _confirm(String title, String message) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'.tr),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text('Delete'.tr),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _deleteComment(Comment comment) async {
    if (!await _confirm('Delete comment?'.tr, 'This cannot be undone.'.tr)) {
      return;
    }
    final ok = await controller.deleteComment(comment);
    if (!ok) showToast('Could not delete the comment'.tr);
  }

  Future<void> _deletePost() async {
    if (!await _confirm('Delete post?'.tr, 'This cannot be undone.'.tr)) {
      return;
    }
    final ok = await controller.deletePost();
    if (!mounted) return;
    if (ok) {
      showToast('Post deleted'.tr);
      Navigator.pop(context, true);
    } else {
      showToast('Could not delete the post'.tr);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text('Post'.tr)),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final post = controller.post;
          final thread = controller.thread;
          return Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  onRefresh: controller.loadComments,
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 24),
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: PostCard(
                          post: post,
                          authorAvatarURL: controller.avatarURLFor(post.author),
                          imageURL: controller.imageURL,
                          expanded: true,
                          onComments: () => _commentFocus.requestFocus(),
                          onDelete: controller.isOwnPost ? _deletePost : null,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                        child: Row(
                          children: [
                            Icon(
                              Icons.forum_outlined,
                              size: 22,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Comments'.tr,
                              style: text.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${post.commentCount}',
                              style: text.titleMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (controller.isLoading && controller.comments.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(32),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (controller.loadFailed)
                        _Message(
                          text: 'Could not load comments'.tr,
                          action: TextButton(
                            onPressed: controller.loadComments,
                            child: Text('Try again'.tr),
                          ),
                        )
                      else if (thread.isEmpty)
                        _Message(text: 'No comments yet. Be the first!'.tr)
                      else
                        for (final entry in thread) ...[
                          CommentTile(
                            comment: entry.comment,
                            depth: entry.depth,
                            avatarURL: controller.avatarURLFor(
                              entry.comment.author,
                            ),
                            isOwn: controller.isOwnComment(entry.comment),
                            isReplyTarget:
                                controller.replyingTo?.id == entry.comment.id,
                            onReply: () => _reply(entry.comment),
                            onDelete: () => _deleteComment(entry.comment),
                          ),
                          const SizedBox(height: 4),
                        ],
                    ],
                  ),
                ),
              ),
              CommentInput(
                controller: controller,
                focusNode: _commentFocus,
                onSend: _send,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final String text;
  final Widget? action;

  const _Message({required this.text, this.action});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

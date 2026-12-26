import 'package:agros/classes/database/database.dart';
import 'package:agros/classes/models/comment.dart';
import 'package:agros/classes/util/time_ago.dart';
import 'package:agros/components/user_avatar.dart';
import 'package:agros/main.dart';
import 'package:material_ui/material_ui.dart';

class CommentTile extends StatelessWidget {
  final Comment comment;
  final int depth;
  final String? avatarURL;
  final bool isOwn;
  final bool isReplyTarget;
  final VoidCallback onReply;
  final VoidCallback onDelete;

  const CommentTile({
    super.key,
    required this.comment,
    required this.depth,
    required this.avatarURL,
    required this.isOwn,
    required this.isReplyTarget,
    required this.onReply,
    required this.onDelete,
  });

  static const maxIndentDepth = 3;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final author = comment.author;
    final name = author?.displayName ?? 'Unknown user'.tr;
    final avatarPath = author?.imagePath;
    final indent = depth.clamp(0, maxIndentDepth) * 28.0;

    return Padding(
      padding: EdgeInsets.only(left: 16 + indent, right: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (comment.deleted)
            SizedBox.square(
              dimension: 32,
              child: Icon(
                Icons.chat_bubble_outline,
                size: 18,
                color: colorScheme.outline,
              ),
            )
          else
            UserAvatar(
              imageURL: avatarURL,
              cacheKey: avatarPath == null
                  ? null
                  : Database().profilePictureCacheKey(avatarPath),
              name: name,
              size: 32,
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                  decoration: BoxDecoration(
                    color: isReplyTarget
                        ? colorScheme.primary.withValues(alpha: 0.12)
                        : colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: comment.deleted
                      ? Text(
                          'Comment deleted'.tr,
                          style: text.bodyMedium?.copyWith(
                            fontStyle: FontStyle.italic,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: text.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(comment.text, style: text.bodyMedium),
                          ],
                        ),
                ),
                if (!comment.deleted)
                  Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Row(
                      children: [
                        Text(
                          timeAgo(comment.timePosted),
                          style: text.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        _ActionButton(label: 'Reply'.tr, onPressed: onReply),
                        if (isOwn)
                          _ActionButton(
                            label: 'Delete'.tr,
                            onPressed: onDelete,
                            color: colorScheme.error,
                          ),
                      ],
                    ),
                  )
                else
                  const SizedBox(height: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final Color? color;

  const _ActionButton({
    required this.label,
    required this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color ?? Theme.of(context).colorScheme.primary,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        minimumSize: const Size(0, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
      ),
      child: Text(label),
    );
  }
}

import 'package:agros/classes/database/database.dart';
import 'package:agros/classes/models/post.dart';
import 'package:agros/classes/util/time_ago.dart';
import 'package:agros/components/post_image.dart';
import 'package:agros/components/user_avatar.dart';
import 'package:agros/main.dart';
import 'package:material_ui/material_ui.dart';

class PostCard extends StatelessWidget {
  final Post post;
  final String? authorAvatarURL;
  final String? imageURL;
  final bool expanded;
  final VoidCallback? onTap;
  final VoidCallback? onComments;
  final VoidCallback? onDelete;

  const PostCard({
    super.key,
    required this.post,
    required this.authorAvatarURL,
    required this.imageURL,
    this.expanded = false,
    this.onTap,
    this.onComments,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final author = post.author;
    final authorName = author?.displayName ?? 'Unknown user'.tr;
    final avatarPath = author?.imagePath;
    final description = post.description;

    return Material(
      color: colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  UserAvatar(
                    imageURL: authorAvatarURL,
                    cacheKey: avatarPath == null
                        ? null
                        : Database().profilePictureCacheKey(avatarPath),
                    name: authorName,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          authorName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          [
                            if (author != null) '@${author.username}',
                            timeAgo(post.timePosted),
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onDelete != null)
                    PopupMenuButton<VoidCallback>(
                      icon: Icon(
                        Icons.more_vert,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      onSelected: (action) => action(),
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: onDelete,
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete_outline,
                                color: colorScheme.error,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Delete post'.tr,
                                style: TextStyle(color: colorScheme.error),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  else
                    const SizedBox(width: 8),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    Text(
                      post.title,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (description != null && description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        description,
                        maxLines: expanded ? null : 4,
                        overflow: expanded ? null : TextOverflow.ellipsis,
                        style: text.bodyMedium,
                      ),
                    ],
                    if (post.hasImage) ...[
                      const SizedBox(height: 12),
                      PostImage(
                        imageURL: imageURL,
                        cacheKey: Database().postImageCacheKey(post.imagePath!),
                        cropped: !expanded,
                      ),
                    ],
                    const SizedBox(height: 4),
                    TextButton.icon(
                      onPressed: onComments,
                      style: TextButton.styleFrom(
                        foregroundColor: colorScheme.onSurfaceVariant,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: const Size(0, 40),
                      ),
                      icon: const Icon(Icons.chat_bubble_outline, size: 20),
                      label: Text(
                        post.commentCount == 0
                            ? 'Comment'.tr
                            : '${post.commentCount}',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

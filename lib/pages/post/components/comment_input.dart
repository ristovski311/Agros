import 'package:agros/main.dart';
import 'package:agros/pages/post/controller.dart';
import 'package:material_ui/material_ui.dart';

class CommentInput extends StatelessWidget {
  final PostController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;

  const CommentInput({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final replyingTo = controller.replyingTo;
    final replyName = replyingTo?.author?.displayName ?? 'Unknown user'.tr;

    return Material(
      color: colorScheme.surface,
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (replyingTo != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4, right: 8),
                  child: Row(
                    children: [
                      Icon(Icons.reply, size: 18, color: colorScheme.primary),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${'Replying to'.tr} $replyName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.labelMedium?.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Cancel reply'.tr,
                        visualDensity: VisualDensity.compact,
                        onPressed: () => controller.replyTo(null),
                        icon: const Icon(Icons.close, size: 18),
                      ),
                    ],
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller.commentController,
                      focusNode: focusNode,
                      minLines: 1,
                      maxLines: 5,
                      maxLength: PostController.maxCommentLength,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Write a comment'.tr,
                        counterText: '',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton.filled(
                    tooltip: 'Send'.tr,
                    onPressed: controller.canSend ? onSend : null,
                    icon: controller.isSending
                        ? SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colorScheme.onPrimary,
                            ),
                          )
                        : const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

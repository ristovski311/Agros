import 'package:agros/classes/models/post.dart';
import 'package:agros/classes/models/post_draft.dart';
import 'package:agros/components/action_button_layout.dart';
import 'package:agros/components/page_action_button.dart';
import 'package:agros/components/post_card.dart';
import 'package:agros/main.dart';
import 'package:agros/pages/feed/controller.dart';
import 'package:agros/pages/feed/new_post_sheet.dart';
import 'package:agros/pages/post/main_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oktoast/oktoast.dart';

class FeedMainPage extends StatefulWidget {
  const FeedMainPage({super.key});

  @override
  State<FeedMainPage> createState() => _FeedMainPageState();
}

class _FeedMainPageState extends State<FeedMainPage> {
  late final FeedController controller;

  @override
  void initState() {
    super.initState();
    controller = FeedController();
    controller.init();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _newPost() async {
    final draft = await showModalBottomSheet<PostDraft>(
      context: context,
      isScrollControlled: true,
      builder: (_) => NewPostSheet(controller: controller),
    );
    if (draft == null) return;
    final ok = await controller.createPost(draft);
    showToast(ok ? 'Post published'.tr : 'Could not publish the post'.tr);
  }

  Future<void> _openPost(Post post, {bool focusComment = false}) async {
    final deleted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => PostMainPage(
          post: post,
          authorAvatarURL: controller.avatarURLFor(post.author),
          imageURL: controller.imageURLFor(post),
          focusComment: focusComment,
        ),
      ),
    );
    if (deleted == true) {
      controller.removePost(post);
    } else {
      controller.postChanged();
    }
  }

  Future<void> _deletePost(Post post) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete post?'.tr),
        content: Text('This cannot be undone.'.tr),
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
    if (confirmed != true) return;
    final ok = await controller.deletePost(post);
    showToast(ok ? 'Post deleted'.tr : 'Could not delete the post'.tr);
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.metrics.extentAfter < 600) controller.loadMore();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => ActionButtonLayout(
        actionButton: PageActionButton(
          icon: Icons.edit_note,
          label: 'New post'.tr,
          isLoading: controller.isPosting,
          onPressed: _newPost,
        ),
        child: _buildBody(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom + 96;
    final posts = controller.posts;

    if (controller.isLoading && posts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (posts.isEmpty) {
      final failed = controller.loadFailed;
      return RefreshIndicator(
        onRefresh: controller.refresh,
        child: ListView(
          padding: EdgeInsets.only(bottom: bottomPadding),
          children: [
            const SizedBox(height: 120),
            _EmptyState(
              icon: failed ? Icons.cloud_off_outlined : Icons.eco_outlined,
              title: failed ? 'Could not load posts'.tr : 'No posts yet'.tr,
              subtitle: failed
                  ? 'Pull down to try again'.tr
                  : 'Be the first to share something with other farmers'.tr,
            ),
          ],
        ),
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: RefreshIndicator(
        onRefresh: controller.refresh,
        child: ListView.separated(
          padding: EdgeInsets.fromLTRB(16, 8, 16, bottomPadding),
          itemCount: posts.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index == posts.length) {
              return SizedBox(
                height: 48,
                child: controller.isLoadingMore
                    ? const Center(child: CircularProgressIndicator())
                    : null,
              );
            }
            final post = posts[index];
            return PostCard(
              post: post,
              authorAvatarURL: controller.avatarURLFor(post.author),
              imageURL: controller.imageURLFor(post),
              onTap: () => _openPost(post),
              onComments: () => _openPost(post, focusComment: true),
              onDelete: controller.isOwnPost(post)
                  ? () => _deletePost(post)
                  : null,
            );
          },
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 40, color: colorScheme.primary),
          ),
          const SizedBox(height: 16),
          Text(title, style: text.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

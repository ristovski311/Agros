import 'package:agros/classes/models/post.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'database.dart';

const _postSelect =
    '*, profile(id, username, first_name, last_name, image_path), comment(count)';

extension PostsDB on Database {
  SupabaseQueryBuilder get posts => client.from('post');

  Future<List<Post>> fetchPosts({int offset = 0, int limit = 20}) async {
    final rows = await posts
        .select(_postSelect)
        .eq('comment.deleted', false)
        .order('time_posted', ascending: false)
        .order('id', ascending: false)
        .range(offset, offset + limit - 1);
    return rows.map((row) => Post.fromJson(row, null)).toList();
  }

  Future<Post?> fetchPostFromID(int id) async {
    final row = await posts
        .select(_postSelect)
        .eq('id', id)
        .eq('comment.deleted', false)
        .maybeSingle();
    return row == null ? null : Post.fromJson(row, null);
  }

  Future<Post> createPost(Post post) async {
    final json = post.toJson()..remove('time_posted');
    final row = await posts.insert(json).select(_postSelect).single();
    return Post.fromJson(row, null);
  }

  Future<void> deletePost(Post post) async {
    await posts.delete().eq('id', post.id!);
    final imagePath = post.imagePath;
    if (imagePath == null) return;
    try {
      await deletePostImage(imagePath);
    } catch (e) {
      debugPrint('$e');
    }
  }
}

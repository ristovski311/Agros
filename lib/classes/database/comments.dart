import 'package:agros/classes/models/comment.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'database.dart';

const _commentSelect =
    '*, profile(id, username, first_name, last_name, image_path)';

extension CommentsDB on Database {
  SupabaseQueryBuilder get comments => client.from('comment');

  Future<List<Comment>> fetchCommentsForPostID(int postID) async {
    final rows = await comments
        .select(_commentSelect)
        .eq('post_id', postID)
        .order('time_posted');
    return rows.map((row) => Comment.fromJson(row, null)).toList();
  }

  Future<Comment> createComment(Comment comment) async {
    final json = comment.toJson()
      ..remove('time_posted')
      ..remove('deleted');
    final row = await comments.insert(json).select(_commentSelect).single();
    return Comment.fromJson(row, null);
  }

  Future<void> deleteComment(Comment comment) async {
    await comments
        .update({'deleted': true, 'text': '[deleted]'})
        .eq('id', comment.id!);
  }
}

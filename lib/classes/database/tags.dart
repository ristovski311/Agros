import 'package:agros/classes/models/tag.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'database.dart';

extension TagsDB on Database {
  SupabaseQueryBuilder get tags => client.from('tag');
  SupabaseQueryBuilder get userTags => client.from('user_tag');

  Future<List<Tag>> fetchTags() async {
    final rows = await tags.select('id, name').order('name');
    return rows.map((row) => Tag.fromJson(row, null)).toList();
  }

  Future<List<Tag>> fetchTagsForUserID(String userID) async {
    final rows = await userTags.select('tag(id, name)').eq('user_id', userID);
    return rows
        .map((row) => row['tag'])
        .whereType<Map>()
        .map((tag) => Tag.fromJson(tag, null))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  Future<void> updateTagsForUserID(String userID, Set<int> tagIDs) async {
    final rows = await userTags.select('tag_id').eq('user_id', userID);
    final current = rows.map((row) => (row['tag_id'] as num).toInt()).toSet();
    final removed = current.difference(tagIDs);
    final added = tagIDs.difference(current);
    if (removed.isNotEmpty) {
      await userTags
          .delete()
          .eq('user_id', userID)
          .inFilter('tag_id', removed.toList());
    }
    if (added.isNotEmpty) {
      await userTags.insert(
        added.map((id) => {'user_id': userID, 'tag_id': id}).toList(),
      );
    }
  }
}

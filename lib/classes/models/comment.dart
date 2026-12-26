import 'package:agros/classes/models/profile.dart';

class Comment {
  int? id;
  DateTime timePosted;
  String text;
  bool deleted;
  String? userID;
  int postID;
  int? parentID;
  Profile? author;

  Comment({
    this.id,
    required this.timePosted,
    required this.text,
    this.deleted = false,
    this.userID,
    required this.postID,
    this.parentID,
    this.author,
  });

  static Comment fromJson(Map json, int? id) {
    final author = json['profile'];
    return Comment(
      id: id ?? (json['id'] as num?)?.toInt(),
      timePosted: DateTime.parse(json['time_posted'] as String).toLocal(),
      text: json['text'] as String,
      deleted: json['deleted'] ?? false,
      userID: json['user_id'] as String?,
      postID: (json['post_id'] as num).toInt(),
      parentID: (json['parent_id'] as num?)?.toInt(),
      author: author is Map ? Profile.fromJson(author, null) : null,
    );
  }

  Map<String, Object?> toJson() => {
    'time_posted': timePosted.toUtc().toIso8601String(),
    'text': text,
    'deleted': deleted,
    'user_id': userID,
    'post_id': postID,
    'parent_id': parentID,
  };
}

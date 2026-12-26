import 'package:agros/classes/models/profile.dart';

class Post {
  int? id;
  DateTime timePosted;
  String title;
  String? description;
  String? imagePath;
  String? userID;
  Profile? author;
  int commentCount;

  Post({
    this.id,
    required this.timePosted,
    required this.title,
    this.description,
    this.imagePath,
    this.userID,
    this.author,
    this.commentCount = 0,
  });

  bool get hasImage => imagePath?.isNotEmpty ?? false;

  static Post fromJson(Map json, int? id) {
    final author = json['profile'];
    final comments = json['comment'];
    return Post(
      id: id ?? (json['id'] as num?)?.toInt(),
      timePosted: DateTime.parse(json['time_posted'] as String).toLocal(),
      title: json['title'] as String,
      description: json['description'] as String?,
      imagePath: json['image_path'] as String?,
      userID: json['user_id'] as String?,
      author: author is Map ? Profile.fromJson(author, null) : null,
      commentCount: comments is List && comments.isNotEmpty
          ? ((comments.first as Map)['count'] as num? ?? 0).toInt()
          : 0,
    );
  }

  Map<String, Object?> toJson() => {
    'time_posted': timePosted.toUtc().toIso8601String(),
    'title': title,
    'description': description,
    'image_path': imagePath,
    'user_id': userID,
  };
}

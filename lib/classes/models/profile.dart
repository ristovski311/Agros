import 'package:flutter/foundation.dart';

class Profile with ChangeNotifier {
  String? id;
  String username;
  String? firstName;
  String? lastName;
  String? country;
  String? imagePath;

  Profile({
    this.id,
    required this.username,
    this.firstName,
    this.lastName,
    this.country,
    this.imagePath,
  });

  String get fullName => [
    firstName,
    lastName,
  ].whereType<String>().where((s) => s.isNotEmpty).join(' ');

  String get displayName => fullName.isEmpty ? username : fullName;

  static Profile fromJson(Map json, String? id) => Profile(
    id: id ?? json['id'] as String?,
    username: json['username'] as String,
    firstName: json['first_name'] as String?,
    lastName: json['last_name'] as String?,
    country: json['country'] as String?,
    imagePath: json['image_path'] as String?,
  );

  Map<String, Object?> toJson() => {
    'username': username,
    'first_name': firstName,
    'last_name': lastName,
    'country': country,
    'image_path': imagePath,
  };

  static Profile blankWithID(String id) => Profile(id: id, username: '');

  void updateFrom(Profile other, {bool notify = true}) {
    username = other.username;
    firstName = other.firstName;
    lastName = other.lastName;
    country = other.country;
    imagePath = other.imagePath;
    if (notify) notifyListeners();
  }
}

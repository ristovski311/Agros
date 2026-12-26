import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'database.dart';

const _profilePicturesBucket = 'profile_pictures';
const _postImagesBucket = 'post_images';
const _signedURLLifetime = Duration(days: 1);
const _signedURLRefreshMargin = Duration(minutes: 5);
const _cacheTimeout = Duration(seconds: 5);
final _signedURLs = <String, ({String url, DateTime expiresAt})>{};

extension StorageDB on Database {
  BaseCacheManager get imageCache => DefaultCacheManager();

  String profilePictureCacheKey(String path) => '$_profilePicturesBucket/$path';

  String postImageCacheKey(String path) => '$_postImagesBucket/$path';

  Future<String> uploadProfilePicture({
    required String userID,
    required Uint8List bytes,
    required String extension,
  }) => _upload(_profilePicturesBucket, userID, bytes, extension);

  Future<void> deleteProfilePicture(String path) =>
      _delete(_profilePicturesBucket, path);

  Future<String> fetchProfilePictureURL(String path) =>
      _signedURL(_profilePicturesBucket, path);

  Future<String> uploadPostImage({
    required String userID,
    required Uint8List bytes,
    required String extension,
  }) => _upload(_postImagesBucket, userID, bytes, extension);

  Future<void> deletePostImage(String path) => _delete(_postImagesBucket, path);

  Future<String> fetchPostImageURL(String path) =>
      _signedURL(_postImagesBucket, path);

  Future<Map<String, String>> fetchProfilePictureURLs(Iterable<String> paths) =>
      _signedURLsFor(_profilePicturesBucket, paths);

  Future<Map<String, String>> fetchPostImageURLs(Iterable<String> paths) =>
      _signedURLsFor(_postImagesBucket, paths);

  Future<Map<String, String>> _signedURLsFor(
    String bucket,
    Iterable<String> paths,
  ) async {
    final unique = paths.where((p) => p.isNotEmpty).toSet();
    final entries = await Future.wait(
      unique.map((path) async {
        try {
          return MapEntry(path, await _signedURL(bucket, path));
        } catch (e) {
          debugPrint('$e');
          return null;
        }
      }),
    );
    return Map.fromEntries(entries.whereType<MapEntry<String, String>>());
  }

  Future<String> _upload(
    String bucket,
    String userID,
    Uint8List bytes,
    String extension,
  ) async {
    final path = '$userID/${DateTime.now().millisecondsSinceEpoch}.$extension';
    await client.storage
        .from(bucket)
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: 'image/${extension == 'jpg' ? 'jpeg' : extension}',
          ),
        );
    try {
      await imageCache
          .putFile(
            '$bucket/$path',
            bytes,
            key: '$bucket/$path',
            maxAge: const Duration(days: 365),
            fileExtension: extension,
          )
          .timeout(_cacheTimeout);
    } catch (e) {
      debugPrint('$e');
    }
    return path;
  }

  Future<void> _delete(String bucket, String path) async {
    _signedURLs.remove('$bucket/$path');
    await client.storage.from(bucket).remove([path]);
    try {
      await imageCache.removeFile('$bucket/$path').timeout(_cacheTimeout);
    } catch (e) {
      debugPrint('$e');
    }
  }

  Future<String> _signedURL(String bucket, String path) async {
    final key = '$bucket/$path';
    final cached = _signedURLs[key];
    if (cached != null && cached.expiresAt.isAfter(DateTime.now())) {
      return cached.url;
    }
    final url = await client.storage
        .from(bucket)
        .createSignedUrl(path, _signedURLLifetime.inSeconds);
    _signedURLs[key] = (
      url: url,
      expiresAt: DateTime.now().add(
        _signedURLLifetime - _signedURLRefreshMargin,
      ),
    );
    return url;
  }
}

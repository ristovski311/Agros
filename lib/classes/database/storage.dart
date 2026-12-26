import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'database.dart';

const _signedURLLifetime = Duration(days: 1);
const _signedURLRefreshMargin = Duration(minutes: 5);
final _signedURLs = <String, ({String url, DateTime expiresAt})>{};

extension StorageDB on Database {
  StorageFileApi get profilePictures => client.storage.from('profile_pictures');

  BaseCacheManager get imageCache => DefaultCacheManager();

  Future<String> uploadProfilePicture({
    required String userID,
    required Uint8List bytes,
    required String extension,
  }) async {
    final path = '$userID/${DateTime.now().millisecondsSinceEpoch}.$extension';
    await profilePictures.uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(
        contentType: 'image/${extension == 'jpg' ? 'jpeg' : extension}',
      ),
    );
    try {
      await imageCache
          .putFile(
            path,
            bytes,
            key: path,
            maxAge: const Duration(days: 365),
            fileExtension: extension,
          )
          .timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('$e');
    }
    return path;
  }

  Future<void> deleteProfilePicture(String path) async {
    _signedURLs.remove(path);
    await profilePictures.remove([path]);
    try {
      await imageCache.removeFile(path).timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('$e');
    }
  }

  Future<String> fetchProfilePictureURL(String path) async {
    final cached = _signedURLs[path];
    if (cached != null && cached.expiresAt.isAfter(DateTime.now())) {
      return cached.url;
    }
    final url = await profilePictures.createSignedUrl(
      path,
      _signedURLLifetime.inSeconds,
    );
    _signedURLs[path] = (
      url: url,
      expiresAt: DateTime.now().add(
        _signedURLLifetime - _signedURLRefreshMargin,
      ),
    );
    return url;
  }
}

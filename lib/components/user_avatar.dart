import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

class UserAvatar extends StatelessWidget {
  final String? imageURL;
  final String? cacheKey;
  final String name;
  final double size;

  const UserAvatar({
    super.key,
    required this.imageURL,
    required this.name,
    this.cacheKey,
    this.size = 40,
  });

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final fallback = Center(
      child: Text(
        _initials,
        style: TextStyle(
          fontSize: size * 0.38,
          fontWeight: FontWeight.w700,
          color: colorScheme.onPrimaryContainer,
        ),
      ),
    );
    final decodeSize = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: ColoredBox(
          color: colorScheme.primaryContainer,
          child: imageURL == null
              ? fallback
              : CachedNetworkImage(
                  imageUrl: imageURL!,
                  cacheKey: cacheKey,
                  fit: BoxFit.cover,
                  memCacheWidth: decodeSize,
                  memCacheHeight: decodeSize,
                  fadeInDuration: const Duration(milliseconds: 150),
                  placeholder: (context, url) => fallback,
                  errorWidget: (context, url, error) {
                    debugPrint('$error');
                    return fallback;
                  },
                ),
        ),
      ),
    );
  }
}

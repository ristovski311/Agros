import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

class ProfileAvatar extends StatelessWidget {
  final String? imageURL;
  final String? cacheKey;
  final bool isFetching;
  final bool isLoading;
  final VoidCallback onTap;
  final double size;

  const ProfileAvatar({
    super.key,
    required this.imageURL,
    this.cacheKey,
    this.isFetching = false,
    required this.isLoading,
    required this.onTap,
    this.size = 128,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colorScheme.surface,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            padding: const EdgeInsets.all(4),
            child: ClipOval(
              child: Material(
                color: colorScheme.primaryContainer,
                child: InkWell(
                  onTap: isLoading ? null : onTap,
                  child: SizedBox.expand(child: _image(context, colorScheme)),
                ),
              ),
            ),
          ),
          if (isLoading)
            Positioned.fill(
              child: Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.35),
                ),
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),
            ),
          Positioned(
            right: 2,
            bottom: 2,
            child: Material(
              color: colorScheme.primary,
              shape: CircleBorder(
                side: BorderSide(color: colorScheme.surface, width: 3),
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: isLoading ? null : onTap,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    Icons.photo_camera_outlined,
                    size: 20,
                    color: colorScheme.onPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _image(BuildContext context, ColorScheme colorScheme) {
    final placeholder = Icon(
      Icons.person,
      size: size * 0.5,
      color: colorScheme.onPrimaryContainer,
    );
    if (imageURL == null) {
      return isFetching
          ? const Center(child: CircularProgressIndicator())
          : placeholder;
    }
    final decodeSize = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return CachedNetworkImage(
      imageUrl: imageURL!,
      cacheKey: cacheKey,
      fit: BoxFit.cover,
      memCacheWidth: decodeSize,
      memCacheHeight: decodeSize,
      fadeInDuration: const Duration(milliseconds: 150),
      placeholder: (context, url) =>
          const Center(child: CircularProgressIndicator()),
      errorWidget: (context, url, error) {
        debugPrint('$error');
        return placeholder;
      },
    );
  }
}

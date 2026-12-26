import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

class PostImage extends StatelessWidget {
  final String? imageURL;
  final String? cacheKey;
  final bool cropped;

  const PostImage({
    super.key,
    required this.imageURL,
    this.cacheKey,
    this.cropped = true,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          size: 40,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
    final image = imageURL == null
        ? placeholder
        : CachedNetworkImage(
            imageUrl: imageURL!,
            cacheKey: cacheKey,
            fit: cropped ? BoxFit.cover : BoxFit.fitWidth,
            width: double.infinity,
            fadeInDuration: const Duration(milliseconds: 150),
            placeholder: (context, url) =>
                AspectRatio(aspectRatio: 4 / 3, child: placeholder),
            errorWidget: (context, url, error) {
              debugPrint('$error');
              return AspectRatio(aspectRatio: 4 / 3, child: placeholder);
            },
          );
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: cropped || imageURL == null
          ? AspectRatio(aspectRatio: 4 / 3, child: image)
          : image,
    );
  }
}

import 'package:agros/pages/profile/components/banner_decoration.dart';
import 'package:agros/pages/profile/components/profile_avatar.dart';
import 'package:agros/pages/profile/controller.dart';
import 'package:material_ui/material_ui.dart';

class ProfileHeader extends StatelessWidget {
  final ProfileController controller;
  final VoidCallback onPictureTap;

  const ProfileHeader({
    super.key,
    required this.controller,
    required this.onPictureTap,
  });

  static const double bannerHeight = 140;
  static const double avatarSize = 128;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: bannerHeight + avatarSize / 2,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Container(
            height: bannerHeight,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: bannerDecoration(colorScheme),
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Icon(
                  Icons.eco,
                  size: 48,
                  color: colorScheme.onPrimary.withValues(alpha: 0.25),
                ),
              ),
            ),
          ),
          Positioned(
            top: bannerHeight - avatarSize / 2,
            child: ProfileAvatar(
              imageURL: controller.pictureURL,
              cacheKey: controller.profile.imagePath,
              isFetching: controller.isLoadingPictureURL,
              isLoading: controller.isUploadingPicture,
              onTap: onPictureTap,
              size: avatarSize,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:agros/components/action_button_layout.dart';
import 'package:agros/components/page_action_button.dart';
import 'package:agros/main.dart';
import 'package:agros/pages/profile/components/profile_header.dart';
import 'package:agros/pages/profile/components/tag_chips.dart';
import 'package:agros/pages/profile/controller.dart';
import 'package:agros/pages/profile/edit_sheet.dart';
import 'package:agros/pages/profile/picture_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oktoast/oktoast.dart';

class ProfileMainPage extends StatefulWidget {
  const ProfileMainPage({super.key});

  @override
  State<ProfileMainPage> createState() => _ProfileMainPageState();
}

class _ProfileMainPageState extends State<ProfileMainPage> {
  late final ProfileController controller;

  @override
  void initState() {
    super.initState();
    controller = ProfileController();
    controller.init();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _onPictureTap() async {
    var action = PictureAction.choose;
    if (controller.hasPicture) {
      final selected = await showModalBottomSheet<PictureAction>(
        context: context,
        builder: (_) => const PictureSheet(),
      );
      if (selected == null) return;
      action = selected;
    }
    final ok = switch (action) {
      PictureAction.choose => await controller.pickAndUploadPicture(),
      PictureAction.remove => await controller.removePicture(),
    };
    if (ok == null) return;
    showToast(
      ok
          ? 'Profile picture updated'.tr
          : 'Could not update the profile picture'.tr,
    );
  }

  Future<void> _onEdit() async {
    controller.startEditing();
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => EditProfileSheet(controller: controller),
    );
    if (result != true) return;
    final ok = await controller.saveProfile();
    showToast(ok ? 'Profile updated'.tr : 'Could not update the profile'.tr);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final profile = controller.profile;
        final country = controller.country;
        return ActionButtonLayout(
          actionButton: PageActionButton(
            icon: Icons.edit_outlined,
            label: 'Edit profile'.tr,
            isLoading: controller.isSaving,
            onPressed: _onEdit,
          ),
          child: ListView(
            padding: EdgeInsets.only(
              top: 8,
              bottom: MediaQuery.paddingOf(context).bottom + 96,
            ),
            children: [
              ProfileHeader(
                controller: controller,
                onPictureTap: _onPictureTap,
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    Text(
                      profile.displayName,
                      textAlign: TextAlign.center,
                      style: text.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '@${profile.username}',
                      style: text.bodyLarge?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (country != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${country.flag}  ${country.name.tr}',
                          style: text.labelLarge?.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                    if (controller.tags.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      TagChips(tags: controller.tags),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

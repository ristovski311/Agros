import 'package:agros/main.dart';
import 'package:agros/pages/profile/controller.dart';
import 'package:material_ui/material_ui.dart';

class PictureSheet extends StatelessWidget {
  const PictureSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Profile picture'.tr,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: Icon(
                Icons.photo_library_outlined,
                color: colorScheme.primary,
              ),
              title: Text('Choose from gallery'.tr),
              onTap: () => Navigator.pop(context, PictureAction.choose),
            ),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              leading: Icon(Icons.delete_outline, color: colorScheme.error),
              title: Text(
                'Remove picture'.tr,
                style: TextStyle(color: colorScheme.error),
              ),
              onTap: () => Navigator.pop(context, PictureAction.remove),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:agros/main.dart';
import 'package:agros/pages/profile/controller.dart';
import 'package:material_ui/material_ui.dart';

class TagPicker extends StatelessWidget {
  final ProfileController controller;

  const TagPicker({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final tags = controller.availableTags;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.sell_outlined, size: 20, color: colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              'Tags'.tr,
              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            if (controller.selectedTagIDs.isNotEmpty)
              Text(
                '${controller.selectedTagIDs.length}',
                style: text.labelLarge?.copyWith(color: colorScheme.primary),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Pick what describes your farm'.tr,
          style: text.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        if (controller.isLoadingTags)
          const Center(child: CircularProgressIndicator())
        else if (tags.isEmpty)
          Text(
            'No tags available'.tr,
            style: text.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tag in tags)
                FilterChip(
                  label: Text(tag.name.tr),
                  selected: controller.isTagSelected(tag),
                  onSelected: (_) => controller.toggleTag(tag),
                  shape: const StadiumBorder(),
                  showCheckmark: true,
                  checkmarkColor: colorScheme.primary,
                  selectedColor: colorScheme.primary.withValues(alpha: 0.15),
                  side: BorderSide(
                    color: controller.isTagSelected(tag)
                        ? colorScheme.primary
                        : colorScheme.outlineVariant,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

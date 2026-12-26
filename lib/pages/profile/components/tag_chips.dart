import 'package:agros/classes/models/tag.dart';
import 'package:agros/main.dart';
import 'package:material_ui/material_ui.dart';

class TagChips extends StatelessWidget {
  final List<Tag> tags;

  const TagChips({super.key, required this.tags});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.0),
        border: BoxBorder.all(color: colorScheme.primary),
      ),
      width: .infinity,
      padding: const EdgeInsets.all(12.0),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final tag in tags)
            Chip(
              label: Text(tag.name.tr),
              labelStyle: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: colorScheme.onSurface),
              backgroundColor: colorScheme.surface,
              side: BorderSide(
                color: colorScheme.primary.withValues(alpha: 0.35),
              ),
              shape: const StadiumBorder(),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    );
  }
}

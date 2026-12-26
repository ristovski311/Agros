import 'package:agros/main.dart';
import 'package:material_ui/material_ui.dart';

class ProfileInfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? value;
  final Widget? trailing;

  const ProfileInfoTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isEmpty = value == null || value!.isEmpty;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: colorScheme.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: colorScheme.primary, size: 22),
      ),
      title: Text(
        label,
        style: text.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
      ),
      subtitle: Text(
        isEmpty ? 'Not set'.tr : value!,
        style: text.titleMedium?.copyWith(
          color: isEmpty ? colorScheme.onSurfaceVariant : colorScheme.onSurface,
          fontStyle: isEmpty ? FontStyle.italic : FontStyle.normal,
        ),
      ),
      trailing: trailing,
    );
  }
}

import 'package:material_ui/material_ui.dart';

class ActionButtonLayout extends StatelessWidget {
  final Widget child;
  final Widget actionButton;

  const ActionButtonLayout({
    super.key,
    required this.child,
    required this.actionButton,
  });

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return Stack(
      children: [
        Positioned.fill(child: child),
        Positioned(
          right: padding.right + 16,
          bottom: padding.bottom + 16,
          child: actionButton,
        ),
      ],
    );
  }
}

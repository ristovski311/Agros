import 'package:agros/main.dart';
import 'package:agros/pages/welcome/controller.dart';
import 'package:material_ui/material_ui.dart';

class PasswordField extends StatelessWidget {
  final WelcomeController controller;
  final TextEditingController textController;
  final String label;
  final FormFieldValidator<String> validator;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  const PasswordField({
    super.key,
    required this.controller,
    required this.textController,
    required this.label,
    required this.validator,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => TextFormField(
        controller: textController,
        obscureText: controller.obscurePassword,
        validator: validator,
        textInputAction: textInputAction,
        onFieldSubmitted: onSubmitted,
        autofillHints: const [AutofillHints.password],
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.lock_outline),
          suffixIcon: IconButton(
            tooltip: controller.obscurePassword
                ? 'Show password'.tr
                : 'Hide password'.tr,
            icon: Icon(
              controller.obscurePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
            onPressed: controller.toggleObscurePassword,
          ),
        ),
      ),
    );
  }
}

import 'package:agros/main.dart';
import 'package:agros/pages/welcome/components/auth_error_banner.dart';
import 'package:agros/pages/welcome/components/password_field.dart';
import 'package:agros/pages/welcome/controller.dart';
import 'package:material_ui/material_ui.dart';

class RegisterSheet extends StatefulWidget {
  final WelcomeController controller;

  const RegisterSheet({super.key, required this.controller});

  @override
  State<RegisterSheet> createState() => _RegisterSheetState();
}

class _RegisterSheetState extends State<RegisterSheet> {
  final _formKey = GlobalKey<FormState>();

  WelcomeController get controller => widget.controller;

  Future<void> _submit() async {
    if (controller.isLoading || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final ok = await controller.register();
    if (ok && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Form(
          key: _formKey,
          child: AutofillGroup(
            child: ListenableBuilder(
              listenable: controller,
              builder: (context, _) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Create your account'.tr, style: text.headlineSmall),
                  const SizedBox(height: 4),
                  Text(
                    'Join farmers from your region'.tr,
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  if (controller.errorMessage != null) ...[
                    AuthErrorBanner(message: controller.errorMessage!),
                    const SizedBox(height: 16),
                  ],
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: controller.firstNameController,
                          validator: controller.validateName,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.givenName],
                          decoration: InputDecoration(
                            labelText: 'First name'.tr,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: controller.lastNameController,
                          validator: controller.validateName,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.familyName],
                          decoration: InputDecoration(
                            labelText: 'Last name'.tr,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: controller.usernameController,
                    validator: controller.validateUsername,
                    autocorrect: false,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newUsername],
                    decoration: InputDecoration(
                      labelText: 'Username'.tr,
                      helperText: '3–30 characters: letters, numbers and _'.tr,
                      prefixIcon: const Icon(Icons.alternate_email),
                    ),
                  ),
                  const SizedBox(height: 16),
                  PasswordField(
                    controller: controller,
                    textController: controller.passwordController,
                    label: 'Password'.tr,
                    validator: controller.validateNewPassword,
                  ),
                  const SizedBox(height: 16),
                  PasswordField(
                    controller: controller,
                    textController: controller.confirmPasswordController,
                    label: 'Confirm password'.tr,
                    validator: controller.validateConfirmPassword,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: controller.isLoading ? null : _submit,
                    child: controller.isLoading
                        ? const SizedBox.square(
                            dimension: 24,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : Text('Create account'.tr),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

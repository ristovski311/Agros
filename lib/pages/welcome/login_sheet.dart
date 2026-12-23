import 'package:agros/main.dart';
import 'package:agros/pages/welcome/components/auth_error_banner.dart';
import 'package:agros/pages/welcome/components/password_field.dart';
import 'package:agros/pages/welcome/controller.dart';
import 'package:material_ui/material_ui.dart';

class LoginSheet extends StatefulWidget {
  final WelcomeController controller;

  const LoginSheet({super.key, required this.controller});

  @override
  State<LoginSheet> createState() => _LoginSheetState();
}

class _LoginSheetState extends State<LoginSheet> {
  final _formKey = GlobalKey<FormState>();

  WelcomeController get controller => widget.controller;

  Future<void> _submit() async {
    if (controller.isLoading || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final ok = await controller.login();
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
                  Text('Welcome back'.tr, style: text.headlineSmall),
                  const SizedBox(height: 4),
                  Text('Log in with your username'.tr, style: text.bodyMedium),
                  const SizedBox(height: 24),
                  if (controller.errorMessage != null) ...[
                    AuthErrorBanner(message: controller.errorMessage!),
                    const SizedBox(height: 16),
                  ],
                  TextFormField(
                    controller: controller.usernameController,
                    validator: controller.validateUsername,
                    autocorrect: false,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.username],
                    decoration: InputDecoration(
                      labelText: 'Username'.tr,
                      prefixIcon: const Icon(Icons.alternate_email),
                    ),
                  ),
                  const SizedBox(height: 16),
                  PasswordField(
                    controller: controller,
                    textController: controller.passwordController,
                    label: 'Password'.tr,
                    validator: controller.validateLoginPassword,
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
                        : Text('Log in'.tr),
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

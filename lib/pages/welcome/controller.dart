import 'package:agros/classes/database/auth.dart';
import 'package:agros/classes/util/preferences.dart';
import 'package:agros/config/translation.dart';
import 'package:agros/main.dart';
import 'package:material_ui/material_ui.dart';

class WelcomeController extends ChangeNotifier {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();

  bool isLoading = false;
  bool obscurePassword = true;
  String? errorMessage;

  static final _usernamePattern = RegExp(r'^[A-Za-z0-9_]{3,30}$');
  static const minPasswordLength = 6;

  String get locale => TranslationService.instance.locale;

  Future<void> init() async {}

  void resetForm() {
    for (final c in [
      usernameController,
      passwordController,
      confirmPasswordController,
      firstNameController,
      lastNameController,
    ]) {
      c.clear();
    }
    obscurePassword = true;
    errorMessage = null;
    notifyListeners();
  }

  void toggleObscurePassword() {
    obscurePassword = !obscurePassword;
    notifyListeners();
  }

  Future<void> changeLanguage(String code) async {
    await Pref.locale.set(code);
    await TranslationService.instance.load(code);
    notifyListeners();
  }

  String? validateUsername(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return 'Enter your username'.tr;
    if (!_usernamePattern.hasMatch(value)) {
      return '3–30 characters: letters, numbers and _'.tr;
    }
    return null;
  }

  String? validateLoginPassword(String? v) {
    if (v == null || v.isEmpty) return 'Enter your password'.tr;
    return null;
  }

  String? validateNewPassword(String? v) {
    if (v == null || v.isEmpty) return 'Enter a password'.tr;
    if (v.length < minPasswordLength) return 'Use at least 6 characters'.tr;
    return null;
  }

  String? validateConfirmPassword(String? v) {
    if (v != passwordController.text) return 'Passwords do not match'.tr;
    return null;
  }

  String? validateName(String? v) {
    if ((v?.trim().length ?? 0) > 100) return 'Too long'.tr;
    return null;
  }

  Future<bool> login() => _run(
    () => Auth().login(
      username: usernameController.text,
      password: passwordController.text,
    ),
  );

  Future<bool> register() => _run(
    () => Auth().register(
      username: usernameController.text,
      password: passwordController.text,
      firstName: firstNameController.text,
      lastName: lastNameController.text,
    ),
  );

  Future<bool> _run(Future<void> Function() action) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AuthFailure catch (e) {
      errorMessage = e.message.tr;
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    super.dispose();
  }
}

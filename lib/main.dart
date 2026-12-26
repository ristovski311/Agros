import 'package:agros/classes/database/auth.dart';
import 'package:agros/classes/database/database.dart';
import 'package:agros/classes/util/current_user_controller.dart';
import 'package:agros/classes/util/preferences.dart';
import 'package:agros/config/theme.dart';
import 'package:agros/config/translation.dart';
import 'package:agros/pages/home/main_page.dart';
import 'package:agros/pages/welcome/main_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oktoast/oktoast.dart';

late CurrentUserController currentUser;

extension Translate on String {
  String get tr => TranslationService.instance.translate(this);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Preferences().init();
  await Database().init();
  await TranslationService.instance.load(Pref.locale.value);
  TranslationService.instance.addListener(_rebuildAllWidgets);
  await navigateToRootAndAuth();
}

void _rebuildAllWidgets() {
  void rebuild(Element element) {
    element.markNeedsBuild();
    element.visitChildren(rebuild);
  }

  WidgetsBinding.instance.rootElement?.visitChildren(rebuild);
}

Future<void> navigateToRootAndAuth() async {
  final (status, profile) = await Auth().resolve();
  if (profile != null) {
    currentUser = CurrentUserController(profile: profile);
    currentUser.load();
  }

  final Widget root = switch (status) {
    AuthStatus.unauthenticated => const WelcomeMainPage(),
    AuthStatus.active => const HomeMainPage(),
  };

  runApp(
    OKToast(
      key: UniqueKey(),
      child: MaterialApp(
        title: 'Agros',
        debugShowCheckedModeBanner: false,
        theme: generateGreenTheme,
        home: root,
      ),
    ),
  );
}

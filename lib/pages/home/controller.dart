import 'package:agros/classes/database/auth.dart';
import 'package:agros/main.dart';
import 'package:material_ui/material_ui.dart';

class HomeController extends ChangeNotifier {
  HomeController() {
    currentUser.addListener(notifyListeners);
  }

  Future<void> init() async {}

  Future<void> logout() => Auth().logout();

  @override
  void dispose() {
    currentUser.removeListener(notifyListeners);
    super.dispose();
  }
}

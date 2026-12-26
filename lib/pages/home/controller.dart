import 'package:agros/classes/database/auth.dart';
import 'package:agros/main.dart';
import 'package:material_ui/material_ui.dart';

enum HomePage { feed, messages, marketplace, profile }

class HomeController extends ChangeNotifier {
  HomePage page = HomePage.feed;

  HomeController() {
    currentUser.addListener(notifyListeners);
  }

  Future<void> init() async {}

  void selectPage(int index) {
    page = HomePage.values[index];
    notifyListeners();
  }

  Future<void> logout() => Auth().logout();

  @override
  void dispose() {
    currentUser.removeListener(notifyListeners);
    super.dispose();
  }
}

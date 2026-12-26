import 'package:agros/main.dart';
import 'package:agros/pages/feed/main_page.dart';
import 'package:agros/pages/home/components/home_navigation_bar.dart';
import 'package:agros/pages/home/controller.dart';
import 'package:agros/pages/marketplace/main_page.dart';
import 'package:agros/pages/messages/main_page.dart';
import 'package:agros/pages/profile/main_page.dart';
import 'package:material_ui/material_ui.dart';

class HomeMainPage extends StatefulWidget {
  const HomeMainPage({super.key});

  @override
  State<HomeMainPage> createState() => _HomeMainPageState();
}

class _HomeMainPageState extends State<HomeMainPage> {
  late final HomeController controller;

  @override
  void initState() {
    super.initState();
    controller = HomeController();
    controller.init();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    await controller.logout();
    await navigateToRootAndAuth();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Scaffold(
        extendBody: true,
        appBar: AppBar(
          title: const Text('Agros'),
          actions: [
            IconButton(
              tooltip: 'Log out'.tr,
              icon: const Icon(Icons.logout),
              onPressed: _logout,
            ),
          ],
        ),
        body: {
          HomePage.feed: const FeedMainPage(),
          HomePage.messages: const MessagesMainPage(),
          HomePage.marketplace: const MarketplaceMainPage(),
          HomePage.profile: const ProfileMainPage(),
        }[controller.page]!,
        bottomNavigationBar: HomeNavigationBar(controller: controller),
      ),
    );
  }
}

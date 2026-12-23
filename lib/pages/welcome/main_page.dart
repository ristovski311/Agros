import 'package:agros/config/translation.dart';
import 'package:agros/main.dart';
import 'package:agros/pages/welcome/components/feature_tile.dart';
import 'package:agros/pages/welcome/controller.dart';
import 'package:agros/pages/welcome/login_sheet.dart';
import 'package:agros/pages/welcome/register_sheet.dart';
import 'package:material_ui/material_ui.dart';

class WelcomeMainPage extends StatefulWidget {
  const WelcomeMainPage({super.key});

  @override
  State<WelcomeMainPage> createState() => _WelcomeMainPageState();
}

class _WelcomeMainPageState extends State<WelcomeMainPage> {
  late final WelcomeController controller;

  @override
  void initState() {
    super.initState();
    controller = WelcomeController();
    controller.init();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _openSheet(Widget Function() builder) async {
    controller.resetForm();
    final signedIn = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => builder(),
    );
    if (signedIn == true) await navigateToRootAndAuth();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Language'.tr,
            icon: const Icon(Icons.translate),
            initialValue: controller.locale,
            onSelected: controller.changeLanguage,
            itemBuilder: (_) => [
              for (final entry in TranslationService.supportedLocales.entries)
                PopupMenuItem(value: entry.key, child: Text(entry.value)),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Column(
                        children: [
                          Container(
                            width: 112,
                            height: 112,
                            decoration: BoxDecoration(
                              color: colors.primaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.agriculture,
                              size: 60,
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Agros',
                            style: text.displaySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colors.primary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'The social network for farmers'.tr,
                            textAlign: TextAlign.center,
                            style: text.titleMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),
                      Column(
                        children: [
                          FeatureTile(
                            icon: Icons.photo_camera_outlined,
                            title: 'Share your farm life'.tr,
                            subtitle:
                                'Post photos and updates from your fields'.tr,
                          ),
                          const SizedBox(height: 20),
                          FeatureTile(
                            icon: Icons.storefront_outlined,
                            title: 'Buy and sell'.tr,
                            subtitle:
                                'List produce, equipment and livestock'.tr,
                          ),
                          const SizedBox(height: 20),
                          FeatureTile(
                            icon: Icons.groups_outlined,
                            title: 'Connect with farmers'.tr,
                            subtitle:
                                'Chat, ask questions and share experience'.tr,
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            FilledButton(
                              onPressed: () => _openSheet(
                                () => RegisterSheet(controller: controller),
                              ),
                              child: Text('Create account'.tr),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: () => _openSheet(
                                () => LoginSheet(controller: controller),
                              ),
                              child: Text('Log in'.tr),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

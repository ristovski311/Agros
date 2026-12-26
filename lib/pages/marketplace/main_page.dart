import 'package:agros/components/action_button_layout.dart';
import 'package:agros/components/page_action_button.dart';
import 'package:agros/main.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oktoast/oktoast.dart';

class MarketplaceMainPage extends StatelessWidget {
  const MarketplaceMainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ActionButtonLayout(
      actionButton: PageActionButton(
        icon: Icons.sell_outlined,
        label: 'List an item'.tr,
        onPressed: () => showToast('Coming soon'.tr),
      ),
      child: Center(
        child: Text(
          'Marketplace'.tr,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
    );
  }
}

import 'package:agros/main.dart';
import 'package:agros/pages/profile/components/tag_picker.dart';
import 'package:agros/pages/profile/controller.dart';
import 'package:agros/pages/profile/country_sheet.dart';
import 'package:material_ui/material_ui.dart';

class EditProfileSheet extends StatefulWidget {
  final ProfileController controller;

  const EditProfileSheet({super.key, required this.controller});

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();

  ProfileController get controller => widget.controller;

  Future<void> _pickCountry() async {
    final code = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => CountrySheet(selected: controller.selectedCountry),
    );
    if (code != null) controller.selectCountry(code.isEmpty ? null : code);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Form(
          key: _formKey,
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final country = controller.selectedCountryData;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Edit profile'.tr, style: text.headlineSmall),
                  const SizedBox(height: 4),
                  Text(
                    'Tell other farmers who you are'.tr,
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    initialValue: controller.profile.username,
                    enabled: false,
                    decoration: InputDecoration(
                      labelText: 'Username'.tr,
                      helperText: 'Username cannot be changed'.tr,
                      prefixIcon: const Icon(Icons.alternate_email),
                      suffixIcon: const Icon(Icons.lock_outline),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: controller.firstNameController,
                          validator: controller.validateName,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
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
                          textInputAction: TextInputAction.done,
                          decoration: InputDecoration(
                            labelText: 'Last name'.tr,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: _pickCountry,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Country'.tr,
                        prefixIcon: const Icon(Icons.public),
                        suffixIcon: const Icon(Icons.expand_more),
                      ),
                      child: Text(
                        country == null
                            ? 'Not set'.tr
                            : '${country.flag}  ${country.name.tr}',
                        style: text.bodyLarge?.copyWith(
                          color: country == null
                              ? colorScheme.onSurfaceVariant
                              : colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  TagPicker(controller: controller),
                  const SizedBox(height: 24),
                  FilledButton(onPressed: _submit, child: Text('Save'.tr)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

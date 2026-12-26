import 'package:agros/classes/models/country.dart';
import 'package:agros/main.dart';
import 'package:material_ui/material_ui.dart';

class CountrySheet extends StatefulWidget {
  final String? selected;

  const CountrySheet({super.key, required this.selected});

  @override
  State<CountrySheet> createState() => _CountrySheetState();
}

class _CountrySheetState extends State<CountrySheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Country> get _countries {
    final query = _query.trim().toLowerCase();
    final list = Country.all
        .where(
          (c) =>
              query.isEmpty ||
              c.name.tr.toLowerCase().contains(query) ||
              c.name.toLowerCase().contains(query),
        )
        .toList();
    list.sort((a, b) => a.name.tr.compareTo(b.name.tr));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final countries = _countries;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Select country'.tr,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'Search'.tr,
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                itemCount: countries.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: 2),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return ListTile(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      leading: const Icon(Icons.public_off_outlined),
                      title: Text('No country'.tr),
                      selected: widget.selected == null,
                      onTap: () => Navigator.pop(context, ''),
                    );
                  }
                  final country = countries[index - 1];
                  final isSelected = country.code == widget.selected;
                  return ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    selected: isSelected,
                    selectedTileColor: colorScheme.primary.withValues(
                      alpha: 0.1,
                    ),
                    leading: Text(
                      country.flag,
                      style: const TextStyle(fontSize: 24),
                    ),
                    title: Text(country.name.tr),
                    trailing: isSelected
                        ? Icon(Icons.check, color: colorScheme.primary)
                        : null,
                    onTap: () => Navigator.pop(context, country.code),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

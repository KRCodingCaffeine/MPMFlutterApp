import 'package:flutter/material.dart';
import 'package:mpm/view/Matrimonial/matrimonial_store.dart';
import 'package:mpm/view/Matrimonial/matrimonial_theme.dart';

class MatrimonialPreferencesView extends StatefulWidget {
  const MatrimonialPreferencesView({super.key});

  @override
  State<MatrimonialPreferencesView> createState() => _MatrimonialPreferencesViewState();
}

class _MatrimonialPreferencesViewState extends State<MatrimonialPreferencesView> {
  final _ageMin = TextEditingController();
  final _ageMax = TextEditingController();
  final _heightMin = TextEditingController();
  final _heightMax = TextEditingController();
  final _college = TextEditingController();
  final _maternalSurname = TextEditingController();
  final _maternalPlace = TextEditingController();
  final _paternal = TextEditingController();
  String _handicap = 'any';
  bool _requireCollege = false;
  bool _businessOnly = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final prefs = MatrimonialStore.instance.preferences;
    _ageMin.text = '${prefs['age_min'] ?? ''}';
    _ageMax.text = '${prefs['age_max'] ?? ''}';
    _heightMin.text = '${prefs['height_in_min'] ?? ''}';
    _heightMax.text = '${prefs['height_in_max'] ?? ''}';
    _college.text = '${prefs['college_name'] ?? ''}';
    _maternalSurname.text = '${prefs['maternal_surname'] ?? ''}';
    _maternalPlace.text = '${prefs['maternal_place'] ?? ''}';
    _paternal.text = '${prefs['paternal_text'] ?? ''}';
    _handicap = '${prefs['handicap_filter'] ?? 'any'}';
    _requireCollege = '${prefs['require_college_name']}' == '1' || prefs['require_college_name'] == true;
    _businessOnly = '${prefs['business_only']}' == '1' || prefs['business_only'] == true;
  }

  @override
  void dispose() {
    _ageMin.dispose();
    _ageMax.dispose();
    _heightMin.dispose();
    _heightMax.dispose();
    _college.dispose();
    _maternalSurname.dispose();
    _maternalPlace.dispose();
    _paternal.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final error = await MatrimonialStore.instance.savePreferences({
      'age_min': _ageMin.text.trim(),
      'age_max': _ageMax.text.trim(),
      'height_in_min': _heightMin.text.trim(),
      'height_in_max': _heightMax.text.trim(),
      'college_name': _college.text.trim(),
      'require_college_name': _requireCollege ? '1' : '0',
      'handicap_filter': _handicap,
      'maternal_surname': _maternalSurname.text.trim(),
      'maternal_place': _maternalPlace.text.trim(),
      'paternal_text': _paternal.text.trim(),
      'business_only': _businessOnly ? '1' : '0',
    });
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Preferences saved')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MatrimonialScaffold(
      title: 'Partner preferences',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'These defaults apply when you browse. Filters on search do not save until you tap Save here.',
            style: TextStyle(color: MatrimonialColors.muted, height: 1.4),
          ),
          const SizedBox(height: 16),
          _field(_ageMin, 'Minimum age'),
          _field(_ageMax, 'Maximum age'),
          _field(_heightMin, 'Minimum height (inches)'),
          _field(_heightMax, 'Maximum height (inches)'),
          _field(_college, 'College name'),
          SwitchListTile(
            value: _requireCollege,
            onChanged: (value) => setState(() => _requireCollege = value),
            title: const Text('Require college name on education'),
            contentPadding: EdgeInsets.zero,
          ),
          SwitchListTile(
            value: _businessOnly,
            onChanged: (value) => setState(() => _businessOnly = value),
            title: const Text('Business occupation only'),
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: 8),
          const Text('Handicap', style: TextStyle(fontWeight: FontWeight.w600)),
          Wrap(
            spacing: 8,
            children: [
              for (final item in const [
                ('any', 'Any'),
                ('no_handicap', 'No handicap'),
                ('handicap_ok', 'Handicap OK'),
              ])
                ChoiceChip(
                  label: Text(item.$2),
                  selected: _handicap == item.$1,
                  onSelected: (_) => setState(() => _handicap = item.$1),
                ),
            ],
          ),
          const SizedBox(height: 12),
          _field(_maternalSurname, 'Maternal surname (Nanihal)'),
          _field(_maternalPlace, 'Maternal native place'),
          _field(_paternal, 'Paternal surname / native place'),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _saving ? null : _save,
            style: FilledButton.styleFrom(
              backgroundColor: MatrimonialColors.primary,
              minimumSize: const Size.fromHeight(48),
            ),
            child: Text(_saving ? 'Saving...' : 'Save preferences'),
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController controller, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        decoration: matrimonialFieldDecoration(label),
      ),
    );
  }
}

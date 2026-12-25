import 'package:flutter/material.dart';
import 'package:mpm/view/Matrimonial/matrimonial_filter_sheet.dart';
import 'package:mpm/view/Matrimonial/matrimonial_store.dart';
import 'package:mpm/view/Matrimonial/matrimonial_theme.dart';

class MatrimonialPreferencesView extends StatefulWidget {
  const MatrimonialPreferencesView({super.key});

  @override
  State<MatrimonialPreferencesView> createState() => _MatrimonialPreferencesViewState();
}

class _MatrimonialPreferencesViewState extends State<MatrimonialPreferencesView> {
  late MatrimonialSearchFilters _filters;
  late final TextEditingController _college;
  late final TextEditingController _maternalSurname;
  late final TextEditingController _maternalPlace;
  late final TextEditingController _paternalSurname;
  late final TextEditingController _paternalPlace;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final prefs = MatrimonialStore.instance.preferences;
    _filters = MatrimonialSearchFilters(
      ageMin: int.tryParse('${prefs['age_min'] ?? ''}') ?? 21,
      ageMax: int.tryParse('${prefs['age_max'] ?? ''}') ?? 40,
      heightMin: int.tryParse('${prefs['height_in_min'] ?? ''}') ?? 58,
      heightMax: int.tryParse('${prefs['height_in_max'] ?? ''}') ?? 76,
      college: '${prefs['college_name'] ?? ''}' == 'null' ? '' : '${prefs['college_name'] ?? ''}',
      maternalSurname: '${prefs['maternal_surname'] ?? ''}' == 'null' ? '' : '${prefs['maternal_surname'] ?? ''}',
      maternalPlace: '${prefs['maternal_place'] ?? ''}' == 'null' ? '' : '${prefs['maternal_place'] ?? ''}',
      paternalSurname: '${prefs['paternal_text'] ?? ''}' == 'null' ? '' : '${prefs['paternal_text'] ?? ''}',
      paternalPlace: '${prefs['paternal_place'] ?? ''}' == 'null' ? '' : '${prefs['paternal_place'] ?? ''}',
      paternalText: '${prefs['paternal_text'] ?? ''}' == 'null' ? '' : '${prefs['paternal_text'] ?? ''}',
      handicap: '${prefs['handicap_filter'] ?? 'any'}',
      requireCollege: '${prefs['require_college_name']}' == '1' || prefs['require_college_name'] == true,
      businessOnly: '${prefs['business_only']}' == '1' || prefs['business_only'] == true,
      maritalStatusIds: matrimonialPrefIds(prefs['marital_statuses'], 'marital_status_id'),
      complexionIds: matrimonialPrefIds(prefs['complexions'], 'complexion_id'),
      bodyTypeIds: matrimonialPrefIds(prefs['body_types'], 'body_type_id'),
      occupationTypeIds: matrimonialPrefIds(prefs['occupation_types'], 'occupation_type_id'),
      qualificationIds: matrimonialPrefIds(prefs['qualifications'], 'qualification_id'),
    );
    _college = TextEditingController(text: _filters.college);
    _maternalSurname = TextEditingController(text: _filters.maternalSurname);
    _maternalPlace = TextEditingController(text: _filters.maternalPlace);
    _paternalSurname = TextEditingController(
      text: _filters.paternalSurname.isNotEmpty ? _filters.paternalSurname : _filters.paternalText,
    );
    _paternalPlace = TextEditingController(text: _filters.paternalPlace);
  }

  @override
  void dispose() {
    _college.dispose();
    _maternalSurname.dispose();
    _maternalPlace.dispose();
    _paternalSurname.dispose();
    _paternalPlace.dispose();
    super.dispose();
  }

  void _toggle(List<int> selected, int id) {
    setState(() {
      if (selected.contains(id)) {
        selected.remove(id);
      } else {
        selected.add(id);
      }
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    _filters.college = _college.text.trim();
    _filters.maternalSurname = _maternalSurname.text.trim();
    _filters.maternalPlace = _maternalPlace.text.trim();
    _filters.paternalSurname = _paternalSurname.text.trim();
    _filters.paternalPlace = _paternalPlace.text.trim();
    _filters.paternalText = _paternalSurname.text.trim();
    final error = await MatrimonialStore.instance.savePreferences({
      'age_min': '${_filters.ageMin}',
      'age_max': '${_filters.ageMax}',
      'height_in_min': '${_filters.heightMin}',
      'height_in_max': '${_filters.heightMax}',
      'college_name': _filters.college,
      'require_college_name': _filters.requireCollege ? '1' : '0',
      'handicap_filter': _filters.handicap,
      'maternal_surname': _filters.maternalSurname,
      'maternal_place': _filters.maternalPlace,
      'paternal_text': _filters.paternalSurname,
      'paternal_surname': _filters.paternalSurname,
      'paternal_place': _filters.paternalPlace,
      'business_only': _filters.businessOnly ? '1' : '0',
      'marital_status_ids': _filters.maritalStatusIds,
      'complexion_ids': _filters.complexionIds,
      'body_type_ids': _filters.bodyTypeIds,
      'occupation_type_ids': _filters.occupationTypeIds,
      'qualification_ids': _filters.qualificationIds,
    });
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? 'Preferences saved'),
        backgroundColor: error == null ? MatrimonialColors.success : MatrimonialColors.danger,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MatrimonialScaffold(
      title: 'Partner preferences',
      body: ListView(
        padding: EdgeInsets.fromLTRB(8, 12, 8, 24 + MediaQuery.viewInsetsOf(context).bottom),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Text(
              'These defaults apply when you browse. Search filters can narrow results without changing these saved preferences.',
              style: TextStyle(color: MatrimonialColors.muted, height: 1.4),
            ),
          ),
          _rangeCard(
            title: 'Age',
            values: RangeValues(_filters.ageMin.toDouble(), _filters.ageMax.toDouble()),
            min: 18,
            max: 50,
            labels: '${_filters.ageMin} yrs  -  ${_filters.ageMax} yrs',
            onChanged: (values) {
              setState(() {
                _filters.ageMin = values.start.round();
                _filters.ageMax = values.end.round();
              });
            },
          ),
          _rangeCard(
            title: 'Height',
            values: RangeValues(_filters.heightMin.toDouble(), _filters.heightMax.toDouble()),
            min: 48,
            max: 84,
            labels: '${matrimonialHeightLabel(_filters.heightMin)}  -  ${matrimonialHeightLabel(_filters.heightMax)}',
            onChanged: (values) {
              setState(() {
                _filters.heightMin = values.start.round();
                _filters.heightMax = values.end.round();
              });
            },
          ),
          _choiceCard(
            title: 'Handicap',
            child: Wrap(
              spacing: 8,
              children: [
                for (final item in const [
                  ('any', 'Any'),
                  ('no_handicap', 'No handicap'),
                  ('handicap_ok', 'Handicap OK'),
                ])
                  ChoiceChip(
                    label: Text(item.$2),
                    selected: _filters.handicap == item.$1,
                    selectedColor: MatrimonialColors.primaryTint,
                    labelStyle: TextStyle(
                      color: _filters.handicap == item.$1 ? MatrimonialColors.primary : MatrimonialColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                    side: const BorderSide(color: MatrimonialColors.border),
                    onSelected: (_) => setState(() => _filters.handicap = item.$1),
                  ),
              ],
            ),
          ),
          _lookupSection('Marital status', 'marital_statuses', _filters.maritalStatusIds),
          _lookupSection('Complexion', 'complexions', _filters.complexionIds),
          _lookupSection('Body type', 'body_types', _filters.bodyTypeIds),
          _lookupSection('Occupation', 'occupation_types', _filters.occupationTypeIds),
          _lookupSection('Education', 'qualifications', _filters.qualificationIds),
          _choiceCard(
            title: 'Education details',
            child: Column(
              children: [
                TextField(controller: _college, decoration: matrimonialFieldDecoration('College name')),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _filters.requireCollege,
                  activeColor: MatrimonialColors.primary,
                  title: const Text('Require college name on education'),
                  onChanged: (value) => setState(() => _filters.requireCollege = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _filters.businessOnly,
                  activeColor: MatrimonialColors.primary,
                  title: const Text('Business occupation only'),
                  onChanged: (value) => setState(() => _filters.businessOnly = value),
                ),
              ],
            ),
          ),
          _choiceCard(
            title: 'Family',
            child: Column(
              children: [
                const Text(
                  'Profiles whose name, paternal surname, or maternal surname matches are skipped.',
                  style: TextStyle(fontSize: 12, color: MatrimonialColors.muted, height: 1.35),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _maternalSurname,
                  decoration: matrimonialFieldDecoration('Maternal surname (Nanihal)'),
                  scrollPadding: const EdgeInsets.only(bottom: 140),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _maternalPlace,
                  decoration: matrimonialFieldDecoration('Maternal native place'),
                  scrollPadding: const EdgeInsets.only(bottom: 140),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _paternalSurname,
                  decoration: matrimonialFieldDecoration('Paternal surname'),
                  scrollPadding: const EdgeInsets.only(bottom: 140),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _paternalPlace,
                  decoration: matrimonialFieldDecoration('Paternal native place'),
                  scrollPadding: const EdgeInsets.only(bottom: 140),
                ),
              ],
            ),
          ),
        ],
      ),
      bottom: Material(
        color: Colors.white,
        elevation: 8,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: FilledButton(
              onPressed: _saving ? null : _save,
              style: MatrimonialColors.primaryButton,
              child: Text(_saving ? 'Saving...' : 'Save preferences'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _rangeCard({
    required String title,
    required RangeValues values,
    required double min,
    required double max,
    required String labels,
    required ValueChanged<RangeValues> onChanged,
  }) {
    return _choiceCard(
      title: title,
      child: Column(
        children: [
          RangeSlider(
            values: values,
            min: min,
            max: max,
            divisions: (max - min).round(),
            activeColor: MatrimonialColors.primary,
            onChanged: onChanged,
          ),
          Text(labels, style: const TextStyle(color: MatrimonialColors.muted, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _choiceCard({required String title, required Widget child}) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: MatrimonialColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }

  Widget _lookupSection(String title, String lookupKey, List<int> selected) {
    final rows = matrimonialLookupRows(lookupKey);
    if (rows.isEmpty) return const SizedBox.shrink();
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: MatrimonialColors.border),
      ),
      child: ExpansionTile(
        initiallyExpanded: true,
        backgroundColor: Colors.white,
        collapsedBackgroundColor: Colors.white,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        children: [
          for (final row in rows)
            CheckboxListTile(
              value: selected.contains(int.tryParse('${row['id']}') ?? -1),
              activeColor: MatrimonialColors.primary,
              title: Text(matrimonialLookupLabel(row)),
              controlAffinity: ListTileControlAffinity.trailing,
              onChanged: (_) {
                final id = int.tryParse('${row['id']}') ?? 0;
                if (id > 0) _toggle(selected, id);
              },
            ),
        ],
      ),
    );
  }
}

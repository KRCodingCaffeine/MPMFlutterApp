import 'package:flutter/material.dart';
import 'package:mpm/view/Matrimonial/matrimonial_store.dart';
import 'package:mpm/view/Matrimonial/matrimonial_theme.dart';

class MatrimonialSearchFilters {
  MatrimonialSearchFilters({
    this.ageMin = 21,
    this.ageMax = 40,
    this.heightMin = 58,
    this.heightMax = 76,
    this.college = '',
    this.maternalSurname = '',
    this.maternalPlace = '',
    this.paternalSurname = '',
    this.paternalPlace = '',
    this.paternalText = '',
    this.handicap = 'any',
    this.requireCollege = false,
    this.businessOnly = false,
    List<int>? maritalStatusIds,
    List<int>? complexionIds,
    List<int>? bodyTypeIds,
    List<int>? occupationTypeIds,
    List<int>? qualificationIds,
  })  : maritalStatusIds = maritalStatusIds ?? <int>[],
        complexionIds = complexionIds ?? <int>[],
        bodyTypeIds = bodyTypeIds ?? <int>[],
        occupationTypeIds = occupationTypeIds ?? <int>[],
        qualificationIds = qualificationIds ?? <int>[];

  int ageMin;
  int ageMax;
  int heightMin;
  int heightMax;
  String college;
  String maternalSurname;
  String maternalPlace;
  String paternalSurname;
  String paternalPlace;
  String paternalText;
  String handicap;
  bool requireCollege;
  bool businessOnly;
  List<int> maritalStatusIds;
  List<int> complexionIds;
  List<int> bodyTypeIds;
  List<int> occupationTypeIds;
  List<int> qualificationIds;

  bool get hasFilters {
    return ageMin != 21 ||
        ageMax != 40 ||
        heightMin != 58 ||
        heightMax != 76 ||
        college.trim().isNotEmpty ||
        maternalSurname.trim().isNotEmpty ||
        maternalPlace.trim().isNotEmpty ||
        paternalSurname.trim().isNotEmpty ||
        paternalPlace.trim().isNotEmpty ||
        paternalText.trim().isNotEmpty ||
        handicap != 'any' ||
        requireCollege ||
        businessOnly ||
        maritalStatusIds.isNotEmpty ||
        complexionIds.isNotEmpty ||
        bodyTypeIds.isNotEmpty ||
        occupationTypeIds.isNotEmpty ||
        qualificationIds.isNotEmpty;
  }

  Map<String, dynamic> toQuery() {
    return {
      'age_min': '$ageMin',
      'age_max': '$ageMax',
      'height_in_min': '$heightMin',
      'height_in_max': '$heightMax',
      if (college.trim().isNotEmpty) 'college_name': college.trim(),
      if (maternalSurname.trim().isNotEmpty) 'maternal_surname': maternalSurname.trim(),
      if (maternalPlace.trim().isNotEmpty) 'maternal_place': maternalPlace.trim(),
      if (paternalSurname.trim().isNotEmpty) 'paternal_surname': paternalSurname.trim(),
      if (paternalPlace.trim().isNotEmpty) 'paternal_place': paternalPlace.trim(),
      if (paternalSurname.trim().isNotEmpty) 'paternal_text': paternalSurname.trim(),
      if (handicap != 'any') 'handicap_filter': handicap,
      if (requireCollege) 'require_college_name': '1',
      if (businessOnly) 'business_only': '1',
      if (maritalStatusIds.isNotEmpty) 'marital_status_ids': maritalStatusIds,
      if (complexionIds.isNotEmpty) 'complexion_ids': complexionIds,
      if (bodyTypeIds.isNotEmpty) 'body_type_ids': bodyTypeIds,
      if (occupationTypeIds.isNotEmpty) 'occupation_type_ids': occupationTypeIds,
      if (qualificationIds.isNotEmpty) 'qualification_ids': qualificationIds,
    };
  }

  Map<String, dynamic> toLocalMap() {
    return {
      'age_min': ageMin,
      'age_max': ageMax,
      'height_in_min': heightMin,
      'height_in_max': heightMax,
      'college_name': college.trim(),
      'maternal_surname': maternalSurname.trim(),
      'maternal_place': maternalPlace.trim(),
      'paternal_surname': paternalSurname.trim().isNotEmpty ? paternalSurname.trim() : paternalText.trim(),
      'paternal_place': paternalPlace.trim(),
      'handicap_filter': handicap,
      'require_college_name': requireCollege,
      'business_only': businessOnly,
      'marital_status_ids': maritalStatusIds,
      'complexion_ids': complexionIds,
      'body_type_ids': bodyTypeIds,
      'occupation_type_ids': occupationTypeIds,
      'qualification_ids': qualificationIds,
    };
  }

  MatrimonialSearchFilters copy() {
    return MatrimonialSearchFilters(
      ageMin: ageMin,
      ageMax: ageMax,
      heightMin: heightMin,
      heightMax: heightMax,
      college: college,
      maternalSurname: maternalSurname,
      maternalPlace: maternalPlace,
      paternalSurname: paternalSurname,
      paternalPlace: paternalPlace,
      paternalText: paternalSurname.isNotEmpty ? paternalSurname : paternalText,
      handicap: handicap,
      requireCollege: requireCollege,
      businessOnly: businessOnly,
      maritalStatusIds: List<int>.from(maritalStatusIds),
      complexionIds: List<int>.from(complexionIds),
      bodyTypeIds: List<int>.from(bodyTypeIds),
      occupationTypeIds: List<int>.from(occupationTypeIds),
      qualificationIds: List<int>.from(qualificationIds),
    );
  }

  static MatrimonialSearchFilters cleared() => MatrimonialSearchFilters();
}

String matrimonialLookupLabel(Map row) {
  for (final key in ['label', 'marital_status', 'qualification', 'name', 'city_name']) {
    final value = '${row[key] ?? ''}'.trim();
    if (value.isNotEmpty && value != 'null') return value;
  }
  return '';
}

List<Map<String, dynamic>> matrimonialLookupRows(String key) {
  final rows = MatrimonialStore.instance.lookups[key];
  if (rows is! List) return const [];
  return rows.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList();
}

List<int> matrimonialPrefIds(dynamic rows, String key) {
  if (rows is! List) return <int>[];
  return rows
      .whereType<Map>()
      .map((item) => int.tryParse('${item[key] ?? item['id'] ?? ''}') ?? 0)
      .where((id) => id > 0)
      .toList();
}

String matrimonialHeightLabel(int inches) {
  final feet = inches ~/ 12;
  final remain = inches % 12;
  return "$feet'$remain\"";
}

Future<MatrimonialSearchFilters?> showMatrimonialFilterSheet(
  BuildContext context, {
  required MatrimonialSearchFilters initial,
}) {
  return showModalBottomSheet<MatrimonialSearchFilters>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => MatrimonialFilterSheet(initial: initial),
  );
}

class MatrimonialFilterSheet extends StatefulWidget {
  const MatrimonialFilterSheet({super.key, required this.initial});

  final MatrimonialSearchFilters initial;

  @override
  State<MatrimonialFilterSheet> createState() => _MatrimonialFilterSheetState();
}

class _MatrimonialFilterSheetState extends State<MatrimonialFilterSheet> {
  late MatrimonialSearchFilters _filters;
  late final TextEditingController _college;
  late final TextEditingController _maternalSurname;
  late final TextEditingController _maternalPlace;
  late final TextEditingController _paternalSurname;
  late final TextEditingController _paternalPlace;
  final FocusNode _maternalSurnameFocus = FocusNode();
  final FocusNode _maternalPlaceFocus = FocusNode();
  final FocusNode _paternalSurnameFocus = FocusNode();
  final FocusNode _paternalPlaceFocus = FocusNode();
  final GlobalKey _familyKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _filters = widget.initial.copy();
    _college = TextEditingController(text: _filters.college);
    _maternalSurname = TextEditingController(text: _filters.maternalSurname);
    _maternalPlace = TextEditingController(text: _filters.maternalPlace);
    _paternalSurname = TextEditingController(
      text: _filters.paternalSurname.isNotEmpty ? _filters.paternalSurname : _filters.paternalText,
    );
    _paternalPlace = TextEditingController(text: _filters.paternalPlace);
    for (final node in [_maternalSurnameFocus, _maternalPlaceFocus, _paternalSurnameFocus, _paternalPlaceFocus]) {
      node.addListener(_scrollFamilyIntoView);
    }
  }

  void _scrollFamilyIntoView() {
    if (!_maternalSurnameFocus.hasFocus &&
        !_maternalPlaceFocus.hasFocus &&
        !_paternalSurnameFocus.hasFocus &&
        !_paternalPlaceFocus.hasFocus) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final familyContext = _familyKey.currentContext;
      if (familyContext == null) return;
      Scrollable.ensureVisible(
        familyContext,
        duration: const Duration(milliseconds: 250),
        alignment: 0.05,
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _college.dispose();
    _maternalSurname.dispose();
    _maternalPlace.dispose();
    _paternalSurname.dispose();
    _paternalPlace.dispose();
    _maternalSurnameFocus.dispose();
    _maternalPlaceFocus.dispose();
    _paternalSurnameFocus.dispose();
    _paternalPlaceFocus.dispose();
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

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: DraggableScrollableSheet(
      expand: false,
      initialChildSize: keyboard > 0 ? 0.96 : 0.88,
      minChildSize: 0.55,
      maxChildSize: 0.98,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text('Filters', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    ),
                    if (_filters.hasFilters)
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _filters = MatrimonialSearchFilters.cleared();
                            _college.clear();
                            _maternalSurname.clear();
                            _maternalPlace.clear();
                            _paternalSurname.clear();
                            _paternalPlace.clear();
                          });
                        },
                        child: const Text('Clear All', style: TextStyle(fontSize: 14, color: MatrimonialColors.primary)),
                      ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  children: [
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
                          TextField(
                            controller: _college,
                            decoration: matrimonialFieldDecoration('College name'),
                            scrollPadding: const EdgeInsets.only(bottom: 140),
                            onChanged: (value) => _filters.college = value,
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: _filters.requireCollege,
                            activeColor: MatrimonialColors.primary,
                            title: const Text('Require college name'),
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
                    KeyedSubtree(
                      key: _familyKey,
                      child: _choiceCard(
                      title: 'Family',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Profiles whose name, paternal surname, or maternal surname matches are skipped.',
                            style: TextStyle(fontSize: 12, color: MatrimonialColors.muted, height: 1.35),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _maternalSurname,
                            focusNode: _maternalSurnameFocus,
                            decoration: matrimonialFieldDecoration('Maternal surname'),
                            scrollPadding: const EdgeInsets.only(bottom: 160),
                            onChanged: (value) => _filters.maternalSurname = value,
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _maternalPlace,
                            focusNode: _maternalPlaceFocus,
                            decoration: matrimonialFieldDecoration('Maternal native place'),
                            scrollPadding: const EdgeInsets.only(bottom: 160),
                            onChanged: (value) => _filters.maternalPlace = value,
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _paternalSurname,
                            focusNode: _paternalSurnameFocus,
                            decoration: matrimonialFieldDecoration('Paternal surname'),
                            scrollPadding: const EdgeInsets.only(bottom: 160),
                            onChanged: (value) {
                              _filters.paternalSurname = value;
                              _filters.paternalText = value;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _paternalPlace,
                            focusNode: _paternalPlaceFocus,
                            decoration: matrimonialFieldDecoration('Paternal native place'),
                            scrollPadding: const EdgeInsets.only(bottom: 160),
                            onChanged: (value) => _filters.paternalPlace = value,
                          ),
                        ],
                      ),
                    ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        _filters.college = _college.text;
                        _filters.maternalSurname = _maternalSurname.text;
                        _filters.maternalPlace = _maternalPlace.text;
                        _filters.paternalSurname = _paternalSurname.text;
                        _filters.paternalPlace = _paternalPlace.text;
                        _filters.paternalText = _paternalSurname.text;
                        Navigator.pop(context, _filters);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: MatrimonialColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Apply Filters', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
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
            labels: RangeLabels(values.start.round().toString(), values.end.round().toString()),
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

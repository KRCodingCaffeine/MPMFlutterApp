import 'package:flutter/material.dart';
import 'package:mpm/view/Matrimonial/Biodata/biodata_fields.dart';
import 'package:mpm/view/Matrimonial/Biodata/biodata_relative_card.dart';
import 'package:mpm/view/Matrimonial/matrimonial_store.dart';
import 'package:mpm/view/Matrimonial/matrimonial_theme.dart';

class MatrimonialChachaView extends StatefulWidget {
  const MatrimonialChachaView({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  final List<BiodataRelative> initial;
  final ValueChanged<List<BiodataRelative>> onChanged;

  @override
  State<MatrimonialChachaView> createState() => _MatrimonialChachaViewState();
}

class _ChachaEditors {
  _ChachaEditors(BiodataRelative data)
      : relation = data.relation,
        name = TextEditingController(text: data.name),
        location = TextEditingController(text: data.location),
        mobile = TextEditingController(text: data.mobile),
        occupation = TextEditingController(text: data.occupation),
        spouseName = TextEditingController(text: data.spouseName),
        spouseLocation = TextEditingController(text: data.spouseLocation),
        spouseMobile = TextEditingController(text: data.spouseMobile);

  String relation;
  final TextEditingController name;
  final TextEditingController location;
  final TextEditingController mobile;
  final TextEditingController occupation;
  final TextEditingController spouseName;
  final TextEditingController spouseLocation;
  final TextEditingController spouseMobile;

  BiodataRelative toRelative() {
    return BiodataRelative(
      relation: relation,
      name: name.text.trim(),
      location: location.text.trim(),
      mobile: mobile.text.trim(),
      occupation: occupation.text.trim(),
      spouseName: spouseName.text.trim(),
      spouseLocation: spouseLocation.text.trim(),
      spouseMobile: spouseMobile.text.trim(),
    );
  }

  void dispose() {
    name.dispose();
    location.dispose();
    mobile.dispose();
    occupation.dispose();
    spouseName.dispose();
    spouseLocation.dispose();
    spouseMobile.dispose();
  }
}

class _MatrimonialChachaViewState extends State<MatrimonialChachaView> {
  static const _relations = ['Tauji', 'Chachaji', 'Bhuaji'];
  static const _colors = [MatrimonialColors.primaryTint, Colors.white, MatrimonialColors.accentTint];

  late final List<_ChachaEditors> _people;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    final source = widget.initial.isEmpty
        ? [
            BiodataRelative(relation: 'Tauji'),
            BiodataRelative(relation: 'Bhuaji'),
            BiodataRelative(relation: 'Bhuaji'),
          ]
        : widget.initial;
    _people = source.map(_ChachaEditors.new).toList();
    for (final person in _people) {
      for (final controller in [
        person.name,
        person.location,
        person.mobile,
        person.occupation,
        person.spouseName,
        person.spouseLocation,
        person.spouseMobile,
      ]) {
        controller.addListener(_emit);
      }
    }
  }

  void _emit() {
    if (_closed) return;
    widget.onChanged(_people.map((person) => person.toRelative()).toList());
  }

  @override
  void dispose() {
    _closed = true;
    for (final person in _people) {
      person.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < _people.length; index++) ...[
          if (index > 0) BiodataFields.groupDivider(),
          BiodataRelativeCard(
            index: index,
            relation: _people[index].relation,
            relations: _relations,
            onRelation: (value) => setState(() {
              _people[index].relation = value;
              _emit();
            }),
            name: _people[index].name,
            location: _people[index].location,
            mobile: _people[index].mobile,
            occupation: _people[index].occupation,
            spouseName: _people[index].spouseName,
            spouseLocation: _people[index].spouseLocation,
            spouseMobile: _people[index].spouseMobile,
            background: _colors[index % _colors.length],
            maleNameLabel: _people[index].relation.toLowerCase().contains('bhua')
                ? null
                : "${_people[index].relation.toUpperCase()}'S FIRST NAME ONLY",
          ),
        ],
      ],
    );
  }
}

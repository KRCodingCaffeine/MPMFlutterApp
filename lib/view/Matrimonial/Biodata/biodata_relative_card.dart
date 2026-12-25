import 'package:flutter/material.dart';
import 'package:mpm/view/Matrimonial/Biodata/biodata_fields.dart';
import 'package:mpm/view/Matrimonial/matrimonial_theme.dart';

class BiodataRelativeCard extends StatelessWidget {
  const BiodataRelativeCard({
    super.key,
    required this.index,
    required this.relation,
    required this.relations,
    required this.onRelation,
    required this.name,
    required this.location,
    required this.mobile,
    required this.occupation,
    required this.spouseName,
    required this.spouseLocation,
    required this.spouseMobile,
    required     this.background,
    this.maleNameLabel,
    this.emptyNameLabel = 'Name',
  });

  final int index;
  final String relation;
  final List<String> relations;
  final ValueChanged<String> onRelation;
  final TextEditingController name;
  final TextEditingController location;
  final TextEditingController mobile;
  final TextEditingController occupation;
  final TextEditingController spouseName;
  final TextEditingController spouseLocation;
  final TextEditingController spouseMobile;
  final Color background;
  final String? maleNameLabel;
  final String emptyNameLabel;

  bool get _female {
    final value = relation.toLowerCase();
    return value.contains('sister') || value.contains('bhua') || value.contains('masi');
  }

  String get _who {
    final value = relation.trim();
    return value.isEmpty ? '' : value.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final who = _who;
    final nameLabel = who.isEmpty
        ? emptyNameLabel
        : _female
            ? "$who's Full Name"
            : (maleNameLabel ?? "$who's Name");
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MatrimonialColors.border),
      ),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _gap(BiodataFields.dropdown(
            id: 'relation-$index',
            labelText: 'Relation',
            value: relation,
            items: relations,
            hint: 'Select Relation',
            onChanged: onRelation,
          )),
          _gap(BiodataFields.textField(labelText: nameLabel, controller: name)),
          _gap(BiodataFields.textField(
            labelText: who.isEmpty ? 'Location' : "$who's Location",
            controller: location,
          )),
          _gap(BiodataFields.phoneField(
            labelText: who.isEmpty ? 'Phone Number' : "$who's Phone Number",
            controller: mobile,
          )),
          _gap(BiodataFields.textField(
            labelText: who.isEmpty ? 'Occupation' : "$who's Occupation",
            controller: occupation,
          )),
          if (_female) ...[
            _gap(BiodataFields.textField(
              labelText: who.isEmpty ? "If Married, Spouse's Full Name" : "If Married, $who's Husband's Full Name",
              controller: spouseName,
            )),
            _gap(BiodataFields.textField(
              labelText: who.isEmpty ? "Spouse's Location" : "$who's Husband's Location",
              controller: spouseLocation,
            )),
            _gap(BiodataFields.phoneField(
              labelText: who.isEmpty ? "Spouse's Phone Number" : "$who's Husband's Phone Number",
              controller: spouseMobile,
            )),
          ] else
            _gap(BiodataFields.textField(
              labelText: who.isEmpty ? "If Married, Spouse's Name" : "If Married, $who's Wife's Name",
              controller: spouseName,
            )),
        ],
      ),
    );
  }

  Widget _gap(Widget child) {
    return Padding(padding: const EdgeInsets.only(bottom: 14), child: child);
  }
}

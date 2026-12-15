import 'package:flutter/material.dart';
import 'package:mpm/view/Matrimonial/Biodata/biodata_fields.dart';

class MatrimonialOccupationView extends StatelessWidget {
  const MatrimonialOccupationView({
    super.key,
    required this.occupation,
    required this.onOccupation,
    required this.company,
    required this.nature,
    required this.location,
  });

  final String occupation;
  final ValueChanged<String> onOccupation;
  final TextEditingController company;
  final TextEditingController nature;
  final TextEditingController location;

  static const occupations = [
    'Business',
    'Service',
    'Professional',
    'Government Service',
    'Private Service',
    'Self Employed',
    'Not Working',
    'Student',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BiodataFields.dropdown(
          id: 'occupation',
          labelText: 'Occupation',
          value: occupation,
          items: occupations,
          onChanged: onOccupation,
          required: true,
          hint: 'Select',
        ),
        const SizedBox(height: 14),
        BiodataFields.textField(labelText: 'Company Name', controller: company),
        const SizedBox(height: 14),
        BiodataFields.textField(
          labelText: 'Nature of Business',
          controller: nature,
          minLines: 2,
          maxLines: 3,
        ),
        const SizedBox(height: 14),
        BiodataFields.textField(labelText: 'Business Location', controller: location),
      ],
    );
  }
}

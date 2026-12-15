import 'package:flutter/material.dart';
import 'package:mpm/view/Matrimonial/Biodata/biodata_fields.dart';

class MatrimonialEducationView extends StatelessWidget {
  const MatrimonialEducationView({
    super.key,
    required this.graduation,
    required this.onGraduation,
    required this.graduationCollege,
    required this.graduationStatus,
    required this.onGraduationStatus,
    required this.additionalGraduation,
    required this.onAdditionalGraduation,
    required this.additionalGraduationCollege,
    required this.additionalGraduationStatus,
    required this.onAdditionalGraduationStatus,
    required this.masters,
    required this.onMasters,
    required this.mastersCollege,
    required this.mastersStatus,
    required this.onMastersStatus,
    required this.additionalMasters,
    required this.onAdditionalMasters,
    required this.additionalMastersCollege,
    required this.additionalMastersStatus,
    required this.onAdditionalMastersStatus,
    required this.phd,
    required this.onPhd,
    required this.phdCollege,
    required this.phdStatus,
    required this.onPhdStatus,
    required this.professionalCourse,
    required this.professionalCollege,
    required this.professionalStatus,
    required this.onProfessionalStatus,
  });

  final String graduation;
  final ValueChanged<String> onGraduation;
  final TextEditingController graduationCollege;
  final String graduationStatus;
  final ValueChanged<String> onGraduationStatus;
  final String additionalGraduation;
  final ValueChanged<String> onAdditionalGraduation;
  final TextEditingController additionalGraduationCollege;
  final String additionalGraduationStatus;
  final ValueChanged<String> onAdditionalGraduationStatus;
  final String masters;
  final ValueChanged<String> onMasters;
  final TextEditingController mastersCollege;
  final String mastersStatus;
  final ValueChanged<String> onMastersStatus;
  final String additionalMasters;
  final ValueChanged<String> onAdditionalMasters;
  final TextEditingController additionalMastersCollege;
  final String additionalMastersStatus;
  final ValueChanged<String> onAdditionalMastersStatus;
  final String phd;
  final ValueChanged<String> onPhd;
  final TextEditingController phdCollege;
  final String phdStatus;
  final ValueChanged<String> onPhdStatus;
  final TextEditingController professionalCourse;
  final TextEditingController professionalCollege;
  final String professionalStatus;
  final ValueChanged<String> onProfessionalStatus;

  static const _graduationDegrees = [
    'Bachelor of Arts (B.A)',
    'Bachelor of Commerce (B.Com)',
    'Bachelor of Science (B.Sc)',
    'Bachelor of Engineering (B.E)',
    'Bachelor of Technology (B.Tech)',
    'Bachelor of Computer Applications (B.C.A)',
    'Bachelor of Business Administration (B.B.A)',
    'Bachelor of Pharmacy (B.Pharm)',
    'MBBS',
    'LLB',
    'Other',
  ];
  static const _masterDegrees = [
    'Master of Arts (M.A)',
    'Master of Commerce (M.Com)',
    'Master of Science (M.Sc)',
    'Master of Engineering (M.E)',
    'Master of Technology (M.Tech)',
    'Master of Computer Applications (M.C.A)',
    'Master of Business Administration (M.B.A)',
    'Master of Pharmacy (M.Pharm)',
    'LLM',
    'Other',
  ];
  static const _phdDegrees = ['Doctor of Philosophy (Ph.D)', 'Other'];
  static const _statuses = ['Completed', 'Pursuing'];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _courseRow(
          id: 'graduation',
          degreeLabel: 'Graduation',
          required: true,
          degree: graduation,
          degrees: _graduationDegrees,
          degreeHint: 'Select Graduation',
          onDegree: onGraduation,
          college: graduationCollege,
          status: graduationStatus,
          onStatus: onGraduationStatus,
        ),
        _courseRow(
          id: 'additional-graduation',
          degreeLabel: 'Additional Graduation',
          degree: additionalGraduation,
          degrees: _graduationDegrees,
          degreeHint: 'Select Graduation',
          onDegree: onAdditionalGraduation,
          college: additionalGraduationCollege,
          status: additionalGraduationStatus,
          onStatus: onAdditionalGraduationStatus,
        ),
        BiodataFields.groupDivider(),
        _courseRow(
          id: 'masters',
          degreeLabel: 'Masters',
          degree: masters,
          degrees: _masterDegrees,
          degreeHint: 'Select Master Degree',
          onDegree: onMasters,
          college: mastersCollege,
          status: mastersStatus,
          onStatus: onMastersStatus,
        ),
        _courseRow(
          id: 'additional-masters',
          degreeLabel: 'Additional Masters',
          degree: additionalMasters,
          degrees: _masterDegrees,
          degreeHint: 'Select Master Degree',
          onDegree: onAdditionalMasters,
          college: additionalMastersCollege,
          status: additionalMastersStatus,
          onStatus: onAdditionalMastersStatus,
        ),
        BiodataFields.groupDivider(),
        _courseRow(
          id: 'phd',
          degreeLabel: 'PHD',
          degree: phd,
          degrees: _phdDegrees,
          degreeHint: 'Select PHD',
          onDegree: onPhd,
          college: phdCollege,
          status: phdStatus,
          onStatus: onPhdStatus,
        ),
        BiodataFields.groupDivider(),
        _courseRow(
          id: 'professional',
          degreeLabel: 'Professional Courses',
          degreeText: professionalCourse,
          college: professionalCollege,
          courseHint: 'Professional Course',
          status: professionalStatus,
          onStatus: onProfessionalStatus,
        ),
      ],
    );
  }

  Widget _courseRow({
    required String id,
    required String degreeLabel,
    bool required = false,
    String degree = '',
    List<String> degrees = const [],
    String degreeHint = '',
    ValueChanged<String>? onDegree,
    TextEditingController? degreeText,
    required TextEditingController college,
    String courseHint = '',
    required String status,
    required ValueChanged<String> onStatus,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          degreeText == null
              ? BiodataFields.dropdown(
                  id: id,
                  labelText: degreeLabel,
                  value: degree,
                  items: degrees,
                  onChanged: onDegree!,
                  required: required,
                  hint: degreeHint,
                )
              : BiodataFields.textField(
                  labelText: degreeLabel,
                  controller: degreeText,
                  hint: courseHint,
                ),
          const SizedBox(height: 14),
          BiodataFields.textField(
            labelText: 'Institution / University / College',
            controller: college,
          ),
          const SizedBox(height: 14),
          BiodataFields.dropdown(
            id: '$id-status',
            labelText: 'Status',
            value: status,
            items: _statuses,
            onChanged: onStatus,
            hint: 'Select',
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }
}

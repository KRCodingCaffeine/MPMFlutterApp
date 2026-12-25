import 'package:flutter/material.dart';
import 'package:mpm/view/Matrimonial/Biodata/biodata_fields.dart';
import 'package:mpm/view/Matrimonial/matrimonial_theme.dart';

class MatrimonialPersonalView extends StatelessWidget {
  const MatrimonialPersonalView({
    super.key,
    this.memberName = '',
    this.memberMobile = '',
    this.memberEmail = '',
    required this.dobLabel,
    required this.onPickDob,
    required this.heightFeet,
    required this.heightInches,
    required this.onHeightFeet,
    required this.onHeightInches,
    required this.marital,
    required this.onMarital,
    required this.birthHour,
    required this.birthMinute,
    required this.birthPeriod,
    required this.onBirthHour,
    required this.onBirthMinute,
    required this.onBirthPeriod,
    required this.bodyType,
    required this.onBodyType,
    required this.handicap,
    required this.onHandicap,
    required this.birthPlace,
    required this.birthState,
    required this.onBirthState,
    required this.complexion,
    required this.onComplexion,
    required this.facebook,
    required this.instagram,
    required this.linkedin,
    required this.about,
  });

  final String memberName;
  final String memberMobile;
  final String memberEmail;
  final String dobLabel;
  final VoidCallback onPickDob;
  final String heightFeet;
  final String heightInches;
  final ValueChanged<String> onHeightFeet;
  final ValueChanged<String> onHeightInches;
  final String marital;
  final ValueChanged<String> onMarital;
  final String birthHour;
  final String birthMinute;
  final String birthPeriod;
  final ValueChanged<String> onBirthHour;
  final ValueChanged<String> onBirthMinute;
  final ValueChanged<String> onBirthPeriod;
  final String bodyType;
  final ValueChanged<String> onBodyType;
  final String handicap;
  final ValueChanged<String> onHandicap;
  final TextEditingController birthPlace;
  final String birthState;
  final ValueChanged<String> onBirthState;
  final String complexion;
  final ValueChanged<String> onComplexion;
  final TextEditingController facebook;
  final TextEditingController instagram;
  final TextEditingController linkedin;
  final TextEditingController about;

  static const _feet = ['4 ft', '5 ft', '6 ft', '7 ft'];
  static const _inches = [
    '0 inch',
    '1 inch',
    '2 inch',
    '3 inch',
    '4 inch',
    '5 inch',
    '6 inch',
    '7 inch',
    '8 inch',
    '9 inch',
    '10 inch',
    '11 inch',
  ];
  static const _hours = ['01', '02', '03', '04', '05', '06', '07', '08', '09', '10', '11', '12'];
  static final _minutes = [for (var minute = 0; minute < 60; minute++) minute.toString().padLeft(2, '0')];
  static const _states = [
    'Andhra Pradesh',
    'Assam',
    'Bihar',
    'Chhattisgarh',
    'Delhi',
    'Goa',
    'Gujarat',
    'Haryana',
    'Himachal Pradesh',
    'Jharkhand',
    'Karnataka',
    'Kerala',
    'Madhya Pradesh',
    'Maharashtra',
    'Odisha',
    'Punjab',
    'Rajasthan',
    'Tamil Nadu',
    'Telangana',
    'Uttar Pradesh',
    'Uttarakhand',
    'West Bengal',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _readonly('Full name', memberName),
        _readonly('Mobile', memberMobile),
        _readonly('Email', memberEmail),
        const Padding(
          padding: EdgeInsets.only(bottom: 14),
          child: Text(
            'Name, mobile and email come from your MPM membership. Update them in Profile if they are wrong.',
            style: TextStyle(fontSize: 12, color: MatrimonialColors.muted, height: 1.4),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BiodataFields.label('Date Of Birth', required: true),
              InkWell(
                onTap: onPickDob,
                borderRadius: BorderRadius.circular(4),
                child: InputDecorator(
                  decoration: BiodataFields.decoration(
                    suffix: const Icon(Icons.calendar_today_outlined, size: 18, color: MatrimonialColors.muted),
                  ),
                  child: Text(
                    dobLabel,
                    style: TextStyle(
                      color: dobLabel == 'dd/mm/yyyy' ? MatrimonialColors.muted : MatrimonialColors.text,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        BiodataFields.label('Height', required: true),
        Row(
          children: [
            Expanded(child: BiodataFields.boxDropdown(id: 'feet', value: heightFeet, items: _feet, onChanged: onHeightFeet)),
            const SizedBox(width: 10),
            Expanded(child: BiodataFields.boxDropdown(id: 'inches', value: heightInches, items: _inches, onChanged: onHeightInches)),
          ],
        ),
        const SizedBox(height: 14),
        _gap(BiodataFields.dropdown(
          id: 'marital',
          labelText: 'Marital Status',
          value: marital,
          items: const ['Single', 'Married', 'Divorced', 'Widowed', 'Awaiting divorce'],
          onChanged: onMarital,
          required: true,
        )),
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text.rich(
                TextSpan(
                  text: 'Birth Time ',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: MatrimonialColors.text),
                  children: [
                    TextSpan(text: '(12 Hours Format)', style: TextStyle(color: BiodataFields.requiredRed, fontSize: 12)),
                    TextSpan(text: ' *', style: TextStyle(color: BiodataFields.requiredRed)),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(child: BiodataFields.boxDropdown(id: 'hour', value: birthHour, items: _hours, onChanged: onBirthHour)),
                  const SizedBox(width: 8),
                  Expanded(child: BiodataFields.boxDropdown(id: 'minute', value: birthMinute, items: _minutes, onChanged: onBirthMinute)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: BiodataFields.boxDropdown(
                      id: 'period',
                      value: birthPeriod,
                      items: const ['AM', 'PM'],
                      onChanged: onBirthPeriod,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        _gap(BiodataFields.dropdown(
          id: 'body',
          labelText: 'Body Type',
          value: bodyType,
          items: const ['Slim', 'Average', 'Athletic', 'Heavy'],
          onChanged: onBodyType,
          required: true,
        )),
        _gap(BiodataFields.dropdown(
          id: 'handicap',
          labelText: 'Type Of Handicap',
          value: handicap,
          items: const ['None', 'Physical', 'Visual', 'Hearing', 'Speech', 'Other'],
          onChanged: onHandicap,
        )),
        _gap(BiodataFields.textField(
          labelText: 'Birth Place',
          controller: birthPlace,
          required: true,
          capitalization: TextCapitalization.characters,
        )),
        _gap(BiodataFields.dropdown(
          id: 'birth-state',
          labelText: 'Birth Place State',
          value: birthState,
          items: _states,
          onChanged: onBirthState,
          required: true,
        )),
        _gap(BiodataFields.dropdown(
          id: 'complexion',
          labelText: 'Complexion',
          value: complexion,
          items: const ['Very Fair', 'Fair', 'Wheatish', 'Wheatish Brown', 'Dark'],
          onChanged: onComplexion,
          required: true,
        )),
        const Text('Social Media Profiles', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 10),
        _social(facebook, 'https://www.facebook.com/profile', const Icon(Icons.facebook, color: Color(0xFF1877F2), size: 20)),
        _social(instagram, 'https://www.instagram.com/profile', const Icon(Icons.camera_alt_outlined, color: Color(0xFFE1306C), size: 20)),
        _social(linkedin, 'https://www.linkedin.com/profile', const Icon(Icons.work_outline, color: Color(0xFF0A66C2), size: 20)),
        BiodataFields.textField(
          labelText: 'Tell us a little about yourself - Hobbies, Interests, Awards, Achievements etc',
          controller: about,
          required: true,
          minLines: 4,
          maxLines: 6,
        ),
      ],
    );
  }

  Widget _readonly(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BiodataFields.label(label),
          InputDecorator(
            decoration: BiodataFields.decoration(),
            child: Text(
              value.isEmpty ? 'Not on your membership yet' : value,
              style: TextStyle(
                fontSize: 14,
                color: value.isEmpty ? MatrimonialColors.muted : MatrimonialColors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _gap(Widget child) {
    return Padding(padding: const EdgeInsets.only(bottom: 14), child: child);
  }

  Widget _social(TextEditingController controller, String hint, Widget icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.url,
        decoration: BiodataFields.decoration(prefix: icon, hint: hint),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mpm/utils/color_helper.dart';
import 'package:mpm/utils/color_resources.dart';
import 'package:mpm/view_model/controller/updateprofile/UdateProfileController.dart';

class AddDonnarResult {
  const AddDonnarResult({
    required this.name,
    required this.mobile,
    required this.bloodGroup,
    required this.zone,
  });

  final String name;
  final String mobile;
  final String bloodGroup;
  final String zone;
}

class AddDonnarView extends StatefulWidget {
  const AddDonnarView({super.key});

  @override
  State<AddDonnarView> createState() => _AddDonnarViewState();
}

class _AddDonnarViewState extends State<AddDonnarView> {
  late final UdateProfileController _profile;

  @override
  void initState() {
    super.initState();
    _profile = Get.isRegistered<UdateProfileController>()
        ? Get.find<UdateProfileController>()
        : Get.put(UdateProfileController());
    final firstName = _profile.firstName.value.trim();
    if (firstName.isEmpty || firstName == 'null') {
      _profile.getUserProfile();
    }
  }

  String _text(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty || text == 'null') return '-';
    return text;
  }

  String _zone() {
    final savedZone = _text(_profile.zone_name.value);
    if (savedZone != '-') return savedZone;
    return _text(_profile.getUserData.value.address?.zoneName?.toString());
  }

  String _fullName() {
    return [
      _text(_profile.firstName.value),
      _text(_profile.middleName.value),
      _text(_profile.surName.value),
    ].where((part) => part != '-').join(' ');
  }

  void _confirm() {
    final name = _fullName();
    Navigator.pop(
      context,
      AddDonnarResult(
        name: name.isEmpty ? '-' : name,
        mobile: _text(_profile.mobileNumber.value),
        bloodGroup: _text(_profile.bloodGroup.value),
        zone: _zone(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final logoColor = ColorHelperClass.getColorFromHex(ColorResources.logo_color);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        backgroundColor: logoColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Become a donor',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
        ),
      ),
      body: Obx(() {
        final fields = <MapEntry<String, String>>[
          MapEntry('First name', _text(_profile.firstName.value)),
          MapEntry('Middle name', _text(_profile.middleName.value)),
          MapEntry('Surname', _text(_profile.surName.value)),
          MapEntry('Mobile number', _text(_profile.mobileNumber.value)),
          MapEntry('WhatsApp number', _text(_profile.whatsAppNumber.value)),
          MapEntry('Email', _text(_profile.email.value)),
          MapEntry('Blood Group', _text(_profile.bloodGroup.value)),
          MapEntry('Member Zone', _zone()),
        ];

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'These details are taken from your member profile. Do you want to become a blood donor?',
              style: TextStyle(fontSize: 14, height: 1.4),
            ),
            const SizedBox(height: 16),
            ...fields.map(
              (field) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _DetailField(label: field.key, value: field.value),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.black87,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('No'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _confirm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: logoColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Yes'),
                  ),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }
}

class _DetailField extends StatelessWidget {
  const _DetailField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

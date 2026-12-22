import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:mpm/repository/JobPortal/RecruiterRegistrationRepo/recruiter_registration_repository.dart';
import 'package:mpm/utils/Session.dart';
import 'package:mpm/utils/color_helper.dart';
import 'package:mpm/utils/color_resources.dart';
import 'package:mpm/view_model/controller/updateprofile/UdateProfileController.dart';

class RegisterForRecruiter extends StatefulWidget {
  const RegisterForRecruiter({super.key});

  @override
  State<RegisterForRecruiter> createState() => _RegisterForRecruiterState();
}

class _StaffRow {
  final TextEditingController nameController;
  final TextEditingController mobileController;

  _StaffRow({String name = '', String mobile = ''})
      : nameController = TextEditingController(text: name),
        mobileController = TextEditingController(text: mobile);

  void dispose() {
    nameController.dispose();
    mobileController.dispose();
  }
}

class _RegisterForRecruiterState extends State<RegisterForRecruiter> {
  final RecruiterRegistrationRepository _repository =
      RecruiterRegistrationRepository();
  final UdateProfileController profileController =
      Get.find<UdateProfileController>();

  final Color _brandColor =
      ColorHelperClass.getColorFromHex(ColorResources.logo_color);
  final Color _redColor =
      ColorHelperClass.getColorFromHex(ColorResources.red_color);

  String _recruiterType = 'myself';
  final List<_StaffRow> _staffRows = [];
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _staffRows.add(_StaffRow());
    _loadRegistration();
  }

  Future<String> _memberId() async {
    final session = await SessionManager.getSession();
    final sessionMemberId = session?.memberId?.toString().trim() ?? "";
    if (sessionMemberId.isNotEmpty) return sessionMemberId;
    return profileController.memberId.value.trim();
  }

  Future<void> _loadRegistration() async {
    try {
      final memberId = await _memberId();
      if (memberId.isEmpty) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      final response = await _repository.getRecruiterRegistration(memberId);
      if (!mounted) return;

      if (response.status == true && response.data != null) {
        final type = response.data!.recruiterType == 'staff' ? 'staff' : 'myself';
        final staff = response.data!.recruiterStaff ?? [];
        for (final row in _staffRows) {
          row.dispose();
        }
        _staffRows.clear();
        if (staff.isEmpty) {
          _staffRows.add(_StaffRow());
        } else {
          for (final item in staff.take(2)) {
            _staffRows.add(_StaffRow(
              name: item.name ?? '',
              mobile: item.mobile ?? '',
            ));
          }
        }
        setState(() {
          _recruiterType = type;
          _isLoading = false;
        });
        return;
      }
    } catch (e) {
      debugPrint("Load recruiter registration: $e");
    }
    if (mounted) setState(() => _isLoading = false);
  }

  void _addStaff() {
    if (_staffRows.length >= 2) return;
    setState(() {
      _staffRows.add(_StaffRow());
    });
  }

  void _removeStaff(int index) {
    if (_staffRows.length <= 1) return;
    setState(() {
      _staffRows[index].dispose();
      _staffRows.removeAt(index);
    });
  }

  List<Map<String, String>> _validStaff() {
    final staff = <Map<String, String>>[];
    for (final row in _staffRows) {
      final name = row.nameController.text.trim();
      final mobile = row.mobileController.text.trim();
      if (name.isEmpty && mobile.isEmpty) continue;
      staff.add({'name': name, 'mobile': mobile});
      if (staff.length >= 2) break;
    }
    return staff;
  }

  Future<void> _save() async {
    if (_isSaving) return;

    if (_recruiterType == 'staff') {
      final staff = _validStaff();
      if (staff.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Please enter at least one staff Name and Mobile Number.',
            ),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    try {
      setState(() => _isSaving = true);
      final memberId = await _memberId();
      if (memberId.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Member ID is missing. Please login again'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final staff = _recruiterType == 'staff' ? _validStaff() : <Map<String, String>>[];
      final response = await _repository.saveRecruiterRegistration({
        'member_id': memberId,
        'recruiter_type': _recruiterType,
        'recruiter_staff': jsonEncode(staff),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response.message ??
                (response.status == true
                    ? 'Recruiter registration saved successfully.'
                    : 'Failed to save recruiter registration.'),
          ),
          backgroundColor: response.status == true ? Colors.green : Colors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save recruiter registration.'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _optionCard({
    required String value,
    required String title,
    required String description,
  }) {
    final selected = _recruiterType == value;
    return GestureDetector(
      onTap: () => setState(() => _recruiterType = value),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? _redColor.withOpacity(0.08) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? _redColor : Colors.grey.shade300,
            width: selected ? 1.8 : 1.2,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? _redColor : Colors.grey,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _staffFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Staff details (maximum 2)',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (_staffRows.length < 2)
              TextButton.icon(
                onPressed: _addStaff,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add staff'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < _staffRows.length; i++) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Column(
              children: [
                TextField(
                  controller: _staffRows[i].nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _staffRows[i].mobileController,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Mobile Number',
                    border: const OutlineInputBorder(),
                    suffixIcon: i > 0
                        ? IconButton(
                            onPressed: () => _removeStaff(i),
                            icon: const Icon(Icons.close),
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: _brandColor,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Register for Recruiter',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: _redColor))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Are you recruiting yourself or any staff from your company?',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _optionCard(
                    value: 'myself',
                    title: 'Myself',
                    description:
                        'You are posting this job yourself and you are recruiting for the job.',
                  ),
                  const SizedBox(height: 12),
                  _optionCard(
                    value: 'staff',
                    title: 'Staff from my company',
                    description:
                        'Add up to 2 staff contacts with Name, Mobile Number and they are eligible to recruit for the job.',
                  ),
                  if (_recruiterType == 'staff') ...[
                    const SizedBox(height: 20),
                    _staffFields(),
                  ],
                ],
              ),
            ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: ElevatedButton(
            onPressed: (_isSaving || _isLoading) ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: _redColor,
              foregroundColor: Colors.white,
              disabledBackgroundColor: Colors.grey.shade300,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: _isSaving
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Save',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (final row in _staffRows) {
      row.dispose();
    }
    super.dispose();
  }
}

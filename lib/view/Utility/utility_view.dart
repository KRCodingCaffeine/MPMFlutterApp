import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mpm/model/CountryModel/CountryData.dart';
import 'package:mpm/model/CountryModel/CountryModelClass.dart';
import 'package:mpm/model/Doctors/AddDoctor/AddDoctorModel.dart';
import 'package:mpm/model/Doctors/DoctorList/DoctorListModel.dart';
import 'package:mpm/model/State/StateData.dart';
import 'package:mpm/model/State/StateModelClass.dart';
import 'package:mpm/model/OccupationSpec/OccuptionSpecData.dart';
import 'package:mpm/model/OccuptionSpecSubCategory/OccuptionSpecSubCategoryData.dart';
import 'package:mpm/model/city/CityData.dart';
import 'package:mpm/model/city/CityModelClass.dart';
import 'package:mpm/model/search/SearchData.dart';
import 'package:mpm/repository/DoctorsRepo/add_doctor_repository/add_doctor_repo.dart';
import 'package:mpm/repository/DoctorsRepo/doctor_list_repository/doctor_list_repo.dart';
import 'package:mpm/repository/register_repository/register_repo.dart';
import 'package:mpm/repository/update_repository/UpdateProfileRepository.dart';
import 'package:mpm/utils/Session.dart';
import 'package:mpm/utils/color_helper.dart';
import 'package:mpm/utils/color_resources.dart';
import 'package:mpm/view/Utility/add_doctor_choice_view.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class UtilityView extends StatefulWidget {
  const UtilityView({super.key});

  @override
  State<UtilityView> createState() => _UtilityViewState();
}

class _UtilityViewState extends State<UtilityView> {
  List<Doctor> _allDoctors = [];
  int? _doctorTopTab;
  String? _filterField;
  String? _filterSpeciality;
  final TextEditingController _doctorSearchController = TextEditingController();
  bool _isDoctorsLoading = true;
  String? _doctorsError;
  final DoctorListRepository _doctorListRepository = DoctorListRepository();
  final UpdateProfileRepository _filterCatalogRepo = UpdateProfileRepository();
  List<_DoctorFilterField> _filterFields = [];

  @override
  void initState() {
    super.initState();
    _loadDoctors();
    _loadFilterCatalog();
  }

  Future<void> _loadFilterCatalog() async {
    try {
      final response = await _filterCatalogRepo.userOccutionSpectionCodeApi({
        'occupation_profession_id': '10',
      });
      final specs = (response.data ?? []).where((item) {
        final name = (item.name ?? '').trim();
        final occupationId = (item.occupationId ?? '').trim();
        final professionId = (item.occupationProfessionId ?? '').trim();
        return name.isNotEmpty &&
            (occupationId.isEmpty || occupationId == '3') &&
            (professionId.isEmpty || professionId == '10');
      }).toList()
        ..sort(
          (a, b) => (a.name ?? '').toLowerCase().compareTo((b.name ?? '').toLowerCase()),
        );

      final fields = await Future.wait(specs.map((spec) async {
        final id = (spec.id ?? '').trim();
        final name = (spec.name ?? '').trim();
        var specialities = <String>[];
        if (id.isNotEmpty) {
          try {
            final subs = await _filterCatalogRepo.userOccutionSpectionSubCategoryApi(id);
            specialities = (subs.data ?? [])
                .map((item) => (item.specializationSubCategoryName ?? '').trim())
                .where((item) => item.isNotEmpty && item.toLowerCase() != 'null')
                .toSet()
                .toList()
              ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
          } catch (e) {
            debugPrint('No specialty for field $name: $e');
          }
        }
        return _DoctorFilterField(name, specialities);
      }));

      if (!mounted) return;
      setState(() => _filterFields = fields);
    } catch (e) {
      debugPrint('Unable to load doctor filter list: $e');
    }
  }

  @override
  void dispose() {
    _doctorSearchController.dispose();
    super.dispose();
  }

  Future<void> _loadDoctors() async {
    try {
      final rows = await _doctorListRepository.getAllDoctors();
      final doctors = rows.map(_mapDoctor).toList();
      if (!mounted) return;
      setState(() {
        _allDoctors = doctors;
        _isDoctorsLoading = false;
        _doctorsError = doctors.isEmpty ? 'No doctors found' : null;
      });
    } catch (e) {
      debugPrint('❌ Error loading doctors: $e');
      if (!mounted) return;
      setState(() {
        _isDoctorsLoading = false;
        _doctorsError = 'Unable to load doctors';
      });
    }
  }

  Doctor _mapDoctor(DoctorListData item) {
    final addresses = item.addresses ?? [];
    final office = addresses.cast<DoctorListAddress?>().firstWhere(
          (address) => (address?.addressType ?? '').toLowerCase() == 'office',
          orElse: () => null,
        );
    final home = addresses.cast<DoctorListAddress?>().firstWhere(
          (address) => (address?.addressType ?? '').toLowerCase() == 'home',
          orElse: () => null,
        );
    final clinic = office ?? (addresses.isNotEmpty ? addresses.first : null);
    final location = clinic ?? home;

    final fields = <String>[];
    final specialities = <String>[];
    var experience = '';
    for (final occupation in item.occupationList) {
      final field = _cleanDoctorText(occupation.specializationName);
      if (field.isNotEmpty && !fields.any((name) => _sameText(name, field))) {
        fields.add(field);
      }
      for (final name in [
        _cleanDoctorText(occupation.specializationSubCategoryName),
        _cleanDoctorText(occupation.specializationSubSubCategoryName),
      ]) {
        if (name.isNotEmpty && !specialities.any((item) => _sameText(item, name))) {
          specialities.add(name);
        }
      }
      if (experience.isEmpty) {
        experience = _cleanDoctorText(occupation.occupationOtherName);
      }
    }

    return Doctor(
      name: _doctorName(item),
      memberCode: _cleanDoctorText(item.memberCode),
      specialty: fields.join(', '),
      category: specialities.isEmpty ? null : specialities.join(', '),
      fields: fields,
      specialities: specialities,
      mobileNumber: _cleanDoctorText(item.mobile),
      imageUrl: _cleanDoctorText(item.profileImagePath?.isNotEmpty == true
          ? item.profileImagePath
          : item.profileImage),
      email: _cleanDoctorText(item.email),
      experience: experience,
      clinicName: _cleanDoctorText(office?.clinicName),
      affiliations: _splitAffiliationNames(item.affiliationNarrations),
      address: _doctorAddress(location),
      zone: _cleanDoctorText(location?.zoneName),
      addedOrder: int.tryParse(item.memberDoctorId ?? '') ?? 0,
    );
  }

  String _doctorName(DoctorListData item) {
    final fullName = _cleanDoctorText(item.fullName);
    if (fullName.isNotEmpty) return fullName;
    return [
      item.firstName,
      item.middleName,
      item.lastName,
    ].map(_cleanDoctorText).where((part) => part.isNotEmpty && part != '-').join(' ');
  }

  String _doctorAddress(DoctorListAddress? address) {
    if (address == null) return '';
    return [
      address.flatNo,
      address.address,
      address.areaName,
      address.cityName,
      address.pincode,
    ].map(_cleanDoctorText).where((part) => part.isNotEmpty).join(', ');
  }

  String _cleanDoctorText(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty || text.toLowerCase() == 'null' || text == '-') return '';
    return text;
  }

  // Opens the phone dialer with the doctor's number straight away
  Future<void> _callDoctor(Doctor doctor) async {
    final number = doctor.mobileNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    var launched = false;
    try {
      launched = await launchUrl(Uri(scheme: 'tel', path: number));
    } catch (e) {
      debugPrint('❌ Error launching dialer: $e');
    }
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to make call'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _shareDoctor(Doctor doctor) async {
    final category = doctor.category != null ? ' (${doctor.category})' : '';
    final shareText =
        '👨‍⚕️ ${doctor.name}\n'
        '🏥 ${doctor.specialty}$category\n'
        '⭐ Experience: ${doctor.experience}\n'
        '🏢 ${doctor.clinicName}\n'
        '📍 ${doctor.address}\n'
        '📞 ${doctor.mobileNumber}\n'
        '📧 ${doctor.email}';

    await Share.share(shareText, subject: '${doctor.name} - ${doctor.specialty}');
  }

  void _showDoctorDetails(Doctor doctor) {
    final themeColor = ColorHelperClass.getColorFromHex(ColorResources.red_color);
    final affiliations = doctor.affiliations
        .map((name) => name.trim())
        .where((name) => name.isNotEmpty)
        .toList();

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 420,
              maxHeight: MediaQuery.sizeOf(context).height * 0.85,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
                  child: Row(
                    children: [
                      Icon(Icons.person_outline, size: 20, color: themeColor),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'View Profile',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1F2430),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(Icons.close, color: Color(0xFF8A9099)),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFE6E8EC)),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Column(
                      children: [
                        _buildDoctorAvatar(doctor.imageUrl, size: 84),
                        const SizedBox(height: 12),
                        Text(
                          doctor.name,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1F2430),
                          ),
                        ),
                        if (doctor.memberCode.trim().isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            doctor.memberCode,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF8A9099),
                            ),
                          ),
                        ],
                        if (doctor.fieldLabel.isNotEmpty || doctor.specialityLabel.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          _buildFieldSpecialityTag(doctor, themeColor),
                        ],
                        const SizedBox(height: 16),
                        if (affiliations.isNotEmpty)
                          _profileDetailRow(
                            icon: Icons.local_hospital_outlined,
                            label: 'Affiliated with',
                            value: affiliations.first,
                            bullets: affiliations,
                            color: themeColor,
                          ),
                        if (doctor.mobileNumber.trim().isNotEmpty)
                          _profileDetailRow(
                            icon: Icons.phone_outlined,
                            label: 'Mobile',
                            value: doctor.mobileNumber,
                            color: const Color(0xFF2E9E5B),
                            onTap: () {
                              Navigator.pop(context);
                              _callDoctor(doctor);
                            },
                          ),
                        if (doctor.email.trim().isNotEmpty)
                          _profileDetailRow(
                            icon: Icons.email_outlined,
                            label: 'Email',
                            value: doctor.email,
                            color: themeColor,
                          ),
                        if (doctor.clinicName.trim().isNotEmpty)
                          _profileDetailRow(
                            icon: Icons.apartment_outlined,
                            label: 'Clinic',
                            value: doctor.clinicName,
                            color: themeColor,
                          ),
                        if (doctor.address.trim().isNotEmpty)
                          _profileDetailRow(
                            icon: Icons.place_outlined,
                            label: 'Address',
                            value: doctor.address,
                            color: themeColor,
                          ),
                        if (doctor.zone.trim().isNotEmpty)
                          _profileDetailRow(
                            icon: Icons.location_on_outlined,
                            label: 'Zone',
                            value: doctor.zone,
                            color: themeColor,
                          ),
                        if (doctor.experience.trim().isNotEmpty)
                          _profileDetailRow(
                            icon: Icons.work_outline,
                            label: 'Experience',
                            value: doctor.experience,
                            color: themeColor,
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: doctor.mobileNumber.trim().isEmpty
                              ? null
                              : () {
                                  Navigator.pop(context);
                                  _callDoctor(doctor);
                                },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF2E9E5B),
                            side: const BorderSide(color: Color(0xFF2E9E5B)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.phone_outlined, size: 18),
                          label: const Text(
                            'Call',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _shareDoctor(doctor);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: themeColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: const Icon(Icons.share, size: 18, color: Colors.white),
                          label: const Text(
                            'Share',
                            style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _profileDetailRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    VoidCallback? onTap,
    List<String>? bullets,
  }) {
    final items = (bullets ?? [value])
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: const Color(0xFFF4F6F8),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF8A9099),
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (bullets != null)
                        for (final item in items)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              '- $item',
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.35,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1F2430),
                              ),
                            ),
                          )
                      else
                        Text(
                          items.isEmpty ? value : items.first,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                            color: onTap != null ? color : const Color(0xFF1F2430),
                            decoration: onTap != null ? TextDecoration.underline : null,
                            decorationColor: color,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = ColorHelperClass.getColorFromHex(ColorResources.red_color);
    final logoColor = ColorHelperClass.getColorFromHex(ColorResources.logo_color);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        backgroundColor: logoColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Doctors(${_allDoctors.length})',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          TextButton.icon(
            onPressed: _showAddDoctorInstructions,
            icon: const Icon(Icons.person_add_alt_1, color: Colors.white, size: 18),
            label: const Text(
              'Add Doctor',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: _buildDiscoverPage(themeColor),
    );
  }

  bool _sameText(String left, String right) {
    return left.trim().toLowerCase() == right.trim().toLowerCase();
  }

  bool _sameSpecialty(String doctorSpecialty, String selectedSpecialty) {
    return _sameText(doctorSpecialty, selectedSpecialty);
  }

  bool _doctorHasField(Doctor doctor, String field) {
    final values = doctor.fields.isEmpty ? [doctor.specialty] : doctor.fields;
    return values.any((name) => _sameSpecialty(name, field));
  }

  bool _doctorHasSpeciality(Doctor doctor, String speciality) {
    if (doctor.specialities.any((name) => _sameText(name, speciality))) {
      return true;
    }
    return _sameText(doctor.category ?? '', speciality);
  }

  bool _matchesDoctorQuery(Doctor doctor, String query) {
    if (query.isEmpty) return true;
    final digits = doctor.mobileNumber.replaceAll(RegExp(r'[^0-9]'), '');
    final queryDigits = query.replaceAll(RegExp(r'[^0-9]'), '');
    return doctor.name.toLowerCase().contains(query) ||
        doctor.specialty.toLowerCase().contains(query) ||
        doctor.clinicName.toLowerCase().contains(query) ||
        doctor.affiliations.any((name) => name.toLowerCase().contains(query)) ||
        doctor.zone.toLowerCase().contains(query) ||
        (queryDigits.isNotEmpty && digits.contains(queryDigits));
  }

  List<String> _specialitiesForField(String field) {
    final names = <String>{};
    for (final item in _filterFields) {
      if (_sameText(item.name, field)) {
        names.addAll(item.specialities);
      }
    }
    for (final doctor in _allDoctors) {
      if (!_doctorHasField(doctor, field)) continue;
      for (final name in doctor.specialities) {
        final speciality = name.trim();
        if (speciality.isNotEmpty) names.add(speciality);
      }
    }
    final list = names.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return list;
  }

  String? get _selectedFilterName {
    final field = _filterField?.trim();
    final speciality = _filterSpeciality?.trim();
    if (speciality != null && speciality.isNotEmpty) {
      if (field != null && field.isNotEmpty && !_sameSpecialty(field, speciality)) {
        return '$field · $speciality';
      }
      return speciality;
    }
    if (field == null || field.isEmpty) return null;
    return field;
  }

  List<Doctor> _doctorsForCurrentTab() {
    final query = _doctorSearchController.text.trim().toLowerCase();
    final doctors = _allDoctors.where((doctor) {
      if (!_matchesDoctorQuery(doctor, query)) return false;
      if (_filterField != null && !_doctorHasField(doctor, _filterField!)) {
        return false;
      }
      if (_filterSpeciality != null && !_doctorHasSpeciality(doctor, _filterSpeciality!)) {
        return false;
      }
      return true;
    }).toList();
    doctors.sort((a, b) {
      final byRecent = b.addedOrder.compareTo(a.addedOrder);
      if (byRecent != 0) return byRecent;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return doctors;
  }

  List<String> _splitAffiliationNames(Iterable<String> values) {
    final names = <String>[];
    for (final raw in values) {
      for (final part in raw.split(',')) {
        final name = _cleanDoctorText(part);
        if (name.isEmpty || name.toLowerCase() == 'other') continue;
        if (!names.any((existing) => _sameText(existing, name))) {
          names.add(name);
        }
      }
    }
    return names;
  }

  List<String> _affiliationNames(Doctor doctor) {
    return _splitAffiliationNames(doctor.affiliations);
  }

  int get _affiliatedHospitalCount {
    final names = <String>{};
    for (final doctor in _allDoctors) {
      for (final name in _affiliationNames(doctor)) {
        names.add(name.toLowerCase());
      }
    }
    return names.length;
  }

  Map<String, List<Doctor>> _hospitalGroups(List<Doctor> doctors) {
    final groups = <String, List<Doctor>>{};
    final labels = <String, String>{};
    for (final doctor in doctors) {
      for (final name in _affiliationNames(doctor)) {
        final key = name.toLowerCase();
        labels.putIfAbsent(key, () => name);
        final list = groups.putIfAbsent(key, () => []);
        if (!list.contains(doctor)) list.add(doctor);
      }
    }
    return {
      for (final key in groups.keys) labels[key]!: groups[key]!,
    };
  }

  Widget _buildDiscoverPage(Color themeColor) {
    if (_isDoctorsLoading) {
      return Column(
        children: [
          _buildDoctorTopTabs(themeColor),
          const Expanded(child: Center(child: CircularProgressIndicator())),
        ],
      );
    }

    if (_allDoctors.isEmpty) {
      return Column(
        children: [
          _buildDoctorTopTabs(themeColor),
          Expanded(
            child: _buildEmptyState(
              icon: Icons.medical_services_outlined,
              title: _doctorsError ?? 'No doctors found',
              message: 'Doctors will appear here.',
            ),
          ),
        ],
      );
    }

    final doctors = _doctorsForCurrentTab();
    return Column(
      children: [
        _buildDoctorTopTabs(themeColor),
        _buildSelectedFilterName(themeColor),
        _buildDoctorSearch(themeColor),
        Expanded(
          child: _doctorTopTab == 1
              ? _buildHospitalList(doctors, themeColor)
              : _buildDoctorGrid(doctors),
        ),
      ],
    );
  }

  Widget _buildDoctorTopTabs(Color themeColor) {
    return Container(
      color: Colors.white,
      child: Row(
        children: [
          _buildDoctorTopTab(
            label: 'Filter',
            icon: Icons.tune,
            selected: _doctorTopTab == 0,
            themeColor: themeColor,
            onTap: () {
              setState(() => _doctorTopTab = 0);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) _openFieldFilterSheet(themeColor);
              });
            },
          ),
          _buildDoctorTopTab(
            label: 'Hospital',
            icon: Icons.local_hospital_outlined,
            count: _affiliatedHospitalCount,
            selected: _doctorTopTab == 1,
            themeColor: themeColor,
            onTap: () => setState(() => _doctorTopTab = 1),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorTopTab({
    required String label,
    required IconData icon,
    required bool selected,
    required Color themeColor,
    required VoidCallback onTap,
    int? count,
  }) {
    final color = selected ? themeColor : const Color(0xFF8A9099);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? themeColor : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              if (count != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: selected ? themeColor.withValues(alpha: 0.12) : const Color(0xFFF0F2F5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDoctorSearch(Color themeColor) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: TextField(
        controller: _doctorSearchController,
        onChanged: (_) => setState(() {}),
        textInputAction: TextInputAction.search,
        style: const TextStyle(fontSize: 14, color: Color(0xFF1F2430)),
        decoration: InputDecoration(
          hintText: _doctorTopTab == 1
              ? 'Search hospital, name or mobile'
              : 'Search by name or mobile number',
          hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF9AA0A8)),
          prefixIcon: const Icon(Icons.search, color: Color(0xFF8A9099)),
          suffixIcon: _doctorSearchController.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close, color: Color(0xFF8A9099)),
                  onPressed: () {
                    _doctorSearchController.clear();
                    setState(() {});
                  },
                ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE6E8EC)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE6E8EC)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: themeColor),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedFilterName(Color themeColor) {
    final label = _selectedFilterName;
    if (label == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Material(
          color: themeColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _openFieldFilterSheet(themeColor),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: themeColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _filterField = null;
                        _filterSpeciality = null;
                      });
                    },
                    child: Icon(Icons.close, size: 16, color: themeColor),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<String> _fieldsFromDoctors() {
    final names = <String>{};
    for (final doctor in _allDoctors) {
      final values = doctor.fields.isEmpty ? [doctor.specialty] : doctor.fields;
      for (final field in values) {
        final name = field.trim();
        if (name.isNotEmpty) names.add(name);
      }
    }
    return names.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  Future<void> _openFieldFilterSheet(Color themeColor) async {
    var sheetFields = _filterFields.map((item) => item.name).toList();
    if (sheetFields.isEmpty) {
      sheetFields = _fieldsFromDoctors();
    }
    if (sheetFields.isEmpty) {
      await _loadFilterCatalog();
      if (!mounted) return;
      sheetFields = _filterFields.map((item) => item.name).toList();
    }
    if (sheetFields.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Filter list is not available yet.')),
      );
      return;
    }

    final result = await showModalBottomSheet<_FieldFilterResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => _FieldSpecialityFilterSheet(
        themeColor: themeColor,
        fields: sheetFields,
        specialitiesFor: _specialitiesForField,
        selectedField: _filterField,
        selectedSpeciality: _filterSpeciality,
      ),
    );
    if (!mounted || result == null) return;
    setState(() {
      _filterField = result.cleared ? null : result.field;
      _filterSpeciality = result.cleared ? null : result.speciality;
    });
  }

  Widget _buildHospitalList(List<Doctor> doctors, Color themeColor) {
    if (doctors.isEmpty) {
      return _buildEmptyState(
        icon: Icons.local_hospital_outlined,
        title: 'No hospitals found',
        message: 'Try another hospital, name or mobile number.',
      );
    }

    final groups = _hospitalGroups(doctors);
    final query = _doctorSearchController.text.trim().toLowerCase();
    final names = groups.keys
        .where((name) => query.isEmpty || name.toLowerCase().contains(query))
        .toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    if (names.isEmpty) {
      return _buildEmptyState(
        icon: Icons.local_hospital_outlined,
        title: 'No hospitals found',
        message: 'Try another hospital, name or mobile number.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
          child: Text(
            '${names.length} Affiliated Hospital${names.length == 1 ? '' : 's'}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF4B5160),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      physics: const BouncingScrollPhysics(),
      itemCount: names.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final name = names[index];
        final hospitalDoctors = groups[name]!;
        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => _HospitalDoctorsPage(
                    hospital: name,
                    doctors: hospitalDoctors,
                    doctorCard: _buildDoctorCard,
                  ),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE6E8EC)),
              ),
              child: Row(
                children: [
                  Icon(Icons.local_hospital_outlined, size: 20, color: themeColor),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F2430),
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Color(0xFF8A9099)),
                ],
              ),
            ),
          ),
        );
      },
          ),
        ),
      ],
    );
  }

  IconData _specialtyIcon(String specialty) {
    switch (specialty.toLowerCase()) {
      case 'cardiologist':
        return Icons.favorite_border;
      case 'dermatologist':
        return Icons.face_retouching_natural;
      case 'neurologist':
        return Icons.psychology_outlined;
      case 'pediatrician':
        return Icons.child_care;
      case 'orthopedic':
        return Icons.accessibility_new;
      case 'gynecologist':
        return Icons.pregnant_woman;
      case 'general physician':
        return Icons.medical_services_outlined;
      case 'ophthalmologist':
        return Icons.visibility_outlined;
      default:
        return Icons.local_hospital_outlined;
    }
  }

  Widget _buildDoctorGrid(List<Doctor> doctors) {
    if (doctors.isEmpty) {
      final hasFilter = _doctorSearchController.text.trim().isNotEmpty ||
          _filterField != null ||
          _filterSpeciality != null;
      return _buildEmptyState(
        icon: Icons.medical_services_outlined,
        title: 'No doctors to show',
        message: hasFilter
            ? 'Try another field, speciality or search.'
            : 'Doctors will appear here.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      physics: const BouncingScrollPhysics(),
      itemCount: doctors.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) => _buildDoctorCard(doctors[index]),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: Color(0x14E61428),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: const Color(0xFFE61428)),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1F2430),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: Color(0xFF8A9099),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorCard(Doctor doctor) {
    final themeColor = ColorHelperClass.getColorFromHex(ColorResources.red_color);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _showDoctorDetails(doctor),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE6E8EC)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDoctorAvatar(doctor.imageUrl),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doctor.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1F2430),
                            ),
                          ),
                          if (doctor.fieldLabel.isNotEmpty || doctor.specialityLabel.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            _buildFieldSpecialityTag(doctor, themeColor),
                          ],
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: () => _callDoctor(doctor),
                            child: Row(
                              children: [
                                const Icon(Icons.phone_outlined,
                                    size: 14, color: Color(0xFF2E9E5B)),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    doctor.mobileNumber,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF2E9E5B),
                                      decoration: TextDecoration.underline,
                                      decorationColor: Color(0xFF2E9E5B),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (doctor.zone.trim().isNotEmpty ||
                              doctor.experience.trim().isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(Icons.location_on_outlined,
                                    size: 14, color: Color(0xFF8A9099)),
                                const SizedBox(width: 3),
                                Flexible(
                                  child: Text(
                                    [
                                      if (doctor.zone.trim().isNotEmpty) doctor.zone,
                                      if (doctor.experience.trim().isNotEmpty)
                                        doctor.experience,
                                    ].join('  ·  '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF8A9099),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFEDEFF2)),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildCardAction(
                        icon: Icons.share_outlined,
                        label: 'Share profile',
                        color: const Color(0xFF4B5160),
                        onTap: () => _shareDoctor(doctor),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _buildCardAction(
                        icon: Icons.person_outline,
                        label: 'View profile',
                        color: const Color(0xFF4B5160),
                        onTap: () => _showDoctorDetails(doctor),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFieldSpecialityTag(Doctor doctor, Color themeColor) {
    final label = doctor.fieldSpecialityLabel;
    if (label.isEmpty) return const SizedBox.shrink();
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1F2),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(_specialtyIcon(doctor.specialty), size: 12, color: themeColor),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: themeColor,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardAction({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
    Color? background,
  }) {
    return Material(
      color: background ?? const Color(0xFFF4F6F8),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: SizedBox(
          height: 38,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 16, color: color),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDoctorAvatar(String imageUrl, {double size = 56}) {
    return ClipOval(
      child: SizedBox(
        height: size,
        width: size,
        child: imageUrl.trim().isEmpty
            ? Image.asset('assets/images/user3.png', fit: BoxFit.cover)
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Image.asset('assets/images/user3.png', fit: BoxFit.cover);
                },
              ),
      ),
    );
  }

  void _showAddDoctorInstructions() {
    final themeColor = ColorHelperClass.getColorFromHex(ColorResources.red_color);

    const instructions = [
      'The doctor you propose to add must be from Maheshwari community.',
      'He should be prepared to become member of the Mandal, if he is not at the moment.',
      'Please fill up his details and submit.',
    ];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, size: 22, color: themeColor),
                      const SizedBox(width: 8),
                      const Text(
                        'Instructions',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () => Navigator.pop(dialogContext),
                        child: Icon(Icons.close, size: 26, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Divider(color: Colors.grey[300]),
                  const SizedBox(height: 12),
                  ...List.generate(instructions.length, (index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${index + 1}. ',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: themeColor,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              instructions[index],
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.4,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red[200]!),
                    ),
                    child: Text(
                      'Mandal office would go thru and then make this live.',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.red[800],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddDoctorChoiceView(
                              onAddDoctor: _showAddDoctorBottomSheet,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'I understand, Submit',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAddDoctorBottomSheet(SearchData? member, AddDoctorRepository repository) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddDoctorBottomSheet(
        member: member,
        repository: repository,
      ),
    );
  }
}

class _ClinicAddressEntry {
  final TextEditingController name = TextEditingController();
  final TextEditingController phone = TextEditingController();
  final TextEditingController pincode = TextEditingController();
  final TextEditingController flatNo = TextEditingController();
  final TextEditingController address = TextEditingController();
  final TextEditingController area = TextEditingController();
  String? cityId;
  String? stateId;
  String? countryId;

  void clearText() {
    name.clear();
    phone.clear();
    pincode.clear();
    flatNo.clear();
    address.clear();
    area.clear();
    cityId = null;
    stateId = null;
    countryId = null;
  }

  void dispose() {
    name.dispose();
    phone.dispose();
    pincode.dispose();
    flatNo.dispose();
    address.dispose();
    area.dispose();
  }
}

class _AffiliationEntry {
  final TextEditingController narration = TextEditingController();

  void dispose() => narration.dispose();
}

class AddDoctorBottomSheet extends StatefulWidget {
  final SearchData? member;
  final AddDoctorRepository repository;

  const AddDoctorBottomSheet({
    super.key,
    this.member,
    required this.repository,
  });

  @override
  State<AddDoctorBottomSheet> createState() => _AddDoctorBottomSheetState();
}

class _AddDoctorBottomSheetState extends State<AddDoctorBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _sheetMessengerKey = GlobalKey<ScaffoldMessengerState>();
  final _registerRepo = RegisterRepository();
  final _profileRepo = UpdateProfileRepository();
  final ImagePicker _picker = ImagePicker();
  File? _profileImage;

  // Personal info
  final _firstNameController = TextEditingController();
  final _middleNameController = TextEditingController();
  final _surnameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _alternateMobileController = TextEditingController();
  final _whatsappController = TextEditingController();

  static const int _maxClinics = 5;

  final List<_ClinicAddressEntry> _clinics = [_ClinicAddressEntry()];
  final List<_AffiliationEntry> _affiliations = [_AffiliationEntry()];

  bool _isLocationLoading = true;
  List<CountryData> _countries = [];
  List<StateData> _states = [];
  List<CityData> _cities = [];

  bool _isSubmitting = false;
  bool _isSpecLoading = true;
  String? _specError;
  List<OccuptionSpecData> _specializations = [];
  String? _fieldId;
  bool _isSpecialityLoading = false;
  String? _specialityError;
  List<OccuptionSpecSubCategoryData> _specialities = [];
  String? _specialityId;

  @override
  void initState() {
    super.initState();
    final member = widget.member;
    if (member != null) {
      _firstNameController.text = _memberText(member.firstName);
      _middleNameController.text = _memberText(member.middleName);
      _surnameController.text = _memberText(member.lastName);
      _mobileController.text = _memberText(member.mobile);
      _emailController.text = _memberText(member.email);
    }
    _loadLocations();
    _loadDoctorSpecializations();
  }

  String _memberText(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty || text.toLowerCase() == 'null') return '';
    return text;
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _middleNameController.dispose();
    _surnameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _alternateMobileController.dispose();
    _whatsappController.dispose();
    for (final clinic in _clinics) {
      clinic.dispose();
    }
    for (final affiliation in _affiliations) {
      affiliation.dispose();
    }
    super.dispose();
  }

  Future<void> _loadDoctorSpecializations() async {
    try {
      final occupations = await _profileRepo.userOccupationDataApi();
      String? professionId;

      for (final occupation in occupations.data ?? []) {
        final id = occupation.id?.toString() ?? '';
        if (id.isEmpty) continue;
        try {
          final professions = await _profileRepo.userOccutionPreCodeApi({
            'occupation_id': id,
          });
          final doctor = (professions.data ?? []).firstWhereOrNull(
            (item) => (item.name ?? '').trim().toLowerCase() == 'doctor',
          );
          if (doctor != null && (doctor.id ?? '').toString().isNotEmpty) {
            professionId = doctor.id.toString();
            break;
          }
        } catch (e) {
          debugPrint('Occupation $id has no doctor profession: $e');
        }
      }

      List<OccuptionSpecData> specs = [];
      final specProfessionId = professionId ?? '10';
      if (specProfessionId.isNotEmpty) {
        final response = await _profileRepo.userOccutionSpectionCodeApi({
          'occupation_profession_id': specProfessionId,
        });
        specs = (response.data ?? []).where((item) {
          final id = (item.id ?? '').toString().trim();
          final occupationId = (item.occupationId ?? '').trim();
          return id.isNotEmpty &&
              (occupationId.isEmpty || occupationId == '3');
        }).toList();
        specs.sort(
          (a, b) => (a.name ?? '')
              .toLowerCase()
              .compareTo((b.name ?? '').toLowerCase()),
        );
      }

      if (!mounted) return;
      setState(() {
        _specializations = specs;
        _isSpecLoading = false;
        _specError = specs.isEmpty ? 'Field list is unavailable.' : null;
      });
    } catch (e) {
      debugPrint('❌ Error loading doctor specialities: $e');
      if (!mounted) return;
      setState(() {
        _isSpecLoading = false;
        _specError = 'Unable to load field.';
      });
    }
  }

  Future<void> _loadSpecialities(String specializationId) async {
    setState(() {
      _isSpecialityLoading = true;
      _specialityError = null;
      _specialities = [];
      _specialityId = null;
    });

    try {
      final response = await _profileRepo
          .userOccutionSpectionSubCategoryApi(specializationId);
      final items = (response.data ?? []).where((item) {
        final id = (item.specializationSubCategoryId ?? '').trim();
        final name = (item.specializationSubCategoryName ?? '').trim();
        return id.isNotEmpty &&
            name.isNotEmpty &&
            name.toLowerCase() != 'null';
      }).toList()
        ..sort(
          (a, b) => (a.specializationSubCategoryName ?? '')
              .toLowerCase()
              .compareTo((b.specializationSubCategoryName ?? '').toLowerCase()),
        );

      if (!mounted || _fieldId != specializationId) return;
      setState(() {
        _specialities = items;
        _isSpecialityLoading = false;
        _specialityError = items.isEmpty ? 'No speciality for this field.' : null;
      });
    } catch (e) {
      debugPrint('No speciality for specialization $specializationId: $e');
      if (!mounted || _fieldId != specializationId) return;
      setState(() {
        _specialities = [];
        _isSpecialityLoading = false;
        _specialityError = 'No speciality for this field.';
      });
    }
  }

  Future<void> _loadLocations() async {
    try {
      final results = await Future.wait([
        _registerRepo.CountryApi(),
        _registerRepo.StateApi(),
        _registerRepo.CityApi(),
      ]);
      if (!mounted) return;
      setState(() {
        _countries = (results[0] as CountryModelClass).data ?? [];
        _states = (results[1] as StateModelClass).data ?? [];
        _cities = (results[2] as CityModelClass).data ?? [];
        _isLocationLoading = false;
        for (final clinic in _clinics) {
          _applyDefaultLocation(clinic);
        }
      });
    } catch (e) {
      debugPrint('❌ Error loading locations: $e');
      if (!mounted) return;
      setState(() => _isLocationLoading = false);
    }
  }

  void _applyDefaultLocation(_ClinicAddressEntry clinic) {
    final india = _countries.firstWhereOrNull(
      (country) => (country.countryName ?? '').trim().toLowerCase() == 'india',
    );
    final maharashtra = _states.firstWhereOrNull((state) {
      final name = (state.stateName ?? '').trim().toLowerCase();
      return name == 'maharashtra' || name == 'maharastra' || name == 'mahastra';
    });
    clinic.countryId ??= india?.id ?? maharashtra?.countryId;
    if (maharashtra != null &&
        (clinic.countryId == null || maharashtra.countryId == clinic.countryId)) {
      clinic.stateId ??= maharashtra.id;
      clinic.countryId ??= maharashtra.countryId;
    }
  }

  // States filtered by the selected country
  List<StateData> _statesFor(String? countryId) {
    if (countryId == null) return _states;
    return _states.where((s) => s.countryId == countryId).toList();
  }

  // Cities filtered by the selected state, or country when no state is selected
  List<CityData> _citiesFor(String? stateId, String? countryId) {
    if (stateId != null) {
      return _cities.where((c) => c.stateId == stateId).toList();
    }
    if (countryId != null) {
      return _cities.where((c) => c.countryId == countryId).toList();
    }
    return _cities;
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? picked = await _picker.pickImage(
        source: source,
        imageQuality: 70,
        maxWidth: 1024,
      );
      if (picked != null && mounted) {
        setState(() => _profileImage = File(picked.path));
      }
    } catch (e) {
      debugPrint('❌ Error picking image: $e');
    }
  }

  void _showImageSourcePicker() {
    final themeColor = ColorHelperClass.getColorFromHex(ColorResources.red_color);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.camera_alt_outlined, color: themeColor),
                title: const Text('Take Photo'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library_outlined, color: themeColor),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(ImageSource.gallery);
                },
              ),
              if (_profileImage != null)
                ListTile(
                  leading: const Icon(Icons.delete_outline, color: Colors.red),
                  title: const Text('Remove Photo'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    setState(() => _profileImage = null);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  String? _requiredValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter $fieldName';
    }
    return null;
  }

  String? _emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final emailRegex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? _mobileValidator(String? value, {bool required = false}) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'Please enter mobile number' : null;
    }
    if (!RegExp(r'^[0-9]{10}$').hasMatch(value.trim())) {
      return 'Please enter a valid 10 digit number';
    }
    return null;
  }

  String? _pincodeValidator(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!RegExp(r'^[0-9]{6}$').hasMatch(value.trim())) {
      return 'Please enter a valid 6 digit pincode';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    final selectedField = _specializations.firstWhereOrNull(
      (item) => item.id?.toString() == _fieldId,
    );
    final occupationId = AddDoctorRequest.parseId(selectedField?.occupationId);
    final professionId = AddDoctorRequest.parseId(selectedField?.occupationProfessionId);
    final specializationId = AddDoctorRequest.parseId(selectedField?.id);
    if (occupationId == null || professionId == null || specializationId == null) {
      _showMessage('Selected field is missing occupation details. Please choose it again.');
      return;
    }

    final addresses = _clinicAddresses();
    if (addresses.isEmpty) {
      _showMessage('Please add a clinic address.');
      return;
    }
    if (addresses.any((address) => address.countryId == null)) {
      _showMessage('Please select a country for each clinic address.');
      return;
    }

    final session = await SessionManager.getSession();
    final createdBy = AddDoctorRequest.parseId(session?.memberId);
    if (!mounted) return;
    if (createdBy == null || createdBy <= 0) {
      _showMessage('Login session expired. Please login again.');
      return;
    }

    final memberId = AddDoctorRequest.parseId(widget.member?.memberId);
    final affiliations = _affiliations
        .map((item) => item.narration.text.trim())
        .where((item) => item.isNotEmpty)
        .toList();
    final request = AddDoctorRequest(
      firstName: _firstNameController.text.trim(),
      middleName: AddDoctorRequest.emptyToNull(_middleNameController.text),
      lastName: _surnameController.text.trim(),
      mobile: AddDoctorRequest.emptyToNull(_mobileController.text),
      email: AddDoctorRequest.emptyToNull(_emailController.text),
      createdBy: createdBy,
      memberId: memberId,
      occupations: [
        AddDoctorOccupation(
          occupationId: occupationId,
          occupationProfessionId: professionId,
          occupationSpecializationId: specializationId,
          occupationSpecializationSubCategoryId:
              AddDoctorRequest.parseId(_specialityId),
        ),
      ],
      addresses: addresses,
      affiliations: affiliations,
    );

    setState(() => _isSubmitting = true);
    try {
      final response = await widget.repository.addDoctor(request);
      if (!mounted) return;
      if (response.status != true) {
        setState(() => _isSubmitting = false);
        _showMessage(response.message ?? 'Unable to add doctor.');
        return;
      }

      setState(() => _isSubmitting = false);
      _showMessage(
        response.message ??
            'Doctor details submitted. Mandal office will review and make it live.',
        success: true,
      );
      await Future.delayed(const Duration(milliseconds: 1600));
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showMessage(_errorMessage(e));
    }
  }

  List<AddDoctorAddress> _clinicAddresses() {
    final addresses = <AddDoctorAddress>[];
    for (final clinic in _clinics) {
      final clinicName = AddDoctorRequest.emptyToNull(clinic.name.text);
      final clinicPhone = AddDoctorRequest.emptyToNull(clinic.phone.text);
      final flatNo = AddDoctorRequest.emptyToNull(clinic.flatNo.text);
      final address = AddDoctorRequest.emptyToNull(clinic.address.text);
      final areaName = AddDoctorRequest.emptyToNull(clinic.area.text);
      final pincode = AddDoctorRequest.parseId(clinic.pincode.text);
      final hasDetails = clinicName != null ||
          clinicPhone != null ||
          flatNo != null ||
          address != null ||
          areaName != null ||
          pincode != null;
      if (!hasDetails) continue;

      addresses.add(
        AddDoctorAddress(
          addressType: 'office',
          clinicName: clinicName,
          clinicPhone: clinicPhone,
          flatNo: flatNo,
          address: address,
          areaName: areaName,
          cityId: AddDoctorRequest.parseId(clinic.cityId),
          stateId: AddDoctorRequest.parseId(clinic.stateId),
          countryId: AddDoctorRequest.parseId(clinic.countryId),
          pincode: pincode,
        ),
      );
    }
    return addresses;
  }

  void _showMessage(String message, {bool success = false}) {
    final messenger = _sheetMessengerKey.currentState ?? ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        backgroundColor: success
            ? const Color(0xFF2E9E5B)
            : ColorHelperClass.getColorFromHex(ColorResources.red_color),
      ),
    );
  }

  String _errorMessage(Object error) {
    final text = error.toString();
    final start = text.indexOf('{');
    if (start >= 0) {
      try {
        final decoded = jsonDecode(text.substring(start));
        if (decoded is Map) {
          final errors = decoded['errors'];
          if (errors is Map && errors.isNotEmpty) {
            return errors.values.first.toString();
          }
          if (decoded['message'] != null) {
            return decoded['message'].toString();
          }
        }
      } catch (_) {}
    }
    return 'Unable to add doctor. Please try again.';
  }

  InputDecoration _inputDecoration(String label, IconData icon, {String? hintText}) {
    final themeColor = ColorHelperClass.getColorFromHex(ColorResources.red_color);

    return InputDecoration(
      labelText: label,
      hintText: hintText,
      hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF9AA0A8)),
      counterText: '',
      prefixIcon: Icon(icon, color: Colors.grey[600], size: 20),
      filled: true,
      fillColor: Colors.grey[100],
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: themeColor),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    int? maxLength,
    int maxLines = 1,
    String? hintText,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        maxLength: maxLength,
        maxLines: maxLines,
        textCapitalization: keyboardType == TextInputType.text
            ? TextCapitalization.words
            : TextCapitalization.none,
        decoration: _inputDecoration(label, icon, hintText: hintText),
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required IconData icon,
    required String? value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
    String keyPrefix = '',
    bool? loading,
    String? Function(String?)? validator,
  }) {
    final isLoading = loading ?? _isLocationLoading;
    // Drop the selection if it is not in the current (filtered) list
    final selected =
        items.any((item) => item.value == value) ? value : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: DropdownButtonFormField<String>(
        key: ValueKey('$keyPrefix-$label-$selected-${items.length}'),
        value: selected,
        isExpanded: true,
        items: items,
        onChanged: isLoading ? null : onChanged,
        validator: validator,
        menuMaxHeight: 350,
        decoration: _inputDecoration(label, icon).copyWith(
          suffixIcon: isLoading
              ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : null,
        ),
      ),
    );
  }

  List<DropdownMenuItem<String>> _specializationItems() {
    final seen = <String>{};
    final items = <DropdownMenuItem<String>>[];
    for (final spec in _specializations) {
      final id = spec.id?.toString() ?? '';
      final name = (spec.name ?? '').trim();
      if (id.isEmpty || name.isEmpty || !seen.add(id)) continue;
      items.add(
        DropdownMenuItem<String>(
          value: id,
          child: Text(name, overflow: TextOverflow.ellipsis),
        ),
      );
    }
    return items;
  }

  List<DropdownMenuItem<String>> _specialityItems() {
    final seen = <String>{};
    final items = <DropdownMenuItem<String>>[];
    for (final item in _specialities) {
      final id = item.specializationSubCategoryId?.toString() ?? '';
      final name = (item.specializationSubCategoryName ?? '').trim();
      if (id.isEmpty || name.isEmpty || !seen.add(id)) continue;
      items.add(
        DropdownMenuItem<String>(
          value: id,
          child: Text(name, overflow: TextOverflow.ellipsis),
        ),
      );
    }
    return items;
  }

  Widget _buildSpecialityDropdown() {
    const label = 'Speciality *';
    const icon = Icons.local_hospital_outlined;

    if (_fieldId == null) {
      return _buildDropdown(
        label: label,
        icon: icon,
        keyPrefix: 'speciality-empty',
        value: null,
        loading: false,
        items: const [],
        validator: (_) => 'Please select field first',
        onChanged: (_) {},
      );
    }

    if (_isSpecialityLoading) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: InputDecorator(
          decoration: _inputDecoration(label, icon).copyWith(
            suffixIcon: const Padding(
              padding: EdgeInsets.all(14),
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
          child: Text(
            'Loading...',
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
        ),
      );
    }

    if (_specialities.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: InputDecorator(
          decoration: _inputDecoration(label, icon),
          child: Text(
            _specialityError ?? 'No speciality for this field.',
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
        ),
      );
    }

    return _buildDropdown(
      label: label,
      icon: icon,
      keyPrefix: 'speciality-$_fieldId',
      value: _specialityId,
      loading: false,
      items: _specialityItems(),
      validator: (selected) {
        if (selected == null || selected.trim().isEmpty) {
          return 'Please select speciality';
        }
        return null;
      },
      onChanged: (value) => setState(() => _specialityId = value),
    );
  }

  Widget _buildSpecializationDropdown({
    required String label,
    required IconData icon,
    required String? value,
    required ValueChanged<String?> onChanged,
    required String requiredMessage,
  }) {
    if (_isSpecLoading) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: InputDecorator(
          decoration: _inputDecoration(label, icon).copyWith(
            suffixIcon: const Padding(
              padding: EdgeInsets.all(14),
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
          child: Text(
            'Loading...',
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
        ),
      );
    }

    if (_specializations.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: InputDecorator(
          decoration: _inputDecoration(label, icon),
          child: Text(
            _specError ?? 'No options available',
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
        ),
      );
    }

    return _buildDropdown(
      label: label,
      icon: icon,
      keyPrefix: 'spec',
      value: value,
      loading: false,
      items: _specializationItems(),
      validator: (selected) {
        if (selected == null || selected.trim().isEmpty) return requiredMessage;
        return null;
      },
      onChanged: onChanged,
    );
  }

  Widget _buildSectionTitle(String title, IconData icon, {VoidCallback? onRemove}) {
    final themeColor = ColorHelperClass.getColorFromHex(ColorResources.red_color);

    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 14),
      child: Row(
        children: [
          Icon(icon, size: 20, color: themeColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ),
          if (onRemove != null)
            IconButton(
              onPressed: onRemove,
              visualDensity: VisualDensity.compact,
              tooltip: 'Remove',
              icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
            ),
        ],
      ),
    );
  }

  void _addClinic() {
    if (_clinics.length >= _maxClinics) return;
    final clinic = _ClinicAddressEntry();
    _applyDefaultLocation(clinic);
    setState(() => _clinics.add(clinic));
  }

  void _removeClinic(int index) {
    if (_clinics.length == 1) {
      setState(() {
        _clinics.first.clearText();
        _applyDefaultLocation(_clinics.first);
      });
      return;
    }
    final clinic = _clinics[index];
    setState(() => _clinics.removeAt(index));
    WidgetsBinding.instance.addPostFrameCallback((_) => clinic.dispose());
  }

  void _addAffiliation() {
    setState(() => _affiliations.add(_AffiliationEntry()));
  }

  void _removeAffiliation(int index) {
    if (_affiliations.length == 1) {
      setState(() => _affiliations.first.narration.clear());
      return;
    }
    final entry = _affiliations[index];
    setState(() => _affiliations.removeAt(index));
    WidgetsBinding.instance.addPostFrameCallback((_) => entry.dispose());
  }

  Widget _buildClinicAddress(int index) {
    final clinic = _clinics[index];
    final title = _clinics.length == 1
        ? 'Clinic Address'
        : 'Clinic Address ${index + 1}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionTitle(
          title,
          Icons.local_hospital_outlined,
          onRemove: _clinics.length > 1 ? () => _removeClinic(index) : null,
        ),
        _buildTextField(
          controller: clinic.name,
          label: 'Clinic / Hospital Name',
          icon: Icons.local_hospital_outlined,
        ),
        _buildTextField(
          controller: clinic.phone,
          label: 'Clinic Phone',
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          maxLength: 12,
        ),
        _buildTextField(
          controller: clinic.flatNo,
          label: 'Flat / Office no',
          icon: Icons.business_outlined,
        ),
        _buildTextField(
          controller: clinic.address,
          label: 'Address',
          icon: Icons.location_on_outlined,
          maxLines: 2,
        ),
        _buildTextField(
          controller: clinic.area,
          label: 'Area / Locality',
          icon: Icons.signpost_outlined,
        ),
        ..._buildLocationDropdowns(
          keyPrefix: 'clinic-$index',
          cityId: clinic.cityId,
          stateId: clinic.stateId,
          countryId: clinic.countryId,
          onChanged: (cityId, stateId, countryId) {
            setState(() {
              clinic.cityId = cityId;
              clinic.stateId = stateId;
              clinic.countryId = countryId;
            });
          },
        ),
        _buildTextField(
          controller: clinic.pincode,
          label: 'Pincode',
          icon: Icons.pin_drop_outlined,
          keyboardType: TextInputType.number,
          maxLength: 6,
          validator: _pincodeValidator,
        ),
      ],
    );
  }

  Widget _buildProfileImagePicker() {
    final themeColor = ColorHelperClass.getColorFromHex(ColorResources.red_color);

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Center(
        child: GestureDetector(
          onTap: _showImageSourcePicker,
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.grey[200],
                    backgroundImage: _profileImage != null
                        ? FileImage(_profileImage!)
                        : const AssetImage('assets/images/user3.png')
                            as ImageProvider,
                  ),
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: themeColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _profileImage != null ? 'Change Profile Image' : 'Upload Profile Image',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: themeColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// City, State and Country dropdowns. Picking a city fills its state and
  /// country; changing state or country clears selections that no longer match.
  List<Widget> _buildLocationDropdowns({
    required String? cityId,
    required String? stateId,
    required String? countryId,
    required void Function(String? cityId, String? stateId, String? countryId) onChanged,
    String keyPrefix = '',
  }) {
    final cities = _citiesFor(stateId, countryId);
    final states = _statesFor(countryId);

    return [
      _buildDropdown(
        label: 'City',
        icon: Icons.location_city_outlined,
        keyPrefix: keyPrefix,
        value: cityId,
        items: cities
            .map((city) => DropdownMenuItem<String>(
                  value: city.id,
                  child: Text(city.cityName ?? '', overflow: TextOverflow.ellipsis),
                ))
            .toList(),
        onChanged: (value) {
          final city = _cities.firstWhereOrNull((c) => c.id == value);
          onChanged(value, city?.stateId ?? stateId, city?.countryId ?? countryId);
        },
      ),
      _buildDropdown(
        label: 'State',
        icon: Icons.map_outlined,
        keyPrefix: keyPrefix,
        value: stateId,
        items: states
            .map((state) => DropdownMenuItem<String>(
                  value: state.id,
                  child: Text(state.stateName ?? '', overflow: TextOverflow.ellipsis),
                ))
            .toList(),
        onChanged: (value) {
          final state = _states.firstWhereOrNull((s) => s.id == value);
          final city = _cities.firstWhereOrNull((c) => c.id == cityId);
          onChanged(
            city?.stateId == value ? cityId : null,
            value,
            state?.countryId ?? countryId,
          );
        },
      ),
      _buildDropdown(
        label: 'Country',
        icon: Icons.public,
        keyPrefix: keyPrefix,
        value: countryId,
        items: _countries
            .map((country) => DropdownMenuItem<String>(
                  value: country.id,
                  child: Text(country.countryName ?? '', overflow: TextOverflow.ellipsis),
                ))
            .toList(),
        onChanged: (value) {
          final state = _states.firstWhereOrNull((s) => s.id == stateId);
          final city = _cities.firstWhereOrNull((c) => c.id == cityId);
          onChanged(
            city?.countryId == value ? cityId : null,
            state?.countryId == value ? stateId : null,
            value,
          );
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = ColorHelperClass.getColorFromHex(ColorResources.red_color);

    return ScaffoldMessenger(
      key: _sheetMessengerKey,
      child: Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: false,
      body: Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 12),
              height: 4,
              width: 40,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Icon(Icons.person_add_alt_1, color: themeColor),
                  const SizedBox(width: 8),
                  const Text(
                    'Add Doctor',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.close, size: 26, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            const Divider(),
            // Form
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Personal Info
                      _buildSectionTitle('Personal Info', Icons.person_outline),
                      _buildProfileImagePicker(),
                      _buildTextField(
                        controller: _firstNameController,
                        label: 'First Name *',
                        icon: Icons.person_outline,
                        validator: (value) => _requiredValidator(value, 'first name'),
                      ),
                      _buildTextField(
                        controller: _middleNameController,
                        label: 'Middle Name',
                        icon: Icons.person_outline,
                      ),
                      _buildTextField(
                        controller: _surnameController,
                        label: 'Surname *',
                        icon: Icons.person_outline,
                        validator: (value) => _requiredValidator(value, 'surname'),
                      ),
                      _buildTextField(
                        controller: _emailController,
                        label: 'Email Address',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: _emailValidator,
                      ),
                      _buildTextField(
                        controller: _mobileController,
                        label: 'Mobile Number *',
                        icon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        validator: (value) => _mobileValidator(value, required: true),
                      ),
                      _buildTextField(
                        controller: _alternateMobileController,
                        label: 'Alternate Mobile',
                        icon: Icons.phone_android_outlined,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        validator: _mobileValidator,
                      ),
                      _buildTextField(
                        controller: _whatsappController,
                        label: 'WhatsApp Number',
                        icon: Icons.chat_outlined,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        validator: _mobileValidator,
                      ),

                      _buildSectionTitle('Field & Speciality', Icons.medical_services_outlined),
                      _buildSpecializationDropdown(
                        label: 'Field *',
                        icon: Icons.category_outlined,
                        value: _fieldId,
                        requiredMessage: 'Please select field',
                        onChanged: (value) {
                          if (value == null || value == _fieldId) return;
                          setState(() => _fieldId = value);
                          _loadSpecialities(value);
                        },
                      ),
                      _buildSpecialityDropdown(),

                      _buildSectionTitle('Hospital Affiliated with', Icons.account_balance_outlined),
                      for (var i = 0; i < _affiliations.length; i++) ...[
                        if (_affiliations.length > 1)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                Text(
                                  'Hospital Affiliated with ${i + 1}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF4B5160),
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  onPressed: () => _removeAffiliation(i),
                                  visualDensity: VisualDensity.compact,
                                  tooltip: 'Remove',
                                  icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                                ),
                              ],
                            ),
                          ),
                        _buildTextField(
                          controller: _affiliations[i].narration,
                          label: 'Hospital Affiliated with',
                          hintText: 'Enter Hospital Affiliated with',
                          icon: Icons.local_hospital_outlined,
                        ),
                      ],
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: _addAffiliation,
                          icon: Icon(Icons.add, color: themeColor),
                          label: Text(
                            'Add hospital affiliated with',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: themeColor,
                            ),
                          ),
                        ),
                      ),

                      for (var i = 0; i < _clinics.length; i++) _buildClinicAddress(i),
                      if (_clinics.length < _maxClinics)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: _addClinic,
                            icon: Icon(Icons.add, color: themeColor),
                            label: Text(
                              'Add clinic address',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: themeColor,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            // Submit button
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Submit',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
        ),
        ),
      ),
      ),
    );
  }
}

class _FieldFilterResult {
  final String? field;
  final String? speciality;
  final bool cleared;

  const _FieldFilterResult.selected(this.field, this.speciality) : cleared = false;

  const _FieldFilterResult.cleared()
      : field = null,
        speciality = null,
        cleared = true;
}

class _FieldSpecialityFilterSheet extends StatefulWidget {
  final Color themeColor;
  final List<String> fields;
  final List<String> Function(String field) specialitiesFor;
  final String? selectedField;
  final String? selectedSpeciality;

  const _FieldSpecialityFilterSheet({
    required this.themeColor,
    required this.fields,
    required this.specialitiesFor,
    required this.selectedField,
    required this.selectedSpeciality,
  });

  @override
  State<_FieldSpecialityFilterSheet> createState() => _FieldSpecialityFilterSheetState();
}

class _FieldSpecialityFilterSheetState extends State<_FieldSpecialityFilterSheet> {
  String? _field;

  @override
  void initState() {
    super.initState();
    _field = widget.selectedField;
  }

  bool _same(String? left, String? right) {
    return (left ?? '').trim().toLowerCase() == (right ?? '').trim().toLowerCase();
  }

  List<String> get _specialities {
    final field = _field;
    if (field == null) return const [];
    return widget.specialitiesFor(field);
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.72;
    final specialities = _specialities;

    return SafeArea(
      child: SizedBox(
        height: height,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE0E0E0),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Filter',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1F2430),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, const _FieldFilterResult.cleared()),
                    child: Text(
                      'Clear',
                      style: TextStyle(
                        color: widget.themeColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE6E8EC)),
            const Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(12, 10, 12, 8),
                    child: Text(
                      'Field',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF8A9099),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16, 10, 16, 8),
                    child: Text(
                      'Speciality',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF8A9099),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 1, color: Color(0xFFE6E8EC)),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 2,
                    child: ColoredBox(
                      color: const Color(0xFFF4F6F8),
                      child: ListView(
                        children: [
                          _fieldTile(null),
                          for (final field in widget.fields) _fieldTile(field),
                        ],
                      ),
                    ),
                  ),
                  const VerticalDivider(width: 1, color: Color(0xFFE6E8EC)),
                  Expanded(
                    flex: 3,
                    child: ListView(
                      children: [
                        if (_field == null)
                          _specialityTile(
                            label: 'All doctors',
                            selected: widget.selectedField == null,
                            onTap: () => Navigator.pop(
                              context,
                              const _FieldFilterResult.cleared(),
                            ),
                          )
                        else ...[
                          _specialityTile(
                            label: 'All',
                            selected: _same(widget.selectedField, _field) &&
                                widget.selectedSpeciality == null,
                            onTap: () => Navigator.pop(
                              context,
                              _FieldFilterResult.selected(_field, null),
                            ),
                          ),
                          if (specialities.isEmpty)
                            const Padding(
                              padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
                              child: Text(
                                'No speciality for this field',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF8A9099),
                                ),
                              ),
                            )
                          else
                            for (final speciality in specialities)
                              _specialityTile(
                                label: speciality,
                                selected: _same(widget.selectedField, _field) &&
                                    _same(widget.selectedSpeciality, speciality),
                                onTap: () => Navigator.pop(
                                  context,
                                  _FieldFilterResult.selected(_field, speciality),
                                ),
                              ),
                        ],
                      ],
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

  Widget _fieldTile(String? field) {
    final selected = field == null ? _field == null : _same(_field, field);
    final label = field ?? 'All';
    return Material(
      color: selected ? Colors.white : Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => _field = field),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: selected ? widget.themeColor : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? widget.themeColor : const Color(0xFF1F2430),
            ),
          ),
        ),
      ),
    );
  }

  Widget _specialityTile({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? widget.themeColor : const Color(0xFF1F2430),
                ),
              ),
            ),
            if (selected) Icon(Icons.check, size: 18, color: widget.themeColor),
          ],
        ),
      ),
    );
  }
}

class _DoctorFilterField {
  final String name;
  final List<String> specialities;

  const _DoctorFilterField(this.name, this.specialities);
}

class _HospitalDoctorsPage extends StatelessWidget {
  final String hospital;
  final List<Doctor> doctors;
  final Widget Function(Doctor doctor) doctorCard;

  const _HospitalDoctorsPage({
    required this.hospital,
    required this.doctors,
    required this.doctorCard,
  });

  @override
  Widget build(BuildContext context) {
    final logoColor = ColorHelperClass.getColorFromHex(ColorResources.logo_color);
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        backgroundColor: logoColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          hospital,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        physics: const BouncingScrollPhysics(),
        itemCount: doctors.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) => doctorCard(doctors[index]),
      ),
    );
  }
}

class Doctor {
  final String name;
  final String memberCode;
  final String specialty;
  final String mobileNumber;
  final String imageUrl;
  final String email;
  final String experience;
  final String clinicName;
  final List<String> affiliations;
  final String address;
  final String zone;
  final String? category;
  final List<String> fields;
  final List<String> specialities;
  final int addedOrder;

  Doctor({
    required this.name,
    this.memberCode = '',
    required this.specialty,
    required this.mobileNumber,
    required this.imageUrl,
    required this.email,
    required this.experience,
    required this.clinicName,
    this.affiliations = const [],
    required this.address,
    required this.zone,
    this.category,
    this.fields = const [],
    this.specialities = const [],
    this.addedOrder = 0,
  });

  /// Category within the specialty; doctors without one sit under the specialty itself
  String get categoryName => category ?? specialty;

  String get fieldLabel {
    return (fields.isNotEmpty ? fields.join(', ') : specialty).trim();
  }

  String get specialityLabel {
    final speciality =
        (specialities.isNotEmpty ? specialities.join(', ') : (category ?? '')).trim();
    if (speciality.isEmpty || speciality.toLowerCase() == fieldLabel.toLowerCase()) {
      return '';
    }
    return speciality;
  }

  String get fieldSpecialityLabel {
    if (fieldLabel.isEmpty) return specialityLabel;
    if (specialityLabel.isEmpty) return fieldLabel;
    return '$fieldLabel - $specialityLabel';
  }
}

class SpecialtyCategory {
  final String name;
  final bool isService;

  const SpecialtyCategory(this.name, {this.isService = false});
}

const Map<String, List<SpecialtyCategory>> _specialtyCategories = {
  'Cardiologist': [
    SpecialtyCategory('Cardiologist'),
    SpecialtyCategory('Cardiologist Opinion', isService: true),
    SpecialtyCategory('Interventional Cardiologist'),
    SpecialtyCategory('Vascular Cardiologist'),
    SpecialtyCategory('Pediatric Cardiologist'),
    SpecialtyCategory('Preventive Cardiologist And Rehabilitation Specialist'),
    SpecialtyCategory('Veterinary Cardiologist'),
    SpecialtyCategory('Invasive Cardiologist'),
  ],
  'Dermatologist': [
    SpecialtyCategory('Dermatologist'),
    SpecialtyCategory('Dermatologist Opinion', isService: true),
    SpecialtyCategory('Cosmetic Dermatologist'),
    SpecialtyCategory('Pediatric Dermatologist'),
    SpecialtyCategory('Trichologist'),
    SpecialtyCategory('Dermatosurgeon'),
  ],
  'Neurologist': [
    SpecialtyCategory('Neurologist'),
    SpecialtyCategory('Neurologist Opinion', isService: true),
    SpecialtyCategory('Pediatric Neurologist'),
    SpecialtyCategory('Neurosurgeon'),
    SpecialtyCategory('Neurophysician'),
  ],
  'Pediatrician': [
    SpecialtyCategory('Pediatrician'),
    SpecialtyCategory('Pediatric Consultation', isService: true),
    SpecialtyCategory('Neonatologist'),
    SpecialtyCategory('Pediatric Surgeon'),
  ],
  'Orthopedic': [
    SpecialtyCategory('Orthopedic'),
    SpecialtyCategory('Orthopedic Opinion', isService: true),
    SpecialtyCategory('Joint Replacement Surgeon'),
    SpecialtyCategory('Spine Surgeon'),
    SpecialtyCategory('Sports Medicine Specialist'),
    SpecialtyCategory('Pediatric Orthopedic'),
  ],
  'Gynecologist': [
    SpecialtyCategory('Gynecologist'),
    SpecialtyCategory('Gynecologist Opinion', isService: true),
    SpecialtyCategory('Obstetrician'),
    SpecialtyCategory('Infertility Specialist'),
    SpecialtyCategory('Gynecologic Oncologist'),
  ],
  'General Physician': [
    SpecialtyCategory('General Physician'),
    SpecialtyCategory('Doctor Home Visit', isService: true),
    SpecialtyCategory('Family Physician'),
    SpecialtyCategory('Internal Medicine Specialist'),
  ],
  'Ophthalmologist': [
    SpecialtyCategory('Ophthalmologist'),
    SpecialtyCategory('Eye Check-up', isService: true),
    SpecialtyCategory('Cataract Surgeon'),
    SpecialtyCategory('Retina Specialist'),
    SpecialtyCategory('Glaucoma Specialist'),
    SpecialtyCategory('Pediatric Ophthalmologist'),
  ],
};

List<SpecialtyCategory> specialtyCategoriesFor(String specialty) =>
    _specialtyCategories[specialty] ?? [SpecialtyCategory(specialty)];


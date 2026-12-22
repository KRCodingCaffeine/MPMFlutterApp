import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mpm/view/Matrimonial/Biodata/matrimonial_chacha_view.dart';
import 'package:mpm/view/Matrimonial/Biodata/matrimonial_education_view.dart';
import 'package:mpm/view/Matrimonial/Biodata/matrimonial_family_view.dart';
import 'package:mpm/view/Matrimonial/Biodata/matrimonial_mama_view.dart';
import 'package:mpm/view/Matrimonial/Biodata/matrimonial_nanihal_view.dart';
import 'package:mpm/view/Matrimonial/Biodata/matrimonial_occupation_view.dart';
import 'package:mpm/view/Matrimonial/Biodata/matrimonial_personal_view.dart';
import 'package:mpm/view/Matrimonial/Biodata/matrimonial_residence_view.dart';
import 'package:mpm/view/Matrimonial/Biodata/matrimonial_siblings_view.dart';
import 'package:mpm/view/Matrimonial/Biodata/matrimonial_references_view.dart';
import 'package:mpm/view/Matrimonial/Biodata/matrimonial_upload_view.dart';
import 'package:mpm/view/Matrimonial/matrimonial_store.dart';
import 'package:mpm/view/Matrimonial/matrimonial_theme.dart';
import 'package:mpm/view_model/controller/updateprofile/UdateProfileController.dart';

class CreateBiodataView extends StatefulWidget {
  const CreateBiodataView({super.key, this.existing, this.profileType});

  final MatrimonialBiodata? existing;
  final String? profileType;

  @override
  State<CreateBiodataView> createState() => _CreateBiodataViewState();
}

class _CreateBiodataViewState extends State<CreateBiodataView> {
  static const _headerYellow = Color(0xFFF5C400);
  static const _continueGreen = Color(0xFF1B8A4A);

  static const _stepTitles = [
    'Personal Details',
    'Education Details',
    'Occupation Details',
    'Family Details',
    'Brothers & Sisters Details',
    'Tauji, Chachaji & Bhuaji',
    'Nanihal Details',
    'Mamaji & Masiji',
    'Residence Address',
    'Upload Biodata',
    'References',
  ];
  static const _stepIcons = [
    Icons.person,
    Icons.menu_book,
    Icons.work_outline,
    Icons.family_restroom,
    Icons.people_outline,
    Icons.groups_outlined,
    Icons.groups,
    Icons.family_restroom_outlined,
    Icons.home_outlined,
    Icons.upload_file,
    Icons.verified,
  ];
  int? _step;
  String? _profileType;
  String? _biodataFile;
  String? _photoPath;
  String? _candidateMemberId;

  DateTime? _dob;
  String _heightFeet = '';
  String _heightInches = '';
  String _marital = '';
  String _birthHour = '';
  String _birthMinute = '';
  String _birthPeriod = '';
  String _bodyType = '';
  String _handicap = 'None';
  final _birthPlace = TextEditingController();
  String _birthState = '';
  String _complexion = '';
  final _facebook = TextEditingController();
  final _instagram = TextEditingController();
  final _linkedin = TextEditingController();
  final _about = TextEditingController();

  FamilyDetails _family = FamilyDetails();
  List<BiodataRelative> _siblings = [];
  List<BiodataRelative> _paternalRelatives = [];
  NanihalDetails _nanihal = NanihalDetails();
  List<BiodataRelative> _maternalRelatives = [];
  ResidenceDetails _residence = ResidenceDetails();
  List<BiodataReference> _references = [];

  String _graduation = '';
  final _graduationCollege = TextEditingController();
  String _graduationStatus = '';
  String _additionalGraduation = '';
  final _additionalGraduationCollege = TextEditingController();
  String _additionalGraduationStatus = '';
  String _masters = '';
  final _mastersCollege = TextEditingController();
  String _mastersStatus = '';
  String _additionalMasters = '';
  final _additionalMastersCollege = TextEditingController();
  String _additionalMastersStatus = '';
  String _phd = '';
  final _phdCollege = TextEditingController();
  String _phdStatus = '';
  final _professionalCourse = TextEditingController();
  final _professionalCollege = TextEditingController();
  String _professionalStatus = '';

  String _occupation = '';
  final _company = TextEditingController();
  final _nature = TextEditingController();
  String _income = '';
  final _workCity = TextEditingController();

  String _prefAgeFrom = '';
  String _prefAgeTo = '';
  String _prefHeight = '';
  String _prefEducation = '';
  String _prefOccupation = '';
  String _prefLocation = '';
  String _prefMarital = '';

  final Set<int> _savedSteps = {};

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _profileType = _normalizeProfileType(widget.profileType);
    if (existing != null) {
      _apply(existing);
    } else {
      _prefillFromProfile();
    }
  }

  String? _normalizeProfileType(String? value) {
    final type = (value ?? '').trim();
    if (type == 'Bride' || type.toLowerCase() == 'female') return 'Bride';
    if (type == 'Groom' || type.toLowerCase() == 'male') return 'Groom';
    return null;
  }

  void _apply(MatrimonialBiodata data) {
    _profileType = _normalizeProfileType(data.gender) ?? _profileType;
    _dob = data.dob;
    _heightFeet = data.heightFeet;
    _heightInches = data.heightInches;
    _marital = data.maritalStatus;
    _birthHour = data.birthHour;
    _birthMinute = data.birthMinute;
    _birthPeriod = data.birthPeriod;
    _bodyType = data.bodyType;
    _handicap = data.handicap.isEmpty ? 'None' : data.handicap;
    _birthPlace.text = data.birthPlace;
    _birthState = data.birthState;
    _complexion = data.complexion;
    _facebook.text = data.facebook;
    _instagram.text = data.instagram;
    _linkedin.text = data.linkedin;
    _about.text = data.about;
    final paths = data.photoPaths.isNotEmpty
        ? data.photoPaths
        : [if (data.photoPath != null && data.photoPath!.isNotEmpty) data.photoPath!];
    _biodataFile = paths.isEmpty ? null : paths.first;
    _family = data.familyDetails.copy();
    if (_family.fatherName.isEmpty) _family.fatherName = data.fatherName;
    if (_family.fatherOccupation.isEmpty) _family.fatherOccupation = data.fatherOccupation;
    if (_family.motherName.isEmpty) _family.motherName = data.motherName;
    if (_family.motherOccupation.isEmpty) _family.motherOccupation = data.motherOccupation;
    if (_family.structure.isEmpty) _family.structure = data.familyType;
    _siblings = data.siblings.map((item) => item.copy()).toList();
    _paternalRelatives = data.paternalRelatives.map((item) => item.copy()).toList();
    _nanihal = data.nanihalDetails.copy();
    if (_nanihal.maternalSurname.isEmpty && data.nanihalFamily.isNotEmpty) {
      _nanihal.nativePlace = data.nanihalFamily;
    }
    _maternalRelatives = data.maternalRelatives.map((item) => item.copy()).toList();
    _residence = ResidenceDetails(
      line1: data.residenceAddress,
      line2: data.residenceAddressLine2,
      pincode: data.residencePincode,
      city: data.residenceCity.isNotEmpty ? data.residenceCity : data.city,
      state: data.residenceState,
    );
    _graduation = data.graduation.isNotEmpty ? data.graduation : data.education;
    _graduationCollege.text = data.graduationCollege;
    _graduationStatus = data.graduationStatus;
    _additionalGraduation = data.additionalGraduation;
    _additionalGraduationCollege.text = data.additionalGraduationCollege;
    _additionalGraduationStatus = data.additionalGraduationStatus;
    _masters = data.masters;
    _mastersCollege.text = data.mastersCollege;
    _mastersStatus = data.mastersStatus;
    _additionalMasters = data.additionalMasters;
    _additionalMastersCollege.text = data.additionalMastersCollege;
    _additionalMastersStatus = data.additionalMastersStatus;
    _phd = data.phd;
    _phdCollege.text = data.phdCollege;
    _phdStatus = data.phdStatus;
    _professionalCourse.text = data.professionalCourse;
    _professionalCollege.text = data.professionalCollege;
    _professionalStatus = data.professionalStatus;
    _occupation = data.occupation;
    _company.text = data.company;
    _nature.text = data.natureOfBusiness;
    _income = data.income;
    _workCity.text = data.workCity;
    _references = data.references.map((item) => item.copy()).toList();
    if (_references.isEmpty && (data.referenceOneName.isNotEmpty || data.referenceTwoName.isNotEmpty)) {
      _references = [
        BiodataReference(
          name: data.referenceOneName,
          mobile: data.referenceOneMobile,
          relationship: data.referenceOneRelation,
        ),
        BiodataReference(
          name: data.referenceTwoName,
          mobile: data.referenceTwoMobile,
          relationship: data.referenceTwoRelation,
        ),
      ];
    }
    _prefAgeFrom = data.prefAgeFrom;
    _prefAgeTo = data.prefAgeTo;
    _prefHeight = data.prefHeight;
    _prefEducation = data.prefEducation;
    _prefOccupation = data.prefOccupation;
    _prefLocation = data.prefLocation;
    _prefMarital = data.prefMarital;
    _savedSteps
      ..clear()
      ..addAll([for (var index = 0; index < _stepTitles.length; index++) if (_isStepCompleted(index)) index]);
  }

  void _prefillFromProfile() {
    if (!Get.isRegistered<UdateProfileController>()) return;
    final profile = Get.find<UdateProfileController>();
    final dob = profile.dob.value.trim();
    if (dob.isEmpty || dob == 'null') return;
    _dob = DateTime.tryParse(dob) ?? _parseDob(dob);
  }

  DateTime? _parseDob(String value) {
    for (final pattern in ['d-M-y', 'dd-MM-yyyy', 'd/M/y', 'dd/MM/yyyy']) {
      try {
        return DateFormat(pattern).parseStrict(value);
      } on FormatException {
        continue;
      }
    }
    return null;
  }

  @override
  void dispose() {
    _birthPlace.dispose();
    _facebook.dispose();
    _instagram.dispose();
    _linkedin.dispose();
    _about.dispose();
    _graduationCollege.dispose();
    _additionalGraduationCollege.dispose();
    _mastersCollege.dispose();
    _additionalMastersCollege.dispose();
    _phdCollege.dispose();
    _professionalCourse.dispose();
    _professionalCollege.dispose();
    _company.dispose();
    _nature.dispose();
    _workCity.dispose();
    super.dispose();
  }

  MatrimonialBiodata _collect() {
    final photos = [if (_biodataFile != null && _biodataFile!.isNotEmpty) _biodataFile!];
    final firstReference = _references.isEmpty ? BiodataReference() : _references.first;
    final secondReference = _references.length > 1 ? _references[1] : BiodataReference();
    final height = [_heightFeet, _heightInches].where((part) => part.isNotEmpty).join(' ');
    return MatrimonialBiodata(
      photoPath: photos.isEmpty ? null : photos.first,
      photoPaths: photos,
      gender: _profileType == 'Bride' ? 'Female' : _profileType == 'Groom' ? 'Male' : '',
      dob: _dob,
      height: height,
      heightFeet: _heightFeet,
      heightInches: _heightInches,
      maritalStatus: _marital,
      birthHour: _birthHour,
      birthMinute: _birthMinute,
      birthPeriod: _birthPeriod,
      bodyType: _bodyType,
      handicap: _handicap,
      birthPlace: _birthPlace.text.trim(),
      birthState: _birthState,
      complexion: _complexion,
      facebook: _facebook.text.trim(),
      instagram: _instagram.text.trim(),
      linkedin: _linkedin.text.trim(),
      about: _about.text.trim(),
      fatherName: _family.fatherName,
      fatherOccupation: _family.fatherOccupation,
      motherName: _family.motherName,
      motherOccupation: _family.motherOccupation,
      brothers: _siblings
          .where((item) => item.relation.toLowerCase().contains('brother') && item.name.isNotEmpty)
          .map((item) => item.name)
          .join(', '),
      sisters: _siblings
          .where((item) => item.relation.toLowerCase().contains('sister') && item.name.isNotEmpty)
          .map((item) => item.name)
          .join(', '),
      familyType: _family.structure,
      familyDetails: _family.copy(),
      siblings: _siblings.map((item) => item.copy()).toList(),
      paternalRelatives: _paternalRelatives.map((item) => item.copy()).toList(),
      nanihalDetails: _nanihal.copy(),
      maternalRelatives: _maternalRelatives.map((item) => item.copy()).toList(),
      references: _references.map((item) => item.copy()).toList(),
      education: _educationSummary(),
      graduation: _graduation,
      graduationCollege: _graduationCollege.text.trim(),
      graduationStatus: _graduationStatus,
      additionalGraduation: _additionalGraduation,
      additionalGraduationCollege: _additionalGraduationCollege.text.trim(),
      additionalGraduationStatus: _additionalGraduationStatus,
      masters: _masters,
      mastersCollege: _mastersCollege.text.trim(),
      mastersStatus: _mastersStatus,
      additionalMasters: _additionalMasters,
      additionalMastersCollege: _additionalMastersCollege.text.trim(),
      additionalMastersStatus: _additionalMastersStatus,
      phd: _phd,
      phdCollege: _phdCollege.text.trim(),
      phdStatus: _phdStatus,
      professionalCourse: _professionalCourse.text.trim(),
      professionalCollege: _professionalCollege.text.trim(),
      professionalStatus: _professionalStatus,
      occupation: _occupation,
      company: _company.text.trim(),
      natureOfBusiness: _nature.text.trim(),
      income: _income,
      workCity: _workCity.text.trim(),
      prefAgeFrom: _prefAgeFrom,
      prefAgeTo: _prefAgeTo,
      prefHeight: _prefHeight,
      prefEducation: _prefEducation,
      prefOccupation: _prefOccupation,
      prefLocation: _prefLocation,
      prefMarital: _prefMarital,
      chachaFamily: _paternalRelatives
          .where((item) => item.name.isNotEmpty)
          .map((item) => '${item.relation}: ${item.name}')
          .join(', '),
      nanihalFamily: [
        _nanihal.maternalSurname,
        _nanihal.nativePlace,
        _nanihal.nanajiName,
        _nanihal.nanijiName,
      ].where((item) => item.trim().isNotEmpty).join(', '),
      mamaFamily: _maternalRelatives
          .where((item) => item.name.isNotEmpty)
          .map((item) => '${item.relation}: ${item.name}')
          .join(', '),
      residenceAddress: _residence.line1,
      residenceAddressLine2: _residence.line2,
      residencePincode: _residence.pincode,
      residenceCity: _residence.city,
      residenceState: _residence.state,
      city: _residence.city,
      referenceOneName: firstReference.name,
      referenceOneMobile: firstReference.mobile,
      referenceOneRelation: firstReference.relationship,
      referenceTwoName: secondReference.name,
      referenceTwoMobile: secondReference.mobile,
      referenceTwoRelation: secondReference.relationship,
    );
  }

  String _educationSummary() {
    for (final value in [
      _phd,
      _additionalMasters,
      _masters,
      _additionalGraduation,
      _graduation,
      _professionalCourse.text,
    ]) {
      final text = value.trim();
      if (text.isNotEmpty) return text;
    }
    return '';
  }

  bool _validatePersonal() {
    final message = _personalError();
    if (message == null) return true;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    return false;
  }

  String? _personalError() {
    if (_dob == null) return 'Select date of birth';
    if (_heightFeet.isEmpty || _heightInches.isEmpty) return 'Select height';
    if (_marital.isEmpty) return 'Select marital status';
    if (_birthHour.isEmpty || _birthMinute.isEmpty || _birthPeriod.isEmpty) return 'Select birth time';
    if (_bodyType.isEmpty) return 'Select body type';
    if (_birthPlace.text.trim().isEmpty) return 'Enter birth place';
    if (_birthState.isEmpty) return 'Select birth place state';
    if (_complexion.isEmpty) return 'Select complexion';
    if (_about.text.trim().isEmpty) return 'Tell us a little about yourself';
    return null;
  }

  bool _validateUpload() {
    if (_biodataFile != null && _biodataFile!.isNotEmpty) return true;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Upload the biodata file')),
    );
    return false;
  }

  static const _sectionByStep = {
    0: 'personal',
    1: 'education',
    2: 'occupation',
    3: 'family',
    4: 'siblings',
    5: 'paternal',
    6: 'nanihal',
    7: 'maternal',
    8: 'residence',
    10: 'references',
  };

  Future<void> _save({required bool advance}) async {
    final step = _step;
    if (step == null) return;
    final messenger = ScaffoldMessenger.of(context);
    if (step == 0 && !_validatePersonal()) return;
    if (step == 1 && _graduation.trim().isEmpty) {
      messenger.showSnackBar(const SnackBar(content: Text('Select graduation')));
      return;
    }
    if (step == 2 && _occupation.trim().isEmpty) {
      messenger.showSnackBar(const SnackBar(content: Text('Select occupation')));
      return;
    }
    if (step == 9 && !_validateUpload()) return;
    if (step == 10 && (_references.isEmpty || _references.first.name.trim().isEmpty)) {
      messenger.showSnackBar(const SnackBar(content: Text('Enter the first reference name')));
      return;
    }
    final data = _collect();
    String? error;
    if (step == 9) {
      if (_photoPath != null && _photoPath!.isNotEmpty) {
        error = await MatrimonialStore.instance.uploadFile(kind: 'photo', path: _photoPath!);
      }
      error ??= await MatrimonialStore.instance.uploadFile(kind: 'biodata', path: _biodataFile!);
      error ??= await MatrimonialStore.instance.saveBiodata(data, publish: false);
    } else {
      error = await MatrimonialStore.instance.saveBiodata(
        data,
        publish: false,
        section: _sectionByStep[step],
      );
    }
    if (!mounted) return;
    if (error != null) {
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    setState(() => _rememberStep(step));
    if (!advance) {
      messenger.showSnackBar(const SnackBar(content: Text('Saved')));
      return;
    }
    if (step < _stepTitles.length - 1) {
      setState(() => _step = step + 1);
      return;
    }
    setState(() => _step = null);
    messenger.showSnackBar(const SnackBar(content: Text('Biodata saved as draft')));
  }

  void _back() {
    final step = _step;
    if (step != null) {
      setState(() {
        if (!_isStepCompleted(step)) _savedSteps.remove(step);
        _step = null;
      });
      return;
    }
    if (_profileType != null && widget.existing == null && widget.profileType == null) {
      setState(() => _profileType = null);
      return;
    }
    Navigator.pop(context);
  }

  void _rememberStep(int step) {
    if (_isStepCompleted(step)) {
      _savedSteps.add(step);
    } else {
      _savedSteps.remove(step);
    }
  }

  Future<void> _submit() async {
    if (!_canSubmit) return;
    final error = await MatrimonialStore.instance.saveBiodata(_collect(), publish: true);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error ?? 'Biodata is now live for mandal members')),
    );
    if (error == null) Navigator.pop(context);
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob ?? DateTime(now.year - 25),
      firstDate: DateTime(now.year - 70),
      lastDate: DateTime(now.year - 18),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: _headerYellow, onPrimary: Colors.black),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
    if (picked != null) setState(() => _dob = picked);
  }

  @override
  Widget build(BuildContext context) {
    final step = _step;
    final choosingType = _profileType == null;
    return PopScope(
      canPop: choosingType,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: MatrimonialScaffold(
        title: choosingType
            ? 'Create biodata'
            : step == null
                ? 'Create ${_profileType!.toLowerCase()} biodata'
                : _stepTitles[step],
        onBack: _back,
        body: choosingType
            ? _profileTypePicker()
            : step == null
                ? _stepMenu()
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    children: [
                      ...switch (step) {
                        0 => [_personalForm()],
                        1 => [_educationForm()],
                        2 => [_occupationForm()],
                        3 => [
                            MatrimonialFamilyView(
                              initial: _family,
                              onChanged: (value) => _family = value,
                            ),
                          ],
                        4 => [
                            MatrimonialSiblingsView(
                              initial: _siblings,
                              onChanged: (value) => _siblings = value,
                            ),
                          ],
                        5 => [
                            MatrimonialChachaView(
                              initial: _paternalRelatives,
                              onChanged: (value) => _paternalRelatives = value,
                            ),
                          ],
                        6 => [
                            MatrimonialNanihalView(
                              initial: _nanihal,
                              onChanged: (value) => _nanihal = value,
                            ),
                          ],
                        7 => [
                            MatrimonialMamaView(
                              initial: _maternalRelatives,
                              onChanged: (value) => _maternalRelatives = value,
                            ),
                          ],
                        8 => [
                            MatrimonialResidenceView(
                              initial: _residence,
                              onChanged: (value) => _residence = value,
                            ),
                          ],
                        9 => [
                            MatrimonialUploadView(
                              biodataPath: _biodataFile,
                              photoPath: _photoPath,
                              onBiodataPicked: (path) => setState(() => _biodataFile = path),
                              onPhotoPicked: (path) => setState(() => _photoPath = path),
                              onUpload: () => _save(advance: false),
                            ),
                          ],
                        _ => [
                            MatrimonialReferencesView(
                              initial: _references,
                              onChanged: (value) => _references = value,
                            ),
                          ],
                      },
                      const SizedBox(height: 8),
                      if (step != 9) _actions(),
                    ],
                  ),
      ),
    );
  }

  Future<void> _selectType(String type) async {
    setState(() => _profileType = type);
    final error = await MatrimonialStore.instance.ensureProfile(
      profileType: type,
      candidateMemberId: _candidateMemberId,
    );
    if (!mounted || error == null) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
  }

  Widget _profileTypePicker() {
    final candidates = MatrimonialStore.instance.familyCandidates;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      child: Column(
        children: [
          if (candidates.length > 1) ...[
            DropdownButtonFormField<String>(
              value: _candidateMemberId,
              decoration: const InputDecoration(labelText: 'Creating biodata for'),
              items: [
                for (final row in candidates)
                  DropdownMenuItem(
                    value: '${row['member_id']}',
                    child: Text(
                      '${row['first_name'] ?? ''} ${row['last_name'] ?? ''} (${row['member_code'] ?? row['member_id']})',
                    ),
                  ),
              ],
              onChanged: (value) => setState(() => _candidateMemberId = value),
            ),
            const SizedBox(height: 16),
          ],
          const Text(
            'Are you creating biodata for a Bride or a Groom?',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, height: 1.3),
          ),
          const SizedBox(height: 8),
          const Text(
            'Select one to continue to the biodata form',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: MatrimonialColors.muted),
          ),
          const SizedBox(height: 28),
          _profileTypeCard(
            title: 'Bride',
            subtitle: 'Create biodata for a bride',
            icon: Icons.favorite_outline,
            onTap: () => _selectType('Bride'),
          ),
          const SizedBox(height: 12),
          _profileTypeCard(
            title: 'Groom',
            subtitle: 'Create biodata for a groom',
            icon: Icons.person_outline,
            onTap: () => _selectType('Groom'),
          ),
        ],
      ),
    );
  }

  Widget _profileTypeCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: MatrimonialColors.border),
          ),
          child: Row(
            children: [
              Container(
                height: 52,
                width: 52,
                decoration: const BoxDecoration(
                  color: MatrimonialColors.primaryTint,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: MatrimonialColors.primaryText),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: const TextStyle(fontSize: 13, color: MatrimonialColors.muted)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: MatrimonialColors.muted),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepMenu() {
    final ready = _canSubmit;
    return ColoredBox(
      color: Colors.white,
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _stepTitles.length,
              itemBuilder: (context, index) {
                return Column(
                  children: [
                    ListTile(
                      leading: Icon(_stepIcons[index], color: Colors.black),
                      title: Text(_stepTitles[index], style: const TextStyle(fontSize: 16)),
                      trailing: _stepMark(index),
                      onTap: () => setState(() => _step = index),
                    ),
                    const Divider(height: 1, thickness: 1, color: Color(0xFFE6E8EC)),
                  ],
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: FilledButton(
                onPressed: ready ? _submit : null,
                style: FilledButton.styleFrom(
                  backgroundColor: _continueGreen,
                  disabledBackgroundColor: const Color(0xFFD1D5DB),
                  foregroundColor: Colors.white,
                  disabledForegroundColor: Colors.white,
                  elevation: 0,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
                child: const Text('Submit', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool get _canSubmit {
    for (var index = 0; index < _stepTitles.length; index++) {
      if (!_savedSteps.contains(index) || !_isStepCompleted(index)) return false;
    }
    return true;
  }

  Widget _stepMark(int index) {
    if (_savedSteps.contains(index) && _isStepCompleted(index)) {
      return const Icon(Icons.check_circle, color: Colors.green);
    }
    if (_stepStarted(index)) {
      return const Icon(Icons.error, color: Color(0xFFD32F2F));
    }
    return const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black54);
  }

  bool _isStepCompleted(int index) {
    switch (index) {
      case 0:
        return _personalError() == null;
      case 1:
        return _graduation.trim().isNotEmpty;
      case 2:
        return _occupation.trim().isNotEmpty;
      case 3:
        return _filled(_family.nativeState) &&
            _filled(_family.structure) &&
            _filled(_family.daddyName) &&
            _filled(_family.fatherName) &&
            _filled(_family.fatherMobile) &&
            _filled(_family.fatherOccupation) &&
            _filled(_family.motherName);
      case 4:
        return _relativesComplete(_siblings);
      case 5:
        return _relativesComplete(_paternalRelatives);
      case 6:
        return _filled(_nanihal.maternalSurname) &&
            _filled(_nanihal.nativePlace) &&
            _filled(_nanihal.nativeState) &&
            _filled(_nanihal.nanajiName) &&
            _filled(_nanihal.nanijiName);
      case 7:
        return _relativesComplete(_maternalRelatives);
      case 8:
        return _filled(_residence.line1) &&
            _filled(_residence.pincode) &&
            _filled(_residence.city) &&
            _filled(_residence.state);
      case 9:
        return _biodataFile != null && _biodataFile!.isNotEmpty;
      case 10:
        return _references.length >= 4 &&
            _references.take(4).every(
              (item) =>
                  _filled(item.name) &&
                  _filled(item.mobile) &&
                  _filled(item.email) &&
                  _filled(item.relationship),
            );
      default:
        return false;
    }
  }

  bool _stepStarted(int index) {
    switch (index) {
      case 0:
        return _dob != null ||
            _filled(_heightFeet) ||
            _filled(_heightInches) ||
            _filled(_marital) ||
            _filled(_birthHour) ||
            _filled(_birthMinute) ||
            _filled(_birthPeriod) ||
            _filled(_bodyType) ||
            (_filled(_handicap) && _handicap != 'None') ||
            _filled(_birthPlace.text) ||
            _filled(_birthState) ||
            _filled(_complexion) ||
            _filled(_facebook.text) ||
            _filled(_instagram.text) ||
            _filled(_linkedin.text) ||
            _filled(_about.text);
      case 1:
        return _filled(_graduation) ||
            _filled(_graduationCollege.text) ||
            _filled(_graduationStatus) ||
            _filled(_additionalGraduation) ||
            _filled(_additionalGraduationCollege.text) ||
            _filled(_additionalGraduationStatus) ||
            _filled(_masters) ||
            _filled(_mastersCollege.text) ||
            _filled(_mastersStatus) ||
            _filled(_additionalMasters) ||
            _filled(_additionalMastersCollege.text) ||
            _filled(_additionalMastersStatus) ||
            _filled(_phd) ||
            _filled(_phdCollege.text) ||
            _filled(_phdStatus) ||
            _filled(_professionalCourse.text) ||
            _filled(_professionalCollege.text) ||
            _filled(_professionalStatus);
      case 2:
        return _filled(_occupation) || _filled(_company.text) || _filled(_nature.text) || _filled(_workCity.text);
      case 3:
        return [
          _family.nativePlace,
          _family.nativeState,
          _family.structure,
          _family.daddyName,
          _family.daddyOccupation,
          _family.daddyMobile,
          _family.daddyAddress,
          _family.daddyCity,
          _family.fatherName,
          _family.fatherMobile,
          _family.fatherAddress,
          _family.fatherCity,
          _family.fatherOccupation,
          _family.fatherCompany,
          _family.fatherNature,
          _family.fatherLocation,
          _family.motherName,
          _family.motherOccupation,
          _family.motherMobile,
        ].any(_filled);
      case 4:
        return _siblings.any(_relativeStarted);
      case 5:
        return _paternalRelatives.any(_relativeStarted);
      case 6:
        return [
          _nanihal.maternalSurname,
          _nanihal.nativePlace,
          _nanihal.nativeState,
          _nanihal.nanajiName,
          _nanihal.nanajiOccupation,
          _nanihal.nanajiMobile,
          _nanihal.nanajiAddress,
          _nanihal.nanajiCity,
          _nanihal.nanijiName,
          _nanihal.nanijiOccupation,
          _nanihal.nanijiMobile,
        ].any(_filled);
      case 7:
        return _maternalRelatives.any(_relativeStarted);
      case 8:
        return _filled(_residence.line1) ||
            _filled(_residence.line2) ||
            _filled(_residence.pincode) ||
            _filled(_residence.city) ||
            _filled(_residence.state);
      case 9:
        return _biodataFile != null && _biodataFile!.isNotEmpty;
      case 10:
        return _references.any(
          (item) =>
              _filled(item.name) || _filled(item.mobile) || _filled(item.email) || _filled(item.relationship),
        );
      default:
        return false;
    }
  }

  bool _relativesComplete(List<BiodataRelative> people) {
    final started = people.where(_relativeStarted).toList();
    if (started.isEmpty) return false;
    return started.every((item) => _filled(item.relation) && _filled(item.name));
  }

  bool _relativeStarted(BiodataRelative item) {
    return [
      item.name,
      item.location,
      item.mobile,
      item.occupation,
      item.spouseName,
      item.spouseLocation,
      item.spouseMobile,
    ].any(_filled);
  }

  bool _filled(String value) => value.trim().isNotEmpty;

  Widget _actions() {
    final last = _step == _stepTitles.length - 1;
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: FilledButton(
            onPressed: () => _save(advance: false),
            style: FilledButton.styleFrom(
              backgroundColor: _headerYellow,
              foregroundColor: Colors.black,
              elevation: 0,
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            child: const Text('Save', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 4,
          child: FilledButton(
            onPressed: () => _save(advance: true),
            style: FilledButton.styleFrom(
              backgroundColor: _continueGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size.fromHeight(46),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            child: Text(
              last ? 'Save biodata' : 'Save & Continue To Next Step',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
            ),
          ),
        ),
      ],
    );
  }

  Widget _personalForm() {
    return MatrimonialPersonalView(
      dobLabel: _dob == null ? 'dd/mm/yyyy' : DateFormat('dd/MM/yyyy').format(_dob!),
      onPickDob: _pickDob,
      heightFeet: _heightFeet,
      heightInches: _heightInches,
      onHeightFeet: (value) => setState(() => _heightFeet = value),
      onHeightInches: (value) => setState(() => _heightInches = value),
      marital: _marital,
      onMarital: (value) => setState(() => _marital = value),
      birthHour: _birthHour,
      birthMinute: _birthMinute,
      birthPeriod: _birthPeriod,
      onBirthHour: (value) => setState(() => _birthHour = value),
      onBirthMinute: (value) => setState(() => _birthMinute = value),
      onBirthPeriod: (value) => setState(() => _birthPeriod = value),
      bodyType: _bodyType,
      onBodyType: (value) => setState(() => _bodyType = value),
      handicap: _handicap,
      onHandicap: (value) => setState(() => _handicap = value),
      birthPlace: _birthPlace,
      birthState: _birthState,
      onBirthState: (value) => setState(() => _birthState = value),
      complexion: _complexion,
      onComplexion: (value) => setState(() => _complexion = value),
      facebook: _facebook,
      instagram: _instagram,
      linkedin: _linkedin,
      about: _about,
    );
  }

  Widget _educationForm() {
    return MatrimonialEducationView(
      graduation: _graduation,
      onGraduation: (value) => setState(() => _graduation = value),
      graduationCollege: _graduationCollege,
      graduationStatus: _graduationStatus,
      onGraduationStatus: (value) => setState(() => _graduationStatus = value),
      additionalGraduation: _additionalGraduation,
      onAdditionalGraduation: (value) => setState(() => _additionalGraduation = value),
      additionalGraduationCollege: _additionalGraduationCollege,
      additionalGraduationStatus: _additionalGraduationStatus,
      onAdditionalGraduationStatus: (value) => setState(() => _additionalGraduationStatus = value),
      masters: _masters,
      onMasters: (value) => setState(() => _masters = value),
      mastersCollege: _mastersCollege,
      mastersStatus: _mastersStatus,
      onMastersStatus: (value) => setState(() => _mastersStatus = value),
      additionalMasters: _additionalMasters,
      onAdditionalMasters: (value) => setState(() => _additionalMasters = value),
      additionalMastersCollege: _additionalMastersCollege,
      additionalMastersStatus: _additionalMastersStatus,
      onAdditionalMastersStatus: (value) => setState(() => _additionalMastersStatus = value),
      phd: _phd,
      onPhd: (value) => setState(() => _phd = value),
      phdCollege: _phdCollege,
      phdStatus: _phdStatus,
      onPhdStatus: (value) => setState(() => _phdStatus = value),
      professionalCourse: _professionalCourse,
      professionalCollege: _professionalCollege,
      professionalStatus: _professionalStatus,
      onProfessionalStatus: (value) => setState(() => _professionalStatus = value),
    );
  }

  Widget _occupationForm() {
    return MatrimonialOccupationView(
      occupation: _occupation,
      onOccupation: (value) => setState(() => _occupation = value),
      company: _company,
      nature: _nature,
      location: _workCity,
    );
  }
}

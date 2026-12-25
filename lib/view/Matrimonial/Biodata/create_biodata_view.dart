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
import 'package:mpm/view/Matrimonial/matrimonial_media_viewer.dart';
import 'package:mpm/view/Matrimonial/matrimonial_profile_widgets.dart';
import 'package:mpm/view/Matrimonial/matrimonial_store.dart';
import 'package:mpm/view/Matrimonial/matrimonial_theme.dart';
import 'package:mpm/view_model/controller/updateprofile/UdateProfileController.dart';

class CreateBiodataView extends StatefulWidget {
  const CreateBiodataView({
    super.key,
    this.existing,
    this.profileType,
    this.candidateMemberId,
    this.startWithUpload = false,
  });

  final MatrimonialBiodata? existing;
  final String? profileType;
  final String? candidateMemberId;
  final bool startWithUpload;

  @override
  State<CreateBiodataView> createState() => _CreateBiodataViewState();
}

class _CreateBiodataViewState extends State<CreateBiodataView> {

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
    Icons.verified,
  ];
  int? _step;
  String? _profileType;
  String? _biodataFile;
  String? _photoPath;
  bool _photoUploaded = false;
  bool _biodataUploaded = false;
  String? _candidateMemberId;
  bool _showUploadPage = false;
  String? _uploadingKind;
  String _memberName = '';
  String _memberFirstName = '';
  String _memberMobile = '';
  String _memberEmail = '';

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
    final store = MatrimonialStore.instance;
    _candidateMemberId = store.hasAccountBiodata
        ? (store.activeCandidateMemberId ?? widget.candidateMemberId)
        : (widget.candidateMemberId ??
            store.activeCandidateMemberId ??
            (store.loggedInMemberId.isEmpty ? null : store.loggedInMemberId));
    if (_candidateMemberId != null) {
      store.activeCandidateMemberId = _candidateMemberId;
    }
    _loadMemberIdentity();
    _profileType = _normalizeProfileType(widget.profileType) ??
        _normalizeProfileType(store.inferredProfileType(candidateMemberId: _candidateMemberId));
    if (existing != null) {
      _apply(existing);
      _restoreUploads();
    } else {
      _restoreUploads();
      _prefillFromProfile();
      _step = null;
      _showUploadPage = widget.startWithUpload;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final error = await MatrimonialStore.instance.loadCandidateProfile(
          _candidateMemberId ?? MatrimonialStore.instance.loggedInMemberId,
        );
        if (!mounted) return;
        if (error != null) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
          return;
        }
        final loaded = MatrimonialStore.instance.biodata;
        _candidateMemberId = MatrimonialStore.instance.activeCandidateMemberId ?? _candidateMemberId;
        setState(() {
          _loadMemberIdentity();
          if (loaded != null && MatrimonialStore.instance.hasBiodataContent) {
            _apply(loaded);
          }
          _restoreUploads();
        });
      });
    }
  }

  String? _normalizeProfileType(String? value) {
    final type = (value ?? '').trim();
    if (type == 'Bride' || type.toLowerCase() == 'female') return 'Bride';
    if (type == 'Groom' || type.toLowerCase() == 'male') return 'Groom';
    return null;
  }

  String get _screenTitle {
    final name = _memberFirstName.isNotEmpty
        ? _memberFirstName
        : (_memberName.trim().isEmpty ? 'Member' : _memberName.trim().split(RegExp(r'\s+')).first);
    final type = _profileType ?? 'Groom';
    return 'Biodata for $name - $type';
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
    _photoPath = paths.isEmpty ? null : paths.first;
    _photoUploaded = _photoPath != null && _photoPath!.isNotEmpty;
    _restoreUploads();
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

  void _loadMemberIdentity() {
    final store = MatrimonialStore.instance;
    Map<String, dynamic>? candidate;
    if (_candidateMemberId != null) {
      for (final row in store.familyCandidates) {
        if ('${row['member_id']}' == _candidateMemberId) {
          candidate = row;
          break;
        }
      }
    }
    final creatingForSelf = _candidateMemberId == null || _candidateMemberId == store.loggedInMemberId;
    if (candidate != null) {
      _memberFirstName = '${candidate['first_name'] ?? ''}'.trim();
      if (_memberFirstName == 'null') _memberFirstName = '';
      _memberName = [
        _memberFirstName,
        '${candidate['middle_name'] ?? ''}',
        '${candidate['last_name'] ?? ''}',
      ].where((part) => part.trim().isNotEmpty && part != 'null').join(' ');
      _memberMobile = '${candidate['mobile'] ?? ''}'.trim() == 'null' ? '' : '${candidate['mobile'] ?? ''}'.trim();
      _memberEmail = '${candidate['email'] ?? ''}'.trim() == 'null' ? '' : '${candidate['email'] ?? ''}'.trim();
      final father = '${candidate['father_name'] ?? ''}'.trim();
      final mother = '${candidate['mother_name'] ?? ''}'.trim();
      if (_family.fatherName.isEmpty && father.isNotEmpty && father != 'null') _family.fatherName = father;
      if (_family.motherName.isEmpty && mother.isNotEmpty && mother != 'null') _family.motherName = mother;
    } else if (creatingForSelf) {
      _memberName = store.memberName;
      _memberFirstName = store.memberFirstName;
      _memberMobile = store.memberMobile;
      _memberEmail = store.memberEmail;
      if (_family.fatherName.isEmpty) _family.fatherName = store.memberFatherName;
      if (_family.motherName.isEmpty) _family.motherName = store.memberMotherName;
    }
    if (creatingForSelf && Get.isRegistered<UdateProfileController>()) {
      final profile = Get.find<UdateProfileController>();
      if (_memberFirstName.isEmpty) {
        final first = profile.firstName.value.trim();
        if (first.isNotEmpty && first != 'null') _memberFirstName = first;
      }
      if (_memberName.isEmpty) {
        _memberName = [
          profile.firstName.value,
          profile.middleName.value,
          profile.surName.value,
        ].where((part) => part.trim().isNotEmpty && part != 'null').join(' ');
      }
      if (_memberMobile.isEmpty) {
        _memberMobile = profile.mobileNumber.value.trim() == 'null' ? '' : profile.mobileNumber.value.trim();
      }
      if (_memberEmail.isEmpty) {
        _memberEmail = profile.email.value.trim() == 'null' ? '' : profile.email.value.trim();
      }
      if (_family.fatherName.isEmpty) {
        final father = profile.fathersName.value.trim();
        if (father.isNotEmpty && father != 'null') _family.fatherName = father;
      }
      if (_family.motherName.isEmpty) {
        final mother = profile.mothersName.value.trim();
        if (mother.isNotEmpty && mother != 'null') _family.motherName = mother;
      }
    }
    if (_memberFirstName.isEmpty && _memberName.isNotEmpty) {
      _memberFirstName = _memberName.trim().split(RegExp(r'\s+')).first;
    }
  }

  void _restoreUploads() {
    final store = MatrimonialStore.instance;
    if (store.hasUploadedPhoto) {
      _photoPath = store.viewablePhotoPath;
      _photoUploaded = true;
    }
    if (store.hasUploadedBiodataFile) {
      _biodataFile = store.viewableBiodataPath;
      _biodataUploaded = true;
    }
  }

  void _prefillFromProfile() {
    _loadMemberIdentity();
    final store = MatrimonialStore.instance;
    final candidate = store.candidateById(_candidateMemberId);
    final creatingForSelf = _candidateMemberId == null || _candidateMemberId == store.loggedInMemberId;
    final source = candidate ?? (creatingForSelf ? store.memberInfo : <String, dynamic>{});
    final memberDob = '${source['dob'] ?? ''}'.trim();
    if (_dob == null && memberDob.isNotEmpty && memberDob != 'null') {
      _dob = DateTime.tryParse(memberDob) ?? _parseDob(memberDob);
    }
    final maritalId = '${source['marital_status_id'] ?? ''}';
    if (_marital.isEmpty) {
      _marital = _maritalFromLookup(maritalId, '');
    }
    if (!creatingForSelf || !Get.isRegistered<UdateProfileController>()) return;
    final profile = Get.find<UdateProfileController>();
    final dob = profile.dob.value.trim();
    if (_dob == null && dob.isNotEmpty && dob != 'null') {
      _dob = DateTime.tryParse(dob) ?? _parseDob(dob);
    }
    if (_marital.isEmpty) {
      _marital = _maritalFromLookup(profile.marital_status_id.value, profile.maritalStatus.value);
    }
  }

  String _maritalFromLookup(String id, String label) {
    switch (id) {
      case '1':
        return 'Married';
      case '2':
        return 'Single';
      case '3':
        return 'Widowed';
      case '4':
        return 'Divorced';
    }
    final text = label.trim().toLowerCase();
    if (text.contains('widow')) return 'Widowed';
    if (text.contains('divorc')) return 'Divorced';
    if (text.contains('await')) return 'Awaiting divorce';
    if (text.contains('married') && !text.contains('un')) return 'Married';
    if (text.contains('single') || text.contains('unmarried')) return 'Single';
    return '';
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

  void _openUploadPage() {
    setState(() {
      _showUploadPage = true;
      _step = null;
    });
  }

  Future<void> _startPhotoUpload() async {
    if (_uploadingKind != null) return;
    final confirmed = await showMatrimonialConfirmDialog(
      context,
      title: 'Upload photo?',
      message: 'Are you sure you want to upload a photo?',
    );
    if (!confirmed || !mounted) return;
    final path = await MatrimonialUploadView.pickPhoto(context);
    if (path == null || !mounted) return;
    await _uploadPhoto(path);
  }

  Future<void> _startBiodataUpload() async {
    if (_uploadingKind != null) return;
    final confirmed = await showMatrimonialConfirmDialog(
      context,
      title: 'Upload biodata?',
      message:
          'Are you sure you want to upload a biodata file? Matching details will be filled automatically from the PDF or Word file.',
    );
    if (!confirmed || !mounted) return;
    final path = await MatrimonialUploadView.pickFile(
      context,
      extensions: const ['pdf', 'docx'],
    );
    if (path == null || !mounted) return;
    await _uploadBiodata(path);
  }

  Future<void> _uploadPhoto(String path) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _uploadingKind = 'photo');
    try {
      await MatrimonialStore.instance.ensureProfile(
        profileType: _profileType,
        candidateMemberId: _candidateMemberId,
      );
      final error = await MatrimonialStore.instance.uploadFile(kind: 'photo', path: path);
      if (!mounted) return;
      if (error == null) {
        setState(() {
          _photoPath = path;
          _photoUploaded = true;
          _restoreUploads();
        });
        messenger.showSnackBar(const SnackBar(content: Text('Photo uploaded')));
      } else {
        messenger.showSnackBar(SnackBar(content: Text(error)));
      }
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => _uploadingKind = null);
    }
  }

  Future<void> _uploadBiodata(String path) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _uploadingKind = 'biodata');
    Map<String, dynamic> result = {'error': 'Upload failed', 'fields': <Map<String, dynamic>>[]};
    try {
      await MatrimonialStore.instance.ensureProfile(
        profileType: _profileType,
        candidateMemberId: _candidateMemberId,
      );
      result = await MatrimonialStore.instance.uploadBiodata(kind: 'biodata', path: path);
    } catch (e) {
      result = {'error': e.toString().replaceFirst('Exception: ', ''), 'fields': <Map<String, dynamic>>[]};
    }
    if (!mounted) return;
    final error = result['error'] as String?;
    final fields = List<Map<String, dynamic>>.from(result['fields'] as List? ?? []);
    if (error != null) {
      setState(() => _uploadingKind = null);
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    if (fields.isNotEmpty) {
      _applyExtractedFields(fields);
    }
    String? saveError;
    try {
      saveError = await MatrimonialStore.instance.saveBiodata(
        _collect(),
        publish: false,
        candidateMemberId: _candidateMemberId,
      );
    } catch (e) {
      saveError = e.toString().replaceFirst('Exception: ', '');
    }
    if (!mounted) return;
    setState(() {
      _uploadingKind = null;
      if (saveError == null) {
        _biodataFile = path;
        _biodataUploaded = true;
      }
      _savedSteps
        ..clear()
        ..addAll([for (var index = 0; index < _stepTitles.length; index++) if (_isStepCompleted(index)) index]);
    });
    if (saveError != null) {
      messenger.showSnackBar(SnackBar(content: Text(saveError)));
      return;
    }
    final filled = fields.where((item) => '${item['suggested_value'] ?? ''}'.trim().isNotEmpty).length;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          filled > 0
              ? 'Biodata uploaded. $filled fields were filled from the file. Please check Personal details.'
              : 'Biodata uploaded. We could not read extra fields — please fill the form.',
        ),
      ),
    );
    setState(() {
      _showUploadPage = false;
      _step = 0;
    });
  }

  void _applyExtractedFields(List<Map<String, dynamic>> fields) {
    for (final field in fields) {
      final key = '${field['field_key']}';
      final value = '${field['suggested_value'] ?? ''}'.trim();
      final lookupId = '${field['lookup_id'] ?? ''}';
      if (value.isEmpty) continue;
      switch (key) {
        case 'dob':
          _dob = DateTime.tryParse(value) ?? _parseDob(value) ?? _dob;
        case 'height_feet':
          _heightFeet = _asFeet(value);
        case 'height_inches':
          _heightInches = _asInches(value);
        case 'marital_status':
          _marital = _maritalFromLookup(lookupId, value);
        case 'father_name':
          if (_family.fatherName.isEmpty) _family.fatherName = value;
        case 'mother_name':
          if (_family.motherName.isEmpty) _family.motherName = value;
        case 'college_name':
          if (_graduationCollege.text.trim().isEmpty) _graduationCollege.text = value;
        case 'qualification_label':
          if (_graduation.trim().isEmpty) _graduation = value;
        case 'occupation':
          _occupation = _occupationFromExtract(lookupId, value);
        case 'city':
          if (_workCity.text.trim().isEmpty) _workCity.text = value;
          if (_residence.city.trim().isEmpty) _residence.city = value;
      }
    }
  }

  String _asFeet(String value) {
    final number = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (number.isEmpty) return value;
    return '$number ft';
  }

  String _asInches(String value) {
    final number = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (number.isEmpty) return value;
    return '$number inch';
  }

  String _occupationFromExtract(String id, String label) {
    const byId = {
      '1': 'Business',
      '2': 'Service',
      '3': 'Professional',
      '4': 'Government Service',
      '5': 'Private Service',
      '6': 'Self Employed',
      '7': 'Not Working',
      '8': 'Student',
      '9': 'Other',
    };
    if (byId.containsKey(id)) return byId[id]!;
    for (final item in [
      'Business',
      'Service',
      'Professional',
      'Government Service',
      'Private Service',
      'Self Employed',
      'Not Working',
      'Student',
      'Other',
    ]) {
      if (item.toLowerCase() == label.toLowerCase()) return item;
    }
    return label;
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
    9: 'references',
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
    if (step == 9 && (_references.isEmpty || _references.first.name.trim().isEmpty)) {
      messenger.showSnackBar(const SnackBar(content: Text('Enter the first reference name')));
      return;
    }
    final data = _collect();
    final error = await MatrimonialStore.instance.saveBiodata(
      data,
      publish: false,
      section: _sectionByStep[step],
      candidateMemberId: _candidateMemberId,
    );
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
    if (_showUploadPage) {
      setState(() => _showUploadPage = false);
      return;
    }
    final step = _step;
    if (step != null) {
      setState(() {
        if (!_isStepCompleted(step)) _savedSteps.remove(step);
        _step = null;
      });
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
    final error = await MatrimonialStore.instance.saveBiodata(
      _collect(),
      publish: true,
      candidateMemberId: _candidateMemberId,
    );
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
            colorScheme: const ColorScheme.light(primary: MatrimonialColors.primary, onPrimary: Colors.white),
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
    final onUploadPage = _showUploadPage;
    return PopScope(
      canPop: step == null && !onUploadPage,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: MatrimonialScaffold(
        title: _screenTitle,
        onBack: _back,
        backgroundColor: step == null && !onUploadPage ? MatrimonialColors.background : Colors.white,
        actions: [
          if (!onUploadPage)
            IconButton(
              tooltip: 'Upload biodata',
              icon: const Icon(Icons.upload_file),
              onPressed: _openUploadPage,
            ),
        ],
        bottom: onUploadPage
            ? MatrimonialBottomBar(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MatrimonialMediaActions(
                      showPhoto: _photoUploaded,
                      showBiodata: _biodataUploaded,
                      onViewPhoto: () => MatrimonialMediaViewer.viewPhoto(
                        context,
                        MatrimonialStore.instance.viewablePhotoPath.isNotEmpty
                            ? MatrimonialStore.instance.viewablePhotoPath
                            : _photoPath,
                      ),
                      onViewBiodata: () => MatrimonialMediaViewer.viewBiodata(
                        context,
                        MatrimonialStore.instance.viewableBiodataPath.isNotEmpty
                            ? MatrimonialStore.instance.viewableBiodataPath
                            : _biodataFile,
                      ),
                    ),
                    if (_photoUploaded || _biodataUploaded) const SizedBox(height: 10),
                    FilledButton(
                      onPressed: _uploadingKind == null
                          ? () => setState(() {
                                _showUploadPage = false;
                                _step = null;
                              })
                          : null,
                      style: MatrimonialColors.primaryButton,
                      child: const Text('Continue to form', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    ),
                  ],
                ),
              )
            : step == null
                ? null
                : SafeArea(
                    child: Container(
                      color: Colors.white,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: _actions(),
                    ),
                  ),
        body: onUploadPage
            ? _uploadPage()
            : step == null
                ? _stepMenu()
                : ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  Text(
                    _stepTitles[step],
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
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
                    _ => [
                        MatrimonialReferencesView(
                          initial: _references,
                          onChanged: (value) => _references = value,
                        ),
                      ],
                  },
                ],
              ),
      ),
    );
  }

  Widget _uploadPage() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        const Text(
          'Upload biodata',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        const Text(
          'Photo and biodata are uploaded separately. Tap one option, confirm, then choose the file.',
          style: TextStyle(fontSize: 13, color: MatrimonialColors.muted, height: 1.4),
        ),
        const SizedBox(height: 16),
        MatrimonialUploadView(
          photoPath: _photoPath,
          biodataPath: _biodataFile,
          photoBusy: _uploadingKind == 'photo',
          biodataBusy: _uploadingKind == 'biodata',
          onPhotoTap: _startPhotoUpload,
          onBiodataTap: _startBiodataUpload,
        ),
      ],
    );
  }

  Widget _stepMenu() {
    final ready = _canSubmit;
    final uploaded = _photoUploaded || _biodataUploaded;
    final completed = [
      for (var index = 0; index < _stepTitles.length; index++)
        if (_savedSteps.contains(index) && _isStepCompleted(index)) index,
    ].length;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: MatrimonialColors.border),
              boxShadow: MatrimonialColors.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _memberName.trim().isEmpty ? 'Edit biodata' : _memberName,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_profileType ?? 'Groom'} · $completed of ${_stepTitles.length} sections complete',
                  style: const TextStyle(fontSize: 13, color: MatrimonialColors.muted),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: _stepTitles.isEmpty ? 0 : completed / _stepTitles.length,
                    minHeight: 8,
                    backgroundColor: MatrimonialColors.primaryTint,
                    color: MatrimonialColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            child: ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: MatrimonialColors.border),
              ),
              leading: Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: MatrimonialColors.primaryTint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.upload_file, color: MatrimonialColors.primary, size: 20),
              ),
              title: const Text('Upload biodata', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              subtitle: Text(
                uploaded
                    ? 'File uploaded — you can replace it'
                    : 'Optional — PDF or DOCX, we fill matching fields',
                style: const TextStyle(fontSize: 12, color: MatrimonialColors.muted),
              ),
              trailing: Icon(
                uploaded ? Icons.check_circle : Icons.arrow_forward_ios,
                size: uploaded ? 22 : 16,
                color: uploaded ? MatrimonialColors.success : Colors.black54,
              ),
              onTap: _openUploadPage,
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            itemCount: _stepTitles.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              return Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: MatrimonialColors.border),
                  ),
                  leading: Container(
                    height: 38,
                    width: 38,
                    decoration: BoxDecoration(
                      color: MatrimonialColors.primaryTint,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(_stepIcons[index], color: MatrimonialColors.primary, size: 20),
                  ),
                  title: Text(_stepTitles[index], style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  trailing: _stepMark(index),
                  onTap: () => setState(() => _step = index),
                ),
              );
            },
          ),
        ),
        MatrimonialBottomBar(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MatrimonialMediaActions(
                showPhoto: _photoUploaded,
                showBiodata: _biodataUploaded,
                onViewPhoto: () => MatrimonialMediaViewer.viewPhoto(
                  context,
                  MatrimonialStore.instance.viewablePhotoPath.isNotEmpty
                      ? MatrimonialStore.instance.viewablePhotoPath
                      : _photoPath,
                ),
                onViewBiodata: () => MatrimonialMediaViewer.viewBiodata(
                  context,
                  MatrimonialStore.instance.viewableBiodataPath.isNotEmpty
                      ? MatrimonialStore.instance.viewableBiodataPath
                      : _biodataFile,
                ),
              ),
              if (_photoUploaded || _biodataUploaded) const SizedBox(height: 10),
              FilledButton(
                onPressed: ready ? _submit : null,
                style: MatrimonialColors.primaryButton,
                child: const Text('Submit', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
              ),
            ],
          ),
        ),
      ],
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
      return const Icon(Icons.check_circle, color: MatrimonialColors.success);
    }
    if (_stepStarted(index)) {
      return const Icon(Icons.error, color: MatrimonialColors.danger);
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
            style: MatrimonialColors.accentButton,
            child: const Text('Save', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 4,
          child: FilledButton(
            onPressed: () => _save(advance: true),
            style: MatrimonialColors.primaryButton,
            child: Text(
              last ? 'Save biodata' : 'Save & Continue',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _personalForm() {
    return MatrimonialPersonalView(
      memberName: _memberName,
      memberMobile: _memberMobile,
      memberEmail: _memberEmail,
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

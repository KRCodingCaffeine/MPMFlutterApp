import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:mpm/repository/Matrimonial/matrimonial_repository.dart';

enum BiodataStatus { notCreated, draft, live }

class MatrimonialBiodata {
  MatrimonialBiodata({
    this.photoPath,
    this.photoPaths = const [],
    this.gender = '',
    this.dob,
    this.height = '',
    this.heightFeet = '',
    this.heightInches = '',
    this.birthHour = '',
    this.birthMinute = '',
    this.birthPeriod = '',
    this.bodyType = '',
    this.handicap = '',
    this.birthPlace = '',
    this.birthState = '',
    this.complexion = '',
    this.facebook = '',
    this.instagram = '',
    this.linkedin = '',
    this.maritalStatus = '',
    this.motherTongue = '',
    this.zone = '',
    this.city = '',
    this.about = '',
    this.fatherName = '',
    this.fatherOccupation = '',
    this.motherName = '',
    this.motherOccupation = '',
    this.brothers = '',
    this.sisters = '',
    this.familyType = '',
    this.aboutFamily = '',
    this.education = '',
    this.graduation = '',
    this.graduationCollege = '',
    this.graduationStatus = '',
    this.additionalGraduation = '',
    this.additionalGraduationCollege = '',
    this.additionalGraduationStatus = '',
    this.masters = '',
    this.mastersCollege = '',
    this.mastersStatus = '',
    this.additionalMasters = '',
    this.additionalMastersCollege = '',
    this.additionalMastersStatus = '',
    this.phd = '',
    this.phdCollege = '',
    this.phdStatus = '',
    this.professionalCourse = '',
    this.professionalCollege = '',
    this.professionalStatus = '',
    this.occupation = '',
    this.company = '',
    this.natureOfBusiness = '',
    this.income = '',
    this.workCity = '',
    this.prefAgeFrom = '',
    this.prefAgeTo = '',
    this.prefHeight = '',
    this.prefEducation = '',
    this.prefOccupation = '',
    this.prefLocation = '',
    this.prefMarital = '',
    this.chachaFamily = '',
    this.nanihalFamily = '',
    this.mamaFamily = '',
    this.residenceAddress = '',
    this.residenceAddressLine2 = '',
    this.residencePincode = '',
    this.residenceCity = '',
    this.residenceState = '',
    this.referenceOneName = '',
    this.referenceOneMobile = '',
    this.referenceOneRelation = '',
    this.referenceTwoName = '',
    this.referenceTwoMobile = '',
    this.referenceTwoRelation = '',
    FamilyDetails? familyDetails,
    List<BiodataRelative>? siblings,
    List<BiodataRelative>? paternalRelatives,
    NanihalDetails? nanihalDetails,
    List<BiodataRelative>? maternalRelatives,
    List<BiodataReference>? references,
  }) : familyDetails = familyDetails ?? FamilyDetails(),
       siblings = siblings ?? const [],
       paternalRelatives = paternalRelatives ?? const [],
       nanihalDetails = nanihalDetails ?? NanihalDetails(),
       maternalRelatives = maternalRelatives ?? const [],
       references = references ?? const [];

  String? photoPath;
  List<String> photoPaths;
  String gender;
  DateTime? dob;
  String height;
  String heightFeet;
  String heightInches;
  String birthHour;
  String birthMinute;
  String birthPeriod;
  String bodyType;
  String handicap;
  String birthPlace;
  String birthState;
  String complexion;
  String facebook;
  String instagram;
  String linkedin;
  String maritalStatus;
  String motherTongue;
  String zone;
  String city;
  String about;
  String fatherName;
  String fatherOccupation;
  String motherName;
  String motherOccupation;
  String brothers;
  String sisters;
  String familyType;
  String aboutFamily;
  String education;
  String graduation;
  String graduationCollege;
  String graduationStatus;
  String additionalGraduation;
  String additionalGraduationCollege;
  String additionalGraduationStatus;
  String masters;
  String mastersCollege;
  String mastersStatus;
  String additionalMasters;
  String additionalMastersCollege;
  String additionalMastersStatus;
  String phd;
  String phdCollege;
  String phdStatus;
  String professionalCourse;
  String professionalCollege;
  String professionalStatus;
  String occupation;
  String company;
  String natureOfBusiness;
  String income;
  String workCity;
  String prefAgeFrom;
  String prefAgeTo;
  String prefHeight;
  String prefEducation;
  String prefOccupation;
  String prefLocation;
  String prefMarital;
  String chachaFamily;
  String nanihalFamily;
  String mamaFamily;
  String residenceAddress;
  String residenceAddressLine2;
  String residencePincode;
  String residenceCity;
  String residenceState;
  String referenceOneName;
  String referenceOneMobile;
  String referenceOneRelation;
  String referenceTwoName;
  String referenceTwoMobile;
  String referenceTwoRelation;
  FamilyDetails familyDetails;
  List<BiodataRelative> siblings;
  List<BiodataRelative> paternalRelatives;
  NanihalDetails nanihalDetails;
  List<BiodataRelative> maternalRelatives;
  List<BiodataReference> references;

  String get heightLabel {
    final parts = [heightFeet, heightInches].where((part) => part.trim().isNotEmpty);
    final combined = parts.join(' ');
    return combined.isEmpty ? height : combined;
  }

  String get birthTimeLabel {
    if (birthHour.isEmpty && birthMinute.isEmpty && birthPeriod.isEmpty) return '';
    final clock = [birthHour, birthMinute].where((part) => part.isNotEmpty).join(':');
    return [clock, birthPeriod].where((part) => part.isNotEmpty).join(' ');
  }

  int? get age {
    final birth = dob;
    if (birth == null) return null;
    final now = DateTime.now();
    var years = now.year - birth.year;
    if (now.month < birth.month || (now.month == birth.month && now.day < birth.day)) {
      years--;
    }
    return years;
  }
}

class FamilyDetails {
  FamilyDetails({
    this.nativePlace = '',
    this.nativeState = '',
    this.structure = '',
    this.daddyName = '',
    this.daddyOccupation = '',
    this.daddyMobile = '',
    this.daddyAddress = '',
    this.daddyCity = '',
    this.fatherName = '',
    this.fatherMobile = '',
    this.fatherAddress = '',
    this.fatherCity = '',
    this.fatherOccupation = '',
    this.fatherCompany = '',
    this.fatherNature = '',
    this.fatherLocation = '',
    this.motherName = '',
    this.motherOccupation = '',
    this.motherMobile = '',
  });

  String nativePlace;
  String nativeState;
  String structure;
  String daddyName;
  String daddyOccupation;
  String daddyMobile;
  String daddyAddress;
  String daddyCity;
  String fatherName;
  String fatherMobile;
  String fatherAddress;
  String fatherCity;
  String fatherOccupation;
  String fatherCompany;
  String fatherNature;
  String fatherLocation;
  String motherName;
  String motherOccupation;
  String motherMobile;

  FamilyDetails copy() {
    return FamilyDetails(
      nativePlace: nativePlace,
      nativeState: nativeState,
      structure: structure,
      daddyName: daddyName,
      daddyOccupation: daddyOccupation,
      daddyMobile: daddyMobile,
      daddyAddress: daddyAddress,
      daddyCity: daddyCity,
      fatherName: fatherName,
      fatherMobile: fatherMobile,
      fatherAddress: fatherAddress,
      fatherCity: fatherCity,
      fatherOccupation: fatherOccupation,
      fatherCompany: fatherCompany,
      fatherNature: fatherNature,
      fatherLocation: fatherLocation,
      motherName: motherName,
      motherOccupation: motherOccupation,
      motherMobile: motherMobile,
    );
  }
}

class BiodataRelative {
  BiodataRelative({
    this.relation = '',
    this.name = '',
    this.location = '',
    this.mobile = '',
    this.occupation = '',
    this.spouseName = '',
    this.spouseLocation = '',
    this.spouseMobile = '',
  });

  String relation;
  String name;
  String location;
  String mobile;
  String occupation;
  String spouseName;
  String spouseLocation;
  String spouseMobile;

  BiodataRelative copy() {
    return BiodataRelative(
      relation: relation,
      name: name,
      location: location,
      mobile: mobile,
      occupation: occupation,
      spouseName: spouseName,
      spouseLocation: spouseLocation,
      spouseMobile: spouseMobile,
    );
  }
}

class NanihalDetails {
  NanihalDetails({
    this.maternalSurname = '',
    this.nativePlace = '',
    this.nativeState = '',
    this.nanajiName = '',
    this.nanajiOccupation = '',
    this.nanajiMobile = '',
    this.nanajiAddress = '',
    this.nanajiCity = '',
    this.nanijiName = '',
    this.nanijiOccupation = '',
    this.nanijiMobile = '',
  });

  String maternalSurname;
  String nativePlace;
  String nativeState;
  String nanajiName;
  String nanajiOccupation;
  String nanajiMobile;
  String nanajiAddress;
  String nanajiCity;
  String nanijiName;
  String nanijiOccupation;
  String nanijiMobile;

  NanihalDetails copy() {
    return NanihalDetails(
      maternalSurname: maternalSurname,
      nativePlace: nativePlace,
      nativeState: nativeState,
      nanajiName: nanajiName,
      nanajiOccupation: nanajiOccupation,
      nanajiMobile: nanajiMobile,
      nanajiAddress: nanajiAddress,
      nanajiCity: nanajiCity,
      nanijiName: nanijiName,
      nanijiOccupation: nanijiOccupation,
      nanijiMobile: nanijiMobile,
    );
  }
}

class BiodataReference {
  BiodataReference({
    this.name = '',
    this.mobile = '',
    this.email = '',
    this.relationship = '',
  });

  String name;
  String mobile;
  String email;
  String relationship;

  BiodataReference copy() {
    return BiodataReference(
      name: name,
      mobile: mobile,
      email: email,
      relationship: relationship,
    );
  }
}

class MatrimonialProfile {
  const MatrimonialProfile({
    this.id = 0,
    required this.name,
    required this.age,
    required this.gender,
    required this.education,
    required this.occupation,
    required this.city,
    required this.zone,
    required this.height,
    required this.about,
    this.mobile = '',
    this.photoUrl = '',
    this.interestId,
  });

  final int id;
  final String name;
  final int age;
  final String gender;
  final String education;
  final String occupation;
  final String city;
  final String zone;
  final String height;
  final String about;
  final String mobile;
  final String photoUrl;
  final int? interestId;

  factory MatrimonialProfile.fromApi(Map<String, dynamic> row) {
    return MatrimonialProfile(
      id: int.tryParse('${row['matrimonial_profile_id'] ?? 0}') ?? 0,
      name: '${row['name'] ?? ''}',
      age: int.tryParse('${row['age'] ?? 0}') ?? 0,
      gender: '${row['gender'] ?? ''}',
      education: '${row['education'] ?? ''}',
      occupation: '${row['occupation'] ?? ''}',
      city: '${row['city'] ?? ''}',
      zone: '${row['zone'] ?? row['city'] ?? ''}',
      height: '${row['height'] ?? ''}',
      about: '${row['about'] ?? ''}',
      mobile: '${row['mobile'] ?? ''}',
      photoUrl: '${row['photo_url'] ?? ''}',
      interestId: int.tryParse('${row['interest_id'] ?? ''}'),
    );
  }
}

class MatrimonialPrivacy {
  bool showPhoto = true;
  bool showMobile = false;
  bool membersOnly = true;
}

class MatrimonialStore extends ChangeNotifier {
  MatrimonialStore._();

  static final MatrimonialStore instance = MatrimonialStore._();
  final MatrimonialRepository _repo = MatrimonialRepository();

  BiodataStatus status = BiodataStatus.notCreated;
  MatrimonialBiodata? biodata;
  int? profileId;
  String profileApiStatus = '';
  bool eligible = false;
  bool canDiscover = false;
  bool loading = false;
  String? error;
  String? gateMessage;
  List<String> missingSections = [];
  List<Map<String, dynamic>> familyCandidates = [];
  Map<String, dynamic> lookups = {};
  Map<String, dynamic> preferences = {};
  List<MatrimonialProfile> searchResults = [];
  final List<MatrimonialProfile> sentInterests = [];
  final List<MatrimonialProfile> receivedInterests = [];
  final List<MatrimonialProfile> shortlisted = [];
  final List<MatrimonialProfile> notSuitable = [];
  final MatrimonialPrivacy privacy = MatrimonialPrivacy();

  List<MatrimonialProfile> get profiles => searchResults;

  String get statusLabel {
    switch (profileApiStatus) {
      case 'submitted':
      case 'approved':
        return 'Live';
      case 'changes_requested':
        return 'Changes requested';
      case 'withdrawn':
        return 'Withdrawn';
      case 'draft':
        return 'Draft';
    }
    switch (status) {
      case BiodataStatus.notCreated:
        return 'Not created';
      case BiodataStatus.draft:
        return 'Draft';
      case BiodataStatus.live:
        return 'Live';
    }
  }

  Future<void> refresh() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final eligibility = await _repo.eligibility();
      final data = _data(eligibility);
      eligible = data['eligible'] == true;
      canDiscover = data['can_discover'] == true;
      missingSections = List<String>.from(data['missing_sections'] ?? []);
      familyCandidates = List<Map<String, dynamic>>.from(
        (data['family_candidates'] as List? ?? []).map((item) => Map<String, dynamic>.from(item as Map)),
      );
      final profile = data['profile'];
      if (profile is Map) {
        _applyProfileSummary(Map<String, dynamic>.from(profile));
      }
      try {
        lookups = _data(await _repo.lookups());
      } catch (_) {}
      if (profileId != null) {
        await Future.wait([
          loadLists(),
          loadPreferences(),
        ]);
      }
    } catch (e) {
      error = e.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void _applyProfileSummary(Map<String, dynamic> profile) {
    profileId = int.tryParse('${profile['matrimonial_profile_id'] ?? ''}');
    profileApiStatus = '${profile['status'] ?? ''}';
    privacy.showPhoto = '${profile['show_photo']}' == '1';
    privacy.showMobile = '${profile['show_mobile']}' == '1';
    if (profileApiStatus == 'submitted' || profileApiStatus == 'approved') {
      status = BiodataStatus.live;
    } else if (profileId != null) {
      status = BiodataStatus.draft;
    }
  }

  Map<String, dynamic> _data(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return response;
  }

  bool _ok(Map<String, dynamic> response) => response['status'] == true;

  Future<String?> ensureProfile({required String profileType, String? candidateMemberId}) async {
    final type = profileType.toLowerCase() == 'bride' ? 'bride' : 'groom';
    final response = await _repo.createProfile(profileType: type, candidateMemberId: candidateMemberId);
    if (!_ok(response)) return '${response['message'] ?? 'Could not create profile'}';
    final data = _data(response);
    final profile = data['profile'] is Map ? Map<String, dynamic>.from(data['profile'] as Map) : data;
    final summary = profile['profile'] is Map ? Map<String, dynamic>.from(profile['profile'] as Map) : profile;
    _applyProfileSummary(summary);
    status = BiodataStatus.draft;
    notifyListeners();
    return null;
  }

  Future<String?> saveBiodata(MatrimonialBiodata data, {required bool publish, String? section}) async {
    biodata = data;
    if (status == BiodataStatus.notCreated) status = BiodataStatus.draft;
    notifyListeners();
    if (profileId == null) {
      final err = await ensureProfile(profileType: data.gender == 'Female' ? 'bride' : 'groom');
      if (err != null) return err;
    }
    if (section != null && profileId != null) {
      final payload = sectionPayload(section, data);
      final response = await _repo.saveSection(
        profileId: '$profileId',
        section: section,
        payload: payload,
      );
      if (!_ok(response)) return '${response['message'] ?? 'Save failed'}';
    }
    if (publish) {
      return submit();
    }
    return null;
  }

  Future<String?> submit() async {
    if (profileId == null) return 'Create biodata first';
    try {
      final response = await _repo.submit('$profileId');
      if (!_ok(response)) return '${response['message'] ?? 'Submit failed'}';
      profileApiStatus = 'submitted';
      status = BiodataStatus.live;
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  void publish() {
    submit();
  }

  Future<void> search([Map<String, dynamic> filters = const {}]) async {
    gateMessage = null;
    try {
      final response = await _repo.search(Map<String, dynamic>.from(filters));
      if (!_ok(response)) {
        final data = _data(response);
        gateMessage = '${response['message'] ?? data['message'] ?? 'Search unavailable'}';
        searchResults = [];
        notifyListeners();
        return;
      }
      final data = _data(response);
      final rows = data['rows'] is List ? data['rows'] as List : (data['data'] is Map ? (data['data']['rows'] ?? []) : []);
      searchResults = List<Map<String, dynamic>>.from(
        (rows as List).map((item) => Map<String, dynamic>.from(item as Map)),
      ).map(MatrimonialProfile.fromApi).toList();
    } catch (e) {
      gateMessage = e.toString();
      searchResults = [];
    }
    notifyListeners();
  }

  Future<MatrimonialProfile?> loadDetail(int id) async {
    final response = await _repo.profileDetail('$id');
    if (!_ok(response)) return null;
    return MatrimonialProfile.fromApi(_data(response));
  }

  bool isShortlisted(MatrimonialProfile profile) {
    return shortlisted.any((item) => profile.id != 0 ? item.id == profile.id : item.name == profile.name);
  }

  bool interestSent(MatrimonialProfile profile) {
    return sentInterests.any((item) => profile.id != 0 ? item.id == profile.id : item.name == profile.name);
  }

  bool isHidden(MatrimonialProfile profile) {
    return notSuitable.any((item) => item.id == profile.id && profile.id != 0);
  }

  Future<void> toggleShortlist(MatrimonialProfile profile) async {
    final remove = isShortlisted(profile);
    if (profile.id == 0) return;
    await _repo.shortlist('${profile.id}', remove: remove);
    await loadLists();
  }

  Future<void> sendInterest(MatrimonialProfile profile) async {
    if (profile.id == 0 || interestSent(profile)) return;
    await _repo.sendInterest('${profile.id}');
    await loadLists();
  }

  Future<void> hideProfile(MatrimonialProfile profile, {bool undo = false}) async {
    if (profile.id == 0) return;
    await _repo.hidden('${profile.id}', undo: undo);
    await loadLists();
    searchResults.removeWhere((item) => !undo && item.id == profile.id);
    notifyListeners();
  }

  Future<void> respondInterest(MatrimonialProfile profile, String statusValue) async {
    if (profile.interestId == null) return;
    await _repo.respondInterest('${profile.interestId}', statusValue);
    await loadLists();
  }

  Future<void> loadLists() async {
    try {
      final results = await Future.wait([
        _repo.lists('sent'),
        _repo.lists('received'),
        _repo.lists('shortlisted'),
        _repo.lists('hidden'),
      ]);
      sentInterests
        ..clear()
        ..addAll(_cards(results[0]));
      receivedInterests
        ..clear()
        ..addAll(_cards(results[1]));
      shortlisted
        ..clear()
        ..addAll(_cards(results[2]));
      notSuitable
        ..clear()
        ..addAll(_cards(results[3]));
      notifyListeners();
    } catch (_) {}
  }

  List<MatrimonialProfile> _cards(Map<String, dynamic> response) {
    final data = response['data'];
    final rows = data is List ? data : [];
    return rows.map((item) => MatrimonialProfile.fromApi(Map<String, dynamic>.from(item as Map))).toList();
  }

  Future<void> loadPreferences() async {
    if (profileId == null) return;
    try {
      final response = await _repo.getPreferences('$profileId');
      final data = _data(response);
      if (data.isNotEmpty) preferences = data;
      notifyListeners();
    } catch (_) {}
  }

  Future<String?> savePreferences(Map<String, dynamic> payload) async {
    if (profileId == null) return 'Create biodata first';
    final response = await _repo.savePreferences('$profileId', payload);
    if (!_ok(response)) return '${response['message'] ?? 'Could not save preferences'}';
    preferences = _data(response);
    notifyListeners();
    return null;
  }

  Future<void> updatePrivacy({bool? showPhoto, bool? showMobile}) async {
    if (showPhoto != null) privacy.showPhoto = showPhoto;
    if (showMobile != null) privacy.showMobile = showMobile;
    notifyListeners();
    if (profileId == null) return;
    await _repo.privacy('$profileId', showPhoto: showPhoto, showMobile: showMobile);
  }

  Future<String?> uploadFile({required String kind, required String path}) async {
    if (profileId == null) return 'Create biodata first';
    final response = await _repo.uploadMedia(profileId: '$profileId', kind: kind, file: File(path));
    if (!_ok(response)) return '${response['message'] ?? 'Upload failed'}';
    final data = _data(response);
    final mediaId = '${data['media_id'] ?? data['matrimonial_media_id'] ?? ''}';
    if (kind == 'biodata' && mediaId.isNotEmpty) {
      try {
        await _repo.extractBiodata('$profileId', mediaId);
      } catch (_) {}
    }
    return null;
  }

  Map<String, dynamic> sectionPayload(String section, MatrimonialBiodata data) {
    switch (section) {
      case 'personal':
        return {
          'dob': data.dob == null ? null : '${data.dob!.year.toString().padLeft(4, '0')}-${data.dob!.month.toString().padLeft(2, '0')}-${data.dob!.day.toString().padLeft(2, '0')}',
          'height_feet': int.tryParse(data.heightFeet.replaceAll(RegExp(r'[^0-9]'), '')),
          'height_inches': int.tryParse(data.heightInches.replaceAll(RegExp(r'[^0-9]'), '')),
          'marital_status_id': maritalId(data.maritalStatus),
          'body_type_id': lookupId('body_types', data.bodyType),
          'complexion_id': lookupId('complexions', data.complexion),
          'handicap_id': lookupId('handicaps', data.handicap),
          'birth_time': data.birthTimeLabel,
          'birth_place': data.birthPlace,
          'about': data.about,
          'facebook_url': data.facebook,
          'instagram_url': data.instagram,
          'linkedin_url': data.linkedin,
        };
      case 'occupation':
        return {
          'occupation_type_id': lookupId('occupation_types', data.occupation),
          'company_name': data.company,
          'nature_of_business': data.natureOfBusiness,
          'work_city': data.workCity,
          'income': data.income,
        };
      case 'family':
        return {
          'native_place': data.familyDetails.nativePlace,
          'family_structure_id': lookupId('family_structures', data.familyDetails.structure),
          'daddy_name': data.familyDetails.daddyName,
          'daddy_occupation': data.familyDetails.daddyOccupation,
          'daddy_mobile': data.familyDetails.daddyMobile,
          'daddy_address': data.familyDetails.daddyAddress,
          'daddy_city': data.familyDetails.daddyCity,
          'father_name': data.familyDetails.fatherName,
          'father_occupation': data.familyDetails.fatherOccupation,
          'father_company': data.familyDetails.fatherCompany,
          'father_nature': data.familyDetails.fatherNature,
          'father_location': data.familyDetails.fatherLocation,
          'father_mobile': data.familyDetails.fatherMobile,
          'father_address': data.familyDetails.fatherAddress,
          'father_city': data.familyDetails.fatherCity,
          'mother_name': data.familyDetails.motherName,
          'mother_occupation': data.familyDetails.motherOccupation,
          'mother_mobile': data.familyDetails.motherMobile,
        };
      case 'nanihal':
        return {
          'maternal_surname': data.nanihalDetails.maternalSurname,
          'nanihal_native_place': data.nanihalDetails.nativePlace,
          'nanaji_name': data.nanihalDetails.nanajiName,
          'nanaji_occupation': data.nanihalDetails.nanajiOccupation,
          'nanaji_mobile': data.nanihalDetails.nanajiMobile,
          'nanaji_address': data.nanihalDetails.nanajiAddress,
          'nanaji_city': data.nanihalDetails.nanajiCity,
          'naniji_name': data.nanihalDetails.nanijiName,
          'naniji_occupation': data.nanihalDetails.nanijiOccupation,
          'naniji_mobile': data.nanihalDetails.nanijiMobile,
        };
      case 'residence':
        return {
          'address_line1': data.residenceAddress,
          'address_line2': data.residenceAddressLine2,
          'pincode': data.residencePincode,
        };
      case 'education':
        return {
          'rows': [
            if (data.graduation.trim().isNotEmpty)
              {'education_level_id': 1, 'qualification_label': data.graduation, 'college_name': data.graduationCollege, 'institute_status': _status(data.graduationStatus)},
            if (data.additionalGraduation.trim().isNotEmpty)
              {'education_level_id': 2, 'qualification_label': data.additionalGraduation, 'college_name': data.additionalGraduationCollege, 'institute_status': _status(data.additionalGraduationStatus)},
            if (data.masters.trim().isNotEmpty)
              {'education_level_id': 3, 'qualification_label': data.masters, 'college_name': data.mastersCollege, 'institute_status': _status(data.mastersStatus)},
            if (data.additionalMasters.trim().isNotEmpty)
              {'education_level_id': 4, 'qualification_label': data.additionalMasters, 'college_name': data.additionalMastersCollege, 'institute_status': _status(data.additionalMastersStatus)},
            if (data.phd.trim().isNotEmpty)
              {'education_level_id': 5, 'qualification_label': data.phd, 'college_name': data.phdCollege, 'institute_status': _status(data.phdStatus)},
            if (data.professionalCourse.trim().isNotEmpty)
              {'education_level_id': 6, 'qualification_label': data.professionalCourse, 'college_name': data.professionalCollege, 'institute_status': _status(data.professionalStatus)},
          ],
        };
      case 'siblings':
        return {'rows': data.siblings.map(_relativeRow).toList()};
      case 'paternal':
        return {'rows': data.paternalRelatives.map(_relativeRow).toList()};
      case 'maternal':
        return {'rows': data.maternalRelatives.map(_relativeRow).toList()};
      case 'references':
        return {
          'rows': data.references
              .map((item) => {
                    'name': item.name,
                    'mobile': item.mobile,
                    'email': item.email,
                    'relationship': item.relationship,
                  })
              .toList(),
        };
      default:
        return {};
    }
  }

  Map<String, dynamic> _relativeRow(BiodataRelative item) {
    return {
      'relative_relation_id': lookupId('relative_relations', item.relation),
      'name': item.name,
      'location': item.location,
      'mobile': item.mobile,
      'occupation': item.occupation,
      'spouse_name': item.spouseName,
      'spouse_location': item.spouseLocation,
      'spouse_mobile': item.spouseMobile,
    };
  }

  String _status(String value) {
    final lower = value.toLowerCase();
    if (lower.contains('pursu')) return 'pursuing';
    return 'completed';
  }

  int maritalId(String label) {
    switch (label) {
      case 'Married':
        return 1;
      case 'Single':
      case 'Unmarried':
        return 2;
      case 'Widowed':
        return 3;
      case 'Divorced':
      case 'Awaiting divorce':
        return 4;
      default:
        return 0;
    }
  }

  int? lookupId(String key, String label) {
    if (label.trim().isEmpty) return null;
    final rows = lookups[key];
    if (rows is! List) return null;
    for (final row in rows) {
      if (row is Map && '${row['label']}'.toLowerCase() == label.toLowerCase()) {
        return int.tryParse('${row['id']}');
      }
    }
    return null;
  }
}

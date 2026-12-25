import 'dart:convert';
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
    this.biodataUrl = '',
    this.interestId,
    this.heightIn = 0,
    this.lastName = '',
    this.fatherName = '',
    this.maternalSurname = '',
    this.maternalPlace = '',
    this.paternalSurname = '',
    this.paternalPlace = '',
    this.maritalStatusId = 0,
    this.complexionId = 0,
    this.bodyTypeId = 0,
    this.occupationTypeId = 0,
    this.handicapId = 0,
    this.isBusiness = false,
    this.qualificationIds = const [],
    this.collegeNames = const [],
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
  final String biodataUrl;
  final int? interestId;
  final int heightIn;
  final String lastName;
  final String fatherName;
  final String maternalSurname;
  final String maternalPlace;
  final String paternalSurname;
  final String paternalPlace;
  final int maritalStatusId;
  final int complexionId;
  final int bodyTypeId;
  final int occupationTypeId;
  final int handicapId;
  final bool isBusiness;
  final List<int> qualificationIds;
  final List<String> collegeNames;

  factory MatrimonialProfile.fromApi(Map<String, dynamic> row) {
    final id = int.tryParse('${row['matrimonial_profile_id'] ?? 0}') ?? 0;
    var photo = '${row['photo_url'] ?? ''}'.trim();
    if (photo.isEmpty || photo == 'null') {
      final photos = row['photos'];
      if (photos is List && photos.isNotEmpty && photos.first is Map) {
        photo = '${(photos.first as Map)['file_url'] ?? (photos.first as Map)['file_path'] ?? ''}'.trim();
      }
    }
    var biodata = '${row['biodata_url'] ?? ''}'.trim();
    if (biodata.isEmpty || biodata == 'null') {
      final file = row['biodata_file'];
      if (file is Map) {
        biodata = '${file['file_url'] ?? file['file_path'] ?? ''}'.trim();
      }
    }
    if ((biodata.isEmpty || biodata == 'null') && id > 0) {
      biodata = 'assets/documents/matrimonial/$id/biodata.pdf';
    }
    List<int> ids(dynamic value) {
      if (value is! List) return const [];
      return value.map((item) => int.tryParse('$item') ?? 0).where((id) => id > 0).toList();
    }

    List<String> texts(dynamic value) {
      if (value is! List) return const [];
      return value.map((item) => '$item'.trim()).where((item) => item.isNotEmpty && item != 'null').toList();
    }

    String clean(dynamic value) {
      final text = '${value ?? ''}'.trim();
      return text == 'null' ? '' : text;
    }

    return MatrimonialProfile(
      id: id,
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
      photoUrl: photo == 'null' ? '' : photo,
      biodataUrl: biodata == 'null' ? '' : biodata,
      interestId: int.tryParse('${row['interest_id'] ?? ''}'),
      heightIn: int.tryParse('${row['height_in'] ?? 0}') ?? 0,
      lastName: clean(row['last_name']),
      fatherName: clean(row['father_name']),
      maternalSurname: clean(row['maternal_surname']),
      maternalPlace: clean(row['maternal_place'] ?? row['nanihal_native_place']),
      paternalSurname: clean(row['paternal_surname'] ?? row['last_name']),
      paternalPlace: clean(row['paternal_place'] ?? row['native_place']),
      maritalStatusId: int.tryParse('${row['marital_status_id'] ?? 0}') ?? 0,
      complexionId: int.tryParse('${row['complexion_id'] ?? 0}') ?? 0,
      bodyTypeId: int.tryParse('${row['body_type_id'] ?? 0}') ?? 0,
      occupationTypeId: int.tryParse('${row['occupation_type_id'] ?? 0}') ?? 0,
      handicapId: int.tryParse('${row['handicap_id'] ?? 0}') ?? 0,
      isBusiness: row['is_business'] == true || '${row['is_business']}' == '1',
      qualificationIds: ids(row['qualification_ids']),
      collegeNames: texts(row['college_names']),
    );
  }

  MatrimonialProfile copyWith({String? photoUrl, String? biodataUrl, String? about, String? mobile}) {
    return MatrimonialProfile(
      id: id,
      name: name,
      age: age,
      gender: gender,
      education: education,
      occupation: occupation,
      city: city,
      zone: zone,
      height: height,
      about: about ?? this.about,
      mobile: mobile ?? this.mobile,
      photoUrl: photoUrl ?? this.photoUrl,
      biodataUrl: biodataUrl ?? this.biodataUrl,
      interestId: interestId,
      heightIn: heightIn,
      lastName: lastName,
      fatherName: fatherName,
      maternalSurname: maternalSurname,
      maternalPlace: maternalPlace,
      paternalSurname: paternalSurname,
      paternalPlace: paternalPlace,
      maritalStatusId: maritalStatusId,
      complexionId: complexionId,
      bodyTypeId: bodyTypeId,
      occupationTypeId: occupationTypeId,
      handicapId: handicapId,
      isBusiness: isBusiness,
      qualificationIds: qualificationIds,
      collegeNames: collegeNames,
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
  int? ownProfileId;
  int? searchProfileId;
  String? searchActorMemberId;
  String? activeCandidateMemberId;
  bool hasAccountBiodata = false;
  String profileApiStatus = '';
  bool eligible = false;
  bool canDiscover = false;
  bool preferencesSaved = false;
  String searchProfileType = '';
  bool loading = false;
  String? error;
  String? gateMessage;
  List<String> missingSections = [];
  List<Map<String, dynamic>> familyCandidates = [];
  Map<String, dynamic> memberInfo = {};
  String photoUrl = '';
  String biodataFileUrl = '';
  String photoLocalPath = '';
  String biodataLocalPath = '';

  String get viewablePhotoPath => photoLocalPath.isNotEmpty ? photoLocalPath : photoUrl;
  String get viewableBiodataPath => biodataLocalPath.isNotEmpty ? biodataLocalPath : biodataFileUrl;
  bool get hasUploadedPhoto => viewablePhotoPath.isNotEmpty;
  bool get hasUploadedBiodataFile => viewableBiodataPath.isNotEmpty;

  String get memberName => _clean(memberInfo['name']);
  String get memberFirstName {
    final first = _clean(memberInfo['first_name']);
    if (first.isNotEmpty) return first;
    final name = memberName;
    if (name.isEmpty) return '';
    return name.split(RegExp(r'\s+')).first;
  }
  String get memberMobile => _clean(memberInfo['mobile']);
  String get memberEmail => _clean(memberInfo['email']);
  String get memberFatherName => _clean(memberInfo['father_name']);
  String get memberMotherName => _clean(memberInfo['mother_name']);
  String get loggedInMemberId => _clean(memberInfo['member_id']);

  Map<String, dynamic>? candidateById(String? candidateMemberId) {
    if (candidateMemberId == null || candidateMemberId.isEmpty) return null;
    for (final row in familyCandidates) {
      if ('${row['member_id']}' == candidateMemberId) return row;
    }
    return null;
  }

  Map<String, dynamic> get activeCandidate {
    return candidateById(activeCandidateMemberId) ??
        (activeCandidateMemberId == null || activeCandidateMemberId == loggedInMemberId ? memberInfo : <String, dynamic>{});
  }

  String get biodataName {
    final candidate = activeCandidate;
    final name = [
      _clean(candidate['first_name']),
      _clean(candidate['middle_name']),
      _clean(candidate['last_name']),
    ].where((part) => part.isNotEmpty).join(' ');
    if (name.isNotEmpty) return name;
    final fallback = _clean(candidate['name']);
    return fallback.isNotEmpty ? fallback : memberName;
  }

  String get biodataMobile => _clean(activeCandidate['mobile']).isNotEmpty ? _clean(activeCandidate['mobile']) : memberMobile;
  String get biodataEmail => _clean(activeCandidate['email']).isNotEmpty ? _clean(activeCandidate['email']) : memberEmail;

  bool get hasBiodataContent {
    final data = biodata;
    if (data == null) return false;
    return data.dob != null ||
        data.about.trim().isNotEmpty ||
        data.fatherName.trim().isNotEmpty ||
        data.occupation.trim().isNotEmpty ||
        data.education.trim().isNotEmpty ||
        data.graduation.trim().isNotEmpty ||
        data.birthPlace.trim().isNotEmpty ||
        data.heightFeet.trim().isNotEmpty;
  }

  String _clean(dynamic value) {
    final text = '${value ?? ''}'.trim();
    return text == 'null' ? '' : text;
  }

  Map<String, dynamic> lookups = {};
  Map<String, dynamic> preferences = {};
  List<MatrimonialProfile> allSearchResults = [];
  List<MatrimonialProfile> searchResults = [];
  String browseQuery = '';
  Map<String, dynamic>? browseUiFilters;
  final List<MatrimonialProfile> sentInterests = [];
  final List<MatrimonialProfile> receivedInterests = [];
  final List<MatrimonialProfile> shortlisted = [];
  final List<MatrimonialProfile> notSuitable = [];
  final MatrimonialPrivacy privacy = MatrimonialPrivacy();

  List<MatrimonialProfile> get profiles => searchResults;

  String get statusLabel {
    if (status == BiodataStatus.notCreated) return 'Not created';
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
      preferencesSaved = data['preferences_saved'] == true;
      searchProfileType = '${data['search_profile_type'] ?? ''}';
      missingSections = List<String>.from(data['missing_sections'] ?? []);
      familyCandidates = List<Map<String, dynamic>>.from(
        (data['family_candidates'] as List? ?? []).map((item) => Map<String, dynamic>.from(item as Map)),
      );
      if (data['member'] is Map) {
        memberInfo = Map<String, dynamic>.from(data['member'] as Map);
      }
      final ownProfile = data['own_profile'];
      final searchProfile = data['search_profile'];
      final accountProfile = data['account_profile'];
      final profile = data['profile'];
      ownProfileId = null;
      searchProfileId = null;
      hasAccountBiodata = false;
      searchActorMemberId = loggedInMemberId.isNotEmpty ? loggedInMemberId : null;
      if (searchProfile is Map) {
        searchProfileId = int.tryParse('${searchProfile['matrimonial_profile_id'] ?? ''}');
        final searchStatus = '${searchProfile['status'] ?? ''}';
        if (searchStatus == 'submitted' || searchStatus == 'approved') {
          canDiscover = eligible;
        }
      } else if (profile is Map) {
        final summary = Map<String, dynamic>.from(profile);
        final statusValue = '${summary['status'] ?? ''}';
        if (statusValue == 'submitted' || statusValue == 'approved') {
          searchProfileId = int.tryParse('${summary['matrimonial_profile_id'] ?? ''}');
          canDiscover = eligible;
        }
      }
      if (ownProfile is Map) {
        ownProfileId = int.tryParse('${ownProfile['matrimonial_profile_id'] ?? ''}');
      } else if (profile is Map) {
        final summary = Map<String, dynamic>.from(profile);
        final candidateId = '${summary['candidate_member_id'] ?? ''}';
        if (candidateId.isEmpty || candidateId == 'null' || candidateId == loggedInMemberId) {
          ownProfileId = int.tryParse('${summary['matrimonial_profile_id'] ?? ''}');
        }
      }
      try {
        lookups = _data(await _repo.lookups());
      } catch (_) {}
      final accountCandidate = await _resolveAccountCandidate(accountProfile);
      if (accountCandidate != null && accountCandidate.isNotEmpty) {
        final loadError = await loadExistingProfile(accountCandidate);
        if (loadError != null) error = loadError;
      } else {
        activeCandidateMemberId = loggedInMemberId.isNotEmpty ? loggedInMemberId : null;
        profileId = null;
        profileApiStatus = '';
        status = BiodataStatus.notCreated;
        biodata = null;
        hasAccountBiodata = false;
        _clearMedia();
      }
      await resolveDiscoveryActor();
      await Future.wait([
        loadLists(),
        loadPreferences(),
      ]);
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
      searchProfileId ??= profileId;
      canDiscover = eligible || canDiscover;
      final type = '${profile['profile_type'] ?? ''}';
      if (type == 'bride' || type == 'groom') {
        searchProfileType = type == 'bride' ? 'groom' : 'bride';
      }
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

  String inferredProfileType({String? candidateMemberId}) {
    if (candidateMemberId != null) {
      for (final row in familyCandidates) {
        if ('${row['member_id']}' == candidateMemberId) {
          return '${row['gender_id']}' == '2' ? 'Bride' : 'Groom';
        }
      }
    }
    if ('${memberInfo['gender_id']}' == '2' || '${memberInfo['profile_type']}' == 'bride') {
      return 'Bride';
    }
    return 'Groom';
  }

  Future<String?> ensureProfile({String? profileType, String? candidateMemberId}) async {
    if (hasAccountBiodata && activeCandidateMemberId != null && activeCandidateMemberId!.isNotEmpty) {
      return loadExistingProfile(activeCandidateMemberId!);
    }
    final existingCandidate = await _resolveAccountCandidate(null);
    if (existingCandidate != null && existingCandidate.isNotEmpty) {
      return loadExistingProfile(existingCandidate);
    }
    final candidateId = (candidateMemberId ?? activeCandidateMemberId ?? loggedInMemberId).trim();
    if (candidateId.isNotEmpty) {
      activeCandidateMemberId = candidateId;
    }
    final type = (profileType ?? inferredProfileType(candidateMemberId: activeCandidateMemberId)).toLowerCase() == 'bride'
        ? 'bride'
        : 'groom';
    try {
      final response = await _repo.createProfile(
        profileType: type,
        candidateMemberId: activeCandidateMemberId,
      );
      if (!_ok(response)) return _friendlyError(response['message'] ?? 'Could not create profile');
      final data = _data(response);
      final profile = data['profile'] is Map ? Map<String, dynamic>.from(data['profile'] as Map) : data;
      final summary = profile['profile'] is Map ? Map<String, dynamic>.from(profile['profile'] as Map) : profile;
      _applyProfileSummary(summary);
      final returnedCandidate = '${summary['candidate_member_id'] ?? ''}'.trim();
      if (returnedCandidate.isNotEmpty && returnedCandidate != 'null') {
        activeCandidateMemberId = returnedCandidate;
      }
      hasAccountBiodata = true;
      if ('${summary['status']}' == 'submitted' || '${summary['status']}' == 'approved') {
        status = BiodataStatus.live;
      } else {
        status = BiodataStatus.draft;
      }
      notifyListeners();
      return null;
    } catch (e) {
      return _friendlyError(e);
    }
  }

  Future<String?> loadCandidateProfile(String candidateMemberId) async {
    if (hasAccountBiodata && activeCandidateMemberId != null && activeCandidateMemberId!.isNotEmpty) {
      return loadExistingProfile(activeCandidateMemberId!);
    }
    return loadExistingProfile(candidateMemberId);
  }

  Future<String?> loadExistingProfile(String candidateMemberId) async {
    if (activeCandidateMemberId != candidateMemberId) {
      _clearMedia();
    }
    activeCandidateMemberId = candidateMemberId;
    try {
      final response = await _repo.getProfileForCandidate(candidateMemberId);
      if (!_ok(response)) {
        profileId = null;
        profileApiStatus = '';
        status = BiodataStatus.notCreated;
        biodata = null;
        hasAccountBiodata = false;
        _clearMedia();
        notifyListeners();
        return null;
      }
      final data = _data(response);
      final summary = data['profile'] is Map ? Map<String, dynamic>.from(data['profile'] as Map) : data;
      final returnedCandidate = '${summary['candidate_member_id'] ?? ''}'.trim();
      if (returnedCandidate.isNotEmpty && returnedCandidate != 'null') {
        activeCandidateMemberId = returnedCandidate;
      }
      _applyFullProfile(data);
      hasAccountBiodata = _profileIsStarted();
      if (!hasAccountBiodata && status != BiodataStatus.live) {
        status = BiodataStatus.notCreated;
        profileApiStatus = '';
      }
      if (hasAccountBiodata && status == BiodataStatus.live) {
        final candidateId = (activeCandidateMemberId ?? '').trim();
        if (candidateId.isNotEmpty) {
          searchActorMemberId = candidateId;
        }
      }
      await loadLists();
      notifyListeners();
      return null;
    } catch (e) {
      final message = _friendlyError(e);
      if (message.toLowerCase().contains('not found') || message.contains('404')) {
        profileId = null;
        profileApiStatus = '';
        status = BiodataStatus.notCreated;
        biodata = null;
        hasAccountBiodata = false;
        _clearMedia();
        notifyListeners();
        return null;
      }
      return message;
    }
  }

  bool _profileIsStarted() {
    if (status == BiodataStatus.live || profileApiStatus == 'submitted' || profileApiStatus == 'approved') {
      return true;
    }
    return hasBiodataContent || hasUploadedPhoto || hasUploadedBiodataFile;
  }

  bool _fullProfileIsStarted(Map<String, dynamic> data) {
    final summary = data['profile'] is Map ? Map<String, dynamic>.from(data['profile'] as Map) : data;
    final statusValue = '${summary['status'] ?? ''}';
    if (statusValue == 'submitted' || statusValue == 'approved') return true;
    final photo = data['photo'] is Map ? Map<String, dynamic>.from(data['photo'] as Map) : <String, dynamic>{};
    final biodataFile = data['biodata_file'] is Map ? Map<String, dynamic>.from(data['biodata_file'] as Map) : <String, dynamic>{};
    final media = data['media'] is Map ? Map<String, dynamic>.from(data['media'] as Map) : <String, dynamic>{};
    final mediaPhoto = media['photo'] is Map ? Map<String, dynamic>.from(media['photo'] as Map) : <String, dynamic>{};
    final mediaBiodata = media['biodata'] is Map ? Map<String, dynamic>.from(media['biodata'] as Map) : <String, dynamic>{};
    if (_clean(photo['file_url'] ?? photo['file_path']).isNotEmpty) return true;
    if (_clean(biodataFile['file_url'] ?? biodataFile['file_path']).isNotEmpty) return true;
    if (_clean(mediaPhoto['file_url'] ?? mediaPhoto['file_path']).isNotEmpty) return true;
    if (_clean(mediaBiodata['file_url'] ?? mediaBiodata['file_path']).isNotEmpty) return true;
    final revision = data['draft'] is Map
        ? Map<String, dynamic>.from(data['draft'] as Map)
        : (data['live'] is Map ? Map<String, dynamic>.from(data['live'] as Map) : <String, dynamic>{});
    return _revisionHasContent(revision);
  }

  Future<String?> _resolveAccountCandidate(dynamic accountProfile) async {
    Map<String, dynamic>? live;
    Map<String, dynamic>? started;
    final candidateIds = <String>{
      if (loggedInMemberId.isNotEmpty) loggedInMemberId,
      ...familyCandidates.map((row) => '${row['member_id'] ?? ''}').where((id) => id.isNotEmpty),
    };
    if (accountProfile is Map) {
      final hinted = '${accountProfile['candidate_member_id'] ?? ''}'.trim();
      if (hinted.isNotEmpty && hinted != 'null') {
        candidateIds.add(hinted);
      }
    }
    for (final candidateId in candidateIds) {
      try {
        final response = await _repo.getProfileForCandidate(candidateId);
        if (!_ok(response)) continue;
        final data = _data(response);
        final summary = data['profile'] is Map ? Map<String, dynamic>.from(data['profile'] as Map) : data;
        final statusValue = '${summary['status'] ?? ''}';
        if (statusValue == 'submitted' || statusValue == 'approved') {
          live ??= summary;
        } else if (_fullProfileIsStarted(data)) {
          started ??= summary;
        }
      } catch (_) {}
    }
    final chosen = live ?? started;
    if (chosen == null) return null;
    hasAccountBiodata = true;
    return '${chosen['candidate_member_id'] ?? ''}';
  }

  Future<String?> saveBiodata(MatrimonialBiodata data, {required bool publish, String? section, String? candidateMemberId}) async {
    biodata = data;
    if (status == BiodataStatus.notCreated) status = BiodataStatus.draft;
    notifyListeners();
    final candidateId = hasAccountBiodata
        ? (activeCandidateMemberId ?? candidateMemberId)
        : (candidateMemberId ?? activeCandidateMemberId);
    if (candidateId != null && candidateId.isNotEmpty) {
      activeCandidateMemberId = candidateId;
    }
    final err = await ensureProfile(
      profileType: data.gender == 'Female' ? 'bride' : 'groom',
      candidateMemberId: candidateId,
    );
    if (err != null) return err;
    if (profileId != null) {
      final sections = section == null
          ? const ['personal', 'education', 'occupation', 'family', 'siblings', 'paternal', 'nanihal', 'maternal', 'residence', 'references']
          : [section];
      for (final item in sections) {
        final payload = sectionPayload(item, data);
        final response = await _repo.saveSection(
          profileId: '$profileId',
          section: item,
          payload: payload,
        );
        if (!_ok(response)) return '${response['message'] ?? 'Save failed'}';
      }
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
      searchProfileId = profileId;
      canDiscover = eligible;
      final publishedType = biodata?.gender == 'Female' ? 'bride' : 'groom';
      searchProfileType = publishedType == 'bride' ? 'groom' : 'bride';
      notifyListeners();
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  void publish() {
    submit();
  }

  String _friendlyError(Object error) {
    final text = error.toString();
    final start = text.indexOf('{');
    if (start >= 0) {
      try {
        final decoded = jsonDecode(text.substring(start));
        if (decoded is Map && decoded['message'] != null) {
          return '${decoded['message']}';
        }
      } catch (_) {}
    }
    return text
        .replaceFirst('Exception: ', '')
        .replaceFirst('Internal Server Error: ', '')
        .replaceFirst('Bad Request: ', '')
        .trim();
  }

  bool get canSearch {
    if (!eligible) return false;
    if (canDiscover || searchProfileId != null) return true;
    if (familyCandidates.isNotEmpty) return true;
    return status == BiodataStatus.live || profileApiStatus == 'submitted' || profileApiStatus == 'approved';
  }

  String? get _discoveryMemberId {
    final actor = (searchActorMemberId ?? '').trim();
    if (actor.isNotEmpty) return actor;
    return loggedInMemberId.isNotEmpty ? loggedInMemberId : null;
  }

  String get searchMatchLabel {
    if (searchProfileType == 'bride') return 'Bride profiles';
    if (searchProfileType == 'groom') return 'Groom profiles';
    if (biodata?.gender == 'Female') return 'Groom profiles';
    if (biodata?.gender == 'Male') return 'Bride profiles';
    if ('${memberInfo['profile_type']}' == 'bride' || '${memberInfo['gender_id']}' == '2') {
      return 'Groom profiles';
    }
    return 'Bride profiles';
  }

  Map<String, dynamic> get _browseFetchPayload {
    return {
      'limit': 50,
      'age_min': 18,
      'age_max': 50,
      'height_in_min': 48,
      'height_in_max': 84,
      'handicap_filter': 'any',
      'require_college_name': '0',
      'maternal_surname': '',
      'maternal_place': '',
      'paternal_text': '',
      'paternal_surname': '',
      'paternal_place': '',
      'college_name': '',
      'business_only': '0',
      'qualification_ids': <int>[],
      'complexion_ids': <int>[],
      'marital_status_ids': <int>[],
      'body_type_ids': <int>[],
      'occupation_type_ids': <int>[],
      'city_ids': <int>[],
    };
  }

  Future<void> search([Map<String, dynamic> filters = const {}]) async {
    gateMessage = null;
    if (filters['q'] != null) {
      browseQuery = '${filters['q'] ?? ''}'.trim();
    }
    if (!eligible && !canSearch) {
      gateMessage = 'Complete and publish your biodata before searching.';
      allSearchResults = [];
      searchResults = [];
      notifyListeners();
      return;
    }
    final payload = Map<String, dynamic>.from(_browseFetchPayload);
    try {
      var response = await _repo.search(payload);
      var data = _data(response);
      if (data['ok'] == false) {
        final unlocked = await _saveDefaultPreferences();
        if (unlocked) {
          response = await _repo.search(payload);
          data = _data(response);
        }
      }
      if (data['ok'] == false || !_ok(response)) {
        final familyData = await _searchUsingFamilyLiveProfile(payload);
        if (familyData != null) {
          data = familyData;
          response = {'status': true, 'data': familyData};
        }
      }
      if (data['ok'] == false) {
        gateMessage = '${data['message'] ?? response['message'] ?? 'Complete and publish your biodata before searching'}';
        allSearchResults = [];
        searchResults = [];
        notifyListeners();
        return;
      }
      if ('${data['profile_type'] ?? ''}'.isNotEmpty) {
        searchProfileType = '${data['profile_type']}';
      }
      if (!_ok(response)) {
        gateMessage = _friendlyError(response['message'] ?? 'Search unavailable');
        allSearchResults = [];
        searchResults = [];
        notifyListeners();
        return;
      }
      final rows = data['rows'] is List ? data['rows'] as List : [];
      allSearchResults = List<Map<String, dynamic>>.from(
        rows.map((item) => Map<String, dynamic>.from(item as Map)),
      ).map(MatrimonialProfile.fromApi).toList();
      canDiscover = true;
      await loadLists();
      applyLocalBrowseFilters();
    } catch (e) {
      gateMessage = _friendlyError(e);
      allSearchResults = [];
      searchResults = [];
    }
    notifyListeners();
  }

  void applyLocalBrowseFilters({String? query, Map<String, dynamic>? filters, bool? filtersApplied}) {
    if (query != null) browseQuery = query.trim();
    if (filtersApplied == false) {
      browseUiFilters = null;
    } else if (filters != null) {
      browseUiFilters = Map<String, dynamic>.from(filters);
    }
    var rows = List<MatrimonialProfile>.from(allSearchResults);
    rows = rows.where((profile) => _matchesCriteria(profile, preferences)).toList();
    if (browseUiFilters != null) {
      rows = rows.where((profile) => _matchesCriteria(profile, browseUiFilters!)).toList();
    }
    if (browseQuery.isNotEmpty) {
      final needle = browseQuery.toLowerCase();
      rows = rows.where((profile) {
        return profile.name.toLowerCase().contains(needle) ||
            profile.city.toLowerCase().contains(needle) ||
            profile.occupation.toLowerCase().contains(needle) ||
            profile.education.toLowerCase().contains(needle) ||
            profile.zone.toLowerCase().contains(needle);
      }).toList();
    }
    searchResults = rows;
    notifyListeners();
  }

  bool _matchesCriteria(MatrimonialProfile profile, Map<String, dynamic> criteria) {
    final ageMin = int.tryParse('${criteria['age_min'] ?? ''}');
    final ageMax = int.tryParse('${criteria['age_max'] ?? ''}');
    if (ageMin != null && profile.age > 0 && profile.age < ageMin) return false;
    if (ageMax != null && profile.age > 0 && profile.age > ageMax) return false;

    final heightMin = int.tryParse('${criteria['height_in_min'] ?? ''}');
    final heightMax = int.tryParse('${criteria['height_in_max'] ?? ''}');
    final heightIn = _profileHeightIn(profile);
    if (heightMin != null && heightIn > 0 && heightIn < heightMin) return false;
    if (heightMax != null && heightIn > 0 && heightIn > heightMax) return false;

    if (!_matchesId(profile.maritalStatusId, criteria['marital_status_ids'] ?? criteria['marital_statuses'], 'marital_status_id')) {
      return false;
    }
    if (!_matchesId(profile.complexionId, criteria['complexion_ids'] ?? criteria['complexions'], 'complexion_id')) {
      return false;
    }
    if (!_matchesId(profile.bodyTypeId, criteria['body_type_ids'] ?? criteria['body_types'], 'body_type_id')) {
      return false;
    }
    if (!_matchesId(profile.occupationTypeId, criteria['occupation_type_ids'] ?? criteria['occupation_types'], 'occupation_type_id')) {
      return false;
    }

    final handicap = '${criteria['handicap_filter'] ?? 'any'}';
    if (profile.handicapId > 0) {
      if (handicap == 'no_handicap' && profile.handicapId != 1) return false;
      if (handicap == 'handicap_ok' && profile.handicapId == 1) return false;
    }

    final college = '${criteria['college_name'] ?? criteria['college'] ?? ''}'.trim().toLowerCase();
    final requireCollege = criteria['require_college_name'] == true || '${criteria['require_college_name']}' == '1';
    if (college.isNotEmpty) {
      final colleges = [
        profile.education,
        ...profile.collegeNames,
      ].join(' ').toLowerCase();
      if (!colleges.contains(college)) return false;
    } else if (requireCollege && profile.collegeNames.isEmpty && profile.education.trim().isEmpty) {
      return false;
    }

    final businessOnly = criteria['business_only'] == true || '${criteria['business_only']}' == '1';
    if (businessOnly && profile.occupationTypeId > 0 && !profile.isBusiness) return false;

    final qualIds = _idList(criteria['qualification_ids'] ?? criteria['qualifications'], 'qualification_id');
    if (qualIds.isNotEmpty && profile.qualificationIds.isNotEmpty) {
      if (!profile.qualificationIds.any(qualIds.contains)) return false;
    }

    final maternalSurname = '${criteria['maternal_surname'] ?? ''}'.trim();
    if (maternalSurname.isNotEmpty && maternalSurname != 'null' && _surnameMatches(profile, maternalSurname)) {
      return false;
    }
    final paternalSurname = '${criteria['paternal_surname'] ?? criteria['paternal_text'] ?? ''}'.trim();
    if (paternalSurname.isNotEmpty && paternalSurname != 'null' && _surnameMatches(profile, paternalSurname)) {
      return false;
    }

    final maternalPlace = '${criteria['maternal_place'] ?? ''}'.trim().toLowerCase();
    if (maternalPlace.isNotEmpty && maternalPlace != 'null' && profile.maternalPlace.isNotEmpty) {
      if (!profile.maternalPlace.toLowerCase().contains(maternalPlace)) return false;
    }
    final paternalPlace = '${criteria['paternal_place'] ?? ''}'.trim().toLowerCase();
    if (paternalPlace.isNotEmpty && paternalPlace != 'null' && profile.paternalPlace.isNotEmpty) {
      if (!profile.paternalPlace.toLowerCase().contains(paternalPlace)) return false;
    }
    return true;
  }

  bool _surnameMatches(MatrimonialProfile profile, String surname) {
    final needle = surname.trim().toLowerCase();
    if (needle.isEmpty) return false;
    return [
      profile.name,
      profile.lastName,
      profile.fatherName,
      profile.maternalSurname,
      profile.paternalSurname,
    ].any((value) => value.toLowerCase().contains(needle));
  }

  bool _matchesId(int profileId, dynamic raw, String key) {
    final ids = _idList(raw, key);
    if (ids.isEmpty || profileId <= 0) return true;
    return ids.contains(profileId);
  }

  List<int> _idList(dynamic raw, String key) {
    if (raw is! List) return const [];
    return raw.map((item) {
      if (item is Map) return int.tryParse('${item[key] ?? item['id'] ?? ''}') ?? 0;
      return int.tryParse('$item') ?? 0;
    }).where((id) => id > 0).toList();
  }

  int _profileHeightIn(MatrimonialProfile profile) {
    if (profile.heightIn > 0) return profile.heightIn;
    final match = RegExp(r"(\d+)\s*'\s*(\d+)").firstMatch(profile.height);
    if (match == null) return 0;
    return (int.tryParse(match.group(1) ?? '') ?? 0) * 12 + (int.tryParse(match.group(2) ?? '') ?? 0);
  }

  Future<Map<String, dynamic>?> _searchUsingFamilyLiveProfile(Map<String, dynamic> filters) async {
    for (final candidate in familyCandidates) {
      final candidateId = '${candidate['member_id'] ?? ''}'.trim();
      if (candidateId.isEmpty || candidateId == loggedInMemberId) continue;
      try {
        final eligibility = await _repo.eligibility(asMemberId: candidateId);
        final gate = _data(eligibility);
        final live = gate['can_discover'] == true ||
            '${(gate['profile'] is Map ? gate['profile']['status'] : '')}' == 'submitted' ||
            '${(gate['profile'] is Map ? gate['profile']['status'] : '')}' == 'approved' ||
            '${(gate['own_profile'] is Map ? gate['own_profile']['status'] : '')}' == 'submitted' ||
            '${(gate['own_profile'] is Map ? gate['own_profile']['status'] : '')}' == 'approved';
        if (!live) continue;
        final response = await _repo.search(Map<String, dynamic>.from(filters), asMemberId: candidateId);
        final data = _data(response);
        if (data['ok'] == false || !_ok(response)) continue;
        searchActorMemberId = candidateId;
        canDiscover = true;
        final profile = gate['search_profile'] is Map
            ? Map<String, dynamic>.from(gate['search_profile'] as Map)
            : (gate['own_profile'] is Map
                ? Map<String, dynamic>.from(gate['own_profile'] as Map)
                : (gate['profile'] is Map ? Map<String, dynamic>.from(gate['profile'] as Map) : <String, dynamic>{}));
        searchProfileId = int.tryParse('${profile['matrimonial_profile_id'] ?? ''}') ?? searchProfileId;
        final type = '${profile['profile_type'] ?? ''}';
        if (type == 'bride' || type == 'groom') {
          searchProfileType = type == 'bride' ? 'groom' : 'bride';
        } else if ('${candidate['gender_id']}' == '2') {
          searchProfileType = 'groom';
        } else {
          searchProfileType = 'bride';
        }
        await loadPreferences();
        return data;
      } catch (_) {}
    }
    return null;
  }

  Future<MatrimonialProfile?> loadDetail(int id) async {
    var response = await _repo.profileDetail('$id', asMemberId: _discoveryMemberId);
    if (!_ok(response) && canSearch) {
      final unlocked = await _saveDefaultPreferences();
      if (unlocked) {
        response = await _repo.profileDetail('$id', asMemberId: _discoveryMemberId);
      }
    }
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
    await _repo.shortlist('${profile.id}', remove: remove, asMemberId: _discoveryMemberId);
    await loadLists();
  }

  Future<void> sendInterest(MatrimonialProfile profile) async {
    if (profile.id == 0 || interestSent(profile)) return;
    await _repo.sendInterest('${profile.id}', asMemberId: _discoveryMemberId);
    await loadLists();
  }

  Future<void> hideProfile(MatrimonialProfile profile, {bool undo = false}) async {
    if (profile.id == 0) return;
    await _repo.hidden('${profile.id}', undo: undo, asMemberId: _discoveryMemberId);
    await loadLists();
    if (!undo) {
      allSearchResults.removeWhere((item) => item.id == profile.id);
      searchResults.removeWhere((item) => item.id == profile.id);
    }
    notifyListeners();
  }

  Future<void> respondInterest(MatrimonialProfile profile, String statusValue) async {
    if (profile.interestId == null) return;
    await _repo.respondInterest('${profile.interestId}', statusValue);
    await loadLists();
  }

  Future<void> resolveDiscoveryActor() async {
    final loggedIn = loggedInMemberId;
    if (loggedIn.isEmpty) return;
    if (await _actorCanDiscover(loggedIn)) {
      searchActorMemberId = loggedIn;
      return;
    }
    for (final candidate in familyCandidates) {
      final candidateId = '${candidate['member_id'] ?? ''}'.trim();
      if (candidateId.isEmpty || candidateId == loggedIn) continue;
      if (await _actorCanDiscover(candidateId, candidate: candidate)) {
        return;
      }
    }
    searchActorMemberId = loggedIn;
  }

  Future<bool> _actorCanDiscover(String memberId, {Map<String, dynamic>? candidate}) async {
    try {
      final eligibility = await _repo.eligibility(asMemberId: memberId);
      final gate = _data(eligibility);
      final live = gate['can_discover'] == true ||
          '${(gate['search_profile'] is Map ? gate['search_profile']['status'] : '')}' == 'submitted' ||
          '${(gate['search_profile'] is Map ? gate['search_profile']['status'] : '')}' == 'approved' ||
          '${(gate['profile'] is Map ? gate['profile']['status'] : '')}' == 'submitted' ||
          '${(gate['profile'] is Map ? gate['profile']['status'] : '')}' == 'approved' ||
          '${(gate['own_profile'] is Map ? gate['own_profile']['status'] : '')}' == 'submitted' ||
          '${(gate['own_profile'] is Map ? gate['own_profile']['status'] : '')}' == 'approved';
      if (!live) return false;
      searchActorMemberId = memberId;
      canDiscover = eligible || gate['can_discover'] == true || live;
      final profile = gate['search_profile'] is Map
          ? Map<String, dynamic>.from(gate['search_profile'] as Map)
          : (gate['own_profile'] is Map
              ? Map<String, dynamic>.from(gate['own_profile'] as Map)
              : (gate['profile'] is Map ? Map<String, dynamic>.from(gate['profile'] as Map) : <String, dynamic>{}));
      searchProfileId = int.tryParse('${profile['matrimonial_profile_id'] ?? ''}') ?? searchProfileId;
      final type = '${profile['profile_type'] ?? ''}';
      if (type == 'bride' || type == 'groom') {
        searchProfileType = type == 'bride' ? 'groom' : 'bride';
      } else if (candidate != null && '${candidate['gender_id']}' == '2') {
        searchProfileType = 'groom';
      } else if (candidate != null) {
        searchProfileType = 'bride';
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> loadLists() async {
    try {
      await resolveDiscoveryActor();
      final actor = _discoveryMemberId;
      final results = await Future.wait([
        _repo.lists('sent', asMemberId: actor),
        _repo.lists('received', asMemberId: actor),
        _repo.lists('shortlisted', asMemberId: actor),
        _repo.lists('hidden', asMemberId: actor),
      ]);
      final sent = _cards(results[0]);
      final received = _cards(results[1]);
      final saved = _cards(results[2]);
      final hidden = _cards(results[3]);
      if (sent == null || received == null || saved == null || hidden == null) {
        return;
      }
      sentInterests
        ..clear()
        ..addAll(sent);
      receivedInterests
        ..clear()
        ..addAll(received);
      shortlisted
        ..clear()
        ..addAll(saved);
      notSuitable
        ..clear()
        ..addAll(hidden);
      notifyListeners();
    } catch (_) {}
  }

  List<MatrimonialProfile>? _cards(Map<String, dynamic> response) {
    if (!_ok(response)) return null;
    final data = response['data'];
    final rows = data is List ? data : [];
    return rows
        .whereType<Map>()
        .map((item) => MatrimonialProfile.fromApi(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> loadPreferences() async {
    final prefProfileId = searchProfileId ?? ownProfileId ?? profileId;
    if (prefProfileId == null) return;
    try {
      final response = await _repo.getPreferences('$prefProfileId', asMemberId: _discoveryMemberId);
      final data = _data(response);
      if (data.isNotEmpty) {
        preferences = data;
        preferencesSaved = _hasPreferenceValues(data);
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<String?> savePreferences(Map<String, dynamic> payload) async {
    final prefProfileId = searchProfileId ?? ownProfileId ?? profileId;
    if (prefProfileId == null) return 'Create biodata first';
    final response = await _repo.savePreferences('$prefProfileId', payload, asMemberId: _discoveryMemberId);
    if (!_ok(response)) return '${response['message'] ?? 'Could not save preferences'}';
    preferences = _data(response);
    preferencesSaved = _hasPreferenceValues(preferences);
    applyLocalBrowseFilters();
    return null;
  }

  bool _hasPreferenceValues(Map<String, dynamic> prefs) {
    const keys = [
      'age_min',
      'age_max',
      'height_in_min',
      'height_in_max',
      'college_name',
      'maternal_surname',
      'maternal_place',
      'paternal_text',
      'paternal_place',
      'prefer_city_id',
    ];
    for (final key in keys) {
      final value = '${prefs[key] ?? ''}'.trim();
      if (value.isNotEmpty && value != 'null' && value != '0') return true;
    }
    if ('${prefs['require_college_name']}' == '1' || prefs['require_college_name'] == true) return true;
    if ('${prefs['business_only']}' == '1' || prefs['business_only'] == true) return true;
    final handicap = '${prefs['handicap_filter'] ?? 'any'}';
    if (handicap.isNotEmpty && handicap != 'any' && handicap != 'null') return true;
    for (final key in ['qualifications', 'complexions', 'marital_statuses', 'body_types', 'occupation_types', 'cities', 'qualification_ids', 'city_ids']) {
      final value = prefs[key];
      if (value is List && value.isNotEmpty) return true;
    }
    return false;
  }

  Future<bool> _saveDefaultPreferences() async {
    final prefProfileId = searchProfileId ?? ownProfileId ?? profileId;
    if (prefProfileId == null) return false;
    final response = await _repo.savePreferences('$prefProfileId', {'handicap_filter': 'any'}, asMemberId: _discoveryMemberId);
    if (!_ok(response)) return false;
    canDiscover = true;
    return true;
  }

  Future<void> updatePrivacy({bool? showPhoto, bool? showMobile}) async {
    if (showPhoto != null) privacy.showPhoto = showPhoto;
    if (showMobile != null) privacy.showMobile = showMobile;
    notifyListeners();
    if (profileId == null) return;
    await _repo.privacy('$profileId', showPhoto: showPhoto, showMobile: showMobile);
  }

  Future<String?> uploadFile({required String kind, required String path}) async {
    final result = await uploadBiodata(kind: kind, path: path);
    return result['error'] as String?;
  }

  Future<Map<String, dynamic>> uploadBiodata({required String kind, required String path}) async {
    final err = await ensureProfile(candidateMemberId: activeCandidateMemberId);
    if (err != null) return {'error': err, 'fields': <Map<String, dynamic>>[]};
    Map<String, dynamic> response;
    try {
      response = await _repo.uploadMedia(profileId: '$profileId', kind: kind, file: File(path));
    } catch (e) {
      return {'error': _friendlyError(e), 'fields': <Map<String, dynamic>>[]};
    }
    if (!_ok(response)) {
      return {'error': '${response['message'] ?? 'Upload failed'}', 'fields': <Map<String, dynamic>>[]};
    }
    final data = _data(response);
    final mediaId = '${data['media_id'] ?? data['matrimonial_media_id'] ?? ''}';
    final filePath = _clean(data['file_url'] ?? data['file_path']);
    if (kind == 'photo') {
      photoLocalPath = path;
      if (filePath.isNotEmpty) photoUrl = filePath;
    } else {
      biodataLocalPath = path;
      if (filePath.isNotEmpty) biodataFileUrl = filePath;
    }
    notifyListeners();
    if (kind != 'biodata' || mediaId.isEmpty) {
      return {'error': null, 'fields': <Map<String, dynamic>>[]};
    }
    try {
      final extracted = await _repo.extractBiodata('$profileId', mediaId);
      final extractData = _data(extracted);
      final fields = List<Map<String, dynamic>>.from(
        (extractData['fields'] as List? ?? []).map((item) => Map<String, dynamic>.from(item as Map)),
      );
      final importId = '${extractData['import_id'] ?? ''}';
      final keys = fields.map((item) => '${item['field_key']}').where((key) => key.isNotEmpty).toList();
      if (importId.isNotEmpty && keys.isNotEmpty) {
        await _repo.applyExtraction(importId, keys);
      }
      final extractError = '${extractData['error'] ?? ''}'.trim();
      return {
        'error': fields.isNotEmpty || extractError.isEmpty || extractError == 'null' ? null : extractError,
        'fields': fields,
      };
    } catch (e) {
      return {'error': e.toString(), 'fields': <Map<String, dynamic>>[]};
    }
  }

  Map<String, dynamic> sectionPayload(String section, MatrimonialBiodata data) {
    switch (section) {
      case 'personal':
        return {
          'full_name': biodataName,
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

  void _applyFullProfile(Map<String, dynamic> data) {
    final summary = data['profile'] is Map ? Map<String, dynamic>.from(data['profile'] as Map) : data;
    _applyProfileSummary(summary);
    _applyMedia(data);
    final revision = data['draft'] is Map
        ? Map<String, dynamic>.from(data['draft'] as Map)
        : (data['live'] is Map ? Map<String, dynamic>.from(data['live'] as Map) : <String, dynamic>{});
    if (revision.isEmpty || !_revisionHasContent(revision)) {
      biodata = null;
      return;
    }
    biodata = _biodataFromRevision(revision, summary);
    if (biodata != null) {
      if (photoUrl.isNotEmpty) {
        biodata!.photoPath = photoUrl;
        biodata!.photoPaths = [photoUrl];
      }
    }
  }

  void _applyMedia(Map<String, dynamic> data) {
    final hasMedia = data.containsKey('media') || data.containsKey('photo') || data.containsKey('biodata_file');
    if (!hasMedia) return;
    final media = data['media'] is Map ? Map<String, dynamic>.from(data['media'] as Map) : data;
    final photo = media['photo'] is Map
        ? Map<String, dynamic>.from(media['photo'] as Map)
        : (data['photo'] is Map ? Map<String, dynamic>.from(data['photo'] as Map) : <String, dynamic>{});
    final biodataFile = media['biodata'] is Map
        ? Map<String, dynamic>.from(media['biodata'] as Map)
        : (data['biodata_file'] is Map ? Map<String, dynamic>.from(data['biodata_file'] as Map) : <String, dynamic>{});
    photoUrl = _clean(photo['file_url'] ?? photo['file_path']);
    biodataFileUrl = _clean(biodataFile['file_url'] ?? biodataFile['file_path']);
    if (photoUrl.isEmpty) photoLocalPath = '';
    if (biodataFileUrl.isEmpty) biodataLocalPath = '';
  }

  void _clearMedia() {
    photoUrl = '';
    biodataFileUrl = '';
    photoLocalPath = '';
    biodataLocalPath = '';
  }

  bool _revisionHasContent(Map<String, dynamic> revision) {
    return _clean(revision['dob']).isNotEmpty ||
        _clean(revision['about']).isNotEmpty ||
        _clean(revision['father_name']).isNotEmpty ||
        _clean(revision['birth_place']).isNotEmpty ||
        _clean(revision['full_name']).isNotEmpty ||
        _clean(revision['occupation_type_id']).isNotEmpty ||
        _clean(revision['height_feet']).isNotEmpty ||
        (revision['education'] is List && (revision['education'] as List).isNotEmpty);
  }

  MatrimonialBiodata _biodataFromRevision(Map<String, dynamic> revision, Map<String, dynamic> summary) {
    final education = revision['education'] is List ? List<Map<String, dynamic>>.from(
      (revision['education'] as List).map((item) => Map<String, dynamic>.from(item as Map)),
    ) : <Map<String, dynamic>>[];
    Map<String, dynamic> edu(int level) {
      for (final row in education) {
        if ('${row['education_level_id']}' == '$level') return row;
      }
      return {};
    }
    final relatives = revision['relatives'] is List ? List<Map<String, dynamic>>.from(
      (revision['relatives'] as List).map((item) => Map<String, dynamic>.from(item as Map)),
    ) : <Map<String, dynamic>>[];
    List<BiodataRelative> group(int groupId) {
      return relatives.where((row) => '${row['relative_group_id']}' == '$groupId').map((row) {
        return BiodataRelative(
          relation: lookupLabel('relative_relations', row['relative_relation_id']),
          name: _clean(row['name']),
          location: _clean(row['location']),
          mobile: _clean(row['mobile']),
          occupation: _clean(row['occupation']),
          spouseName: _clean(row['spouse_name']),
          spouseLocation: _clean(row['spouse_location']),
          spouseMobile: _clean(row['spouse_mobile']),
        );
      }).toList();
    }
    final references = revision['references'] is List
        ? (revision['references'] as List).map((item) {
            final row = Map<String, dynamic>.from(item as Map);
            return BiodataReference(
              name: _clean(row['name']),
              mobile: _clean(row['mobile']),
              email: _clean(row['email']),
              relationship: _clean(row['relationship']),
            );
          }).toList()
        : <BiodataReference>[];
    final siblings = group(1);
    final paternal = group(2);
    final maternal = group(3);
    final dobText = _clean(revision['dob']);
    final birth = _splitBirthTime(_clean(revision['birth_time']));
    final feet = _clean(revision['height_feet']);
    final inches = _clean(revision['height_inches']);
    final grad = edu(1);
    final addGrad = edu(2);
    final masters = edu(3);
    final addMasters = edu(4);
    final phd = edu(5);
    final professional = edu(6);
    return MatrimonialBiodata(
      gender: '${summary['profile_type']}' == 'bride' || '${revision['gender_id']}' == '2' ? 'Female' : 'Male',
      dob: dobText.isEmpty ? null : DateTime.tryParse(dobText),
      heightFeet: feet.isEmpty ? '' : '$feet ft',
      heightInches: inches.isEmpty ? '' : '$inches inch',
      height: [if (feet.isNotEmpty) '$feet ft', if (inches.isNotEmpty) '$inches inch'].join(' '),
      maritalStatus: _maritalLabel(_clean(revision['marital_status_id'])),
      birthHour: birth[0],
      birthMinute: birth[1],
      birthPeriod: birth[2],
      bodyType: lookupLabel('body_types', revision['body_type_id']),
      handicap: lookupLabel('handicaps', revision['handicap_id']),
      birthPlace: _clean(revision['birth_place']),
      complexion: lookupLabel('complexions', revision['complexion_id']),
      facebook: _clean(revision['facebook_url']),
      instagram: _clean(revision['instagram_url']),
      linkedin: _clean(revision['linkedin_url']),
      about: _clean(revision['about']),
      fatherName: _clean(revision['father_name']),
      fatherOccupation: _clean(revision['father_occupation']),
      motherName: _clean(revision['mother_name']),
      motherOccupation: _clean(revision['mother_occupation']),
      familyType: lookupLabel('family_structures', revision['family_structure_id']),
      familyDetails: FamilyDetails(
        nativePlace: _clean(revision['native_place']),
        structure: lookupLabel('family_structures', revision['family_structure_id']),
        daddyName: _clean(revision['daddy_name']),
        fatherName: _clean(revision['father_name']),
        fatherOccupation: _clean(revision['father_occupation']),
        motherName: _clean(revision['mother_name']),
        motherOccupation: _clean(revision['mother_occupation']),
      ),
      siblings: siblings,
      paternalRelatives: paternal,
      maternalRelatives: maternal,
      nanihalDetails: NanihalDetails(
        maternalSurname: _clean(revision['maternal_surname']),
        nativePlace: _clean(revision['nanihal_native_place']),
        nanajiName: _clean(revision['nanaji_name']),
        nanijiName: _clean(revision['naniji_name']),
      ),
      references: references,
      brothers: siblings.where((item) => item.relation.toLowerCase().contains('brother')).map((item) => item.name).join(', '),
      sisters: siblings.where((item) => item.relation.toLowerCase().contains('sister')).map((item) => item.name).join(', '),
      graduation: _clean(grad['qualification_label']),
      graduationCollege: _clean(grad['college_name']),
      additionalGraduation: _clean(addGrad['qualification_label']),
      additionalGraduationCollege: _clean(addGrad['college_name']),
      masters: _clean(masters['qualification_label']),
      mastersCollege: _clean(masters['college_name']),
      additionalMasters: _clean(addMasters['qualification_label']),
      additionalMastersCollege: _clean(addMasters['college_name']),
      phd: _clean(phd['qualification_label']),
      phdCollege: _clean(phd['college_name']),
      professionalCourse: _clean(professional['qualification_label']),
      professionalCollege: _clean(professional['college_name']),
      occupation: lookupLabel('occupation_types', revision['occupation_type_id']),
      company: _clean(revision['company_name']),
      natureOfBusiness: _clean(revision['nature_of_business']),
      income: _clean(revision['income']),
      workCity: _clean(revision['work_city']),
      residenceAddress: _clean(revision['address_line1']),
      residencePincode: _clean(revision['pincode']),
      education: [
        _clean(grad['qualification_label']),
        _clean(masters['qualification_label']),
      ].where((item) => item.isNotEmpty).join(', '),
    );
  }

  String lookupLabel(String key, dynamic id) {
    if (id == null || '$id'.trim().isEmpty || '$id' == 'null') return '';
    final rows = lookups[key];
    if (rows is! List) return '';
    for (final row in rows) {
      if (row is Map && '${row['id']}' == '$id') return _clean(row['label']);
    }
    return '';
  }

  String _maritalLabel(String id) {
    switch (id) {
      case '1':
        return 'Married';
      case '2':
        return 'Single';
      case '3':
        return 'Widowed';
      case '4':
        return 'Divorced';
      default:
        return '';
    }
  }

  List<String> _splitBirthTime(String value) {
    if (value.isEmpty) return ['', '', ''];
    final parts = value.split(':');
    final hour24 = int.tryParse(parts.first) ?? 0;
    final minute = parts.length > 1 ? parts[1].padLeft(2, '0') : '00';
    final period = hour24 >= 12 ? 'PM' : 'AM';
    var hour12 = hour24 % 12;
    if (hour12 == 0) hour12 = 12;
    return ['$hour12', minute, period];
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

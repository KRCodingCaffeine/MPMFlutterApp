import 'package:flutter/foundation.dart';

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
    required this.name,
    required this.age,
    required this.gender,
    required this.education,
    required this.occupation,
    required this.city,
    required this.zone,
    required this.height,
    required this.about,
  });

  final String name;
  final int age;
  final String gender;
  final String education;
  final String occupation;
  final String city;
  final String zone;
  final String height;
  final String about;
}

class MatrimonialPrivacy {
  bool showPhoto = true;
  bool showMobile = false;
  bool membersOnly = true;
}

class MatrimonialStore extends ChangeNotifier {
  MatrimonialStore._();

  static final MatrimonialStore instance = MatrimonialStore._();

  BiodataStatus status = BiodataStatus.notCreated;
  MatrimonialBiodata? biodata;
  final List<MatrimonialProfile> sentInterests = [];
  final List<MatrimonialProfile> receivedInterests = [
    const MatrimonialProfile(
      name: 'Rahul Maheshwari',
      age: 29,
      gender: 'Male',
      education: 'Graduate',
      occupation: 'Business',
      city: 'Mumbai',
      zone: 'Ghatkopar',
      height: "5'8\"",
      about: 'Family is looking for a match within the mandal.',
    ),
  ];
  final List<MatrimonialProfile> shortlisted = [];
  final MatrimonialPrivacy privacy = MatrimonialPrivacy();

  static const List<MatrimonialProfile> profiles = [
    MatrimonialProfile(
      name: 'Ananya Maheshwari',
      age: 26,
      gender: 'Female',
      education: 'Post graduate',
      occupation: 'Chartered accountant',
      city: 'Mumbai',
      zone: 'Andheri',
      height: "5'4\"",
      about: 'Looking for a kind, family-oriented match from the mandal.',
    ),
    MatrimonialProfile(
      name: 'Karan Rathi',
      age: 30,
      gender: 'Male',
      education: 'Post graduate',
      occupation: 'Software engineer',
      city: 'Mumbai',
      zone: 'Borivali',
      height: "5'10\"",
      about: 'Settled in Mumbai. Family is joint and based in Borivali.',
    ),
    MatrimonialProfile(
      name: 'Neha Somani',
      age: 25,
      gender: 'Female',
      education: 'Graduate',
      occupation: 'Teacher',
      city: 'Mumbai',
      zone: 'Dadar',
      height: "5'3\"",
      about: 'Enjoys teaching and community events. Open to a working partner.',
    ),
    MatrimonialProfile(
      name: 'Vikas Lohia',
      age: 32,
      gender: 'Male',
      education: 'Graduate',
      occupation: 'Business',
      city: 'Thane',
      zone: 'Thane',
      height: "5'9\"",
      about: 'Runs a family business. Looking for a match in Mumbai or Thane.',
    ),
    MatrimonialProfile(
      name: 'Pooja Heda',
      age: 28,
      gender: 'Female',
      education: 'Post graduate',
      occupation: 'Doctor',
      city: 'Mumbai',
      zone: 'Vile Parle',
      height: "5'5\"",
      about: 'Practising doctor. Prefers a well-settled, respectful family.',
    ),
    MatrimonialProfile(
      name: 'Amit Kabra',
      age: 27,
      gender: 'Male',
      education: 'Graduate',
      occupation: 'Banker',
      city: 'Mumbai',
      zone: 'Malad',
      height: "5'7\"",
      about: 'Working with a private bank. Family is nuclear.',
    ),
  ];

  String get statusLabel {
    switch (status) {
      case BiodataStatus.notCreated:
        return 'Not created';
      case BiodataStatus.draft:
        return 'Draft';
      case BiodataStatus.live:
        return 'Live';
    }
  }

  void saveBiodata(MatrimonialBiodata data, {required bool publish}) {
    biodata = data;
    status = publish ? BiodataStatus.live : BiodataStatus.draft;
    notifyListeners();
  }

  void publish() {
    if (biodata == null) return;
    status = BiodataStatus.live;
    notifyListeners();
  }

  bool isShortlisted(MatrimonialProfile profile) {
    return shortlisted.any((item) => item.name == profile.name);
  }

  bool interestSent(MatrimonialProfile profile) {
    return sentInterests.any((item) => item.name == profile.name);
  }

  void toggleShortlist(MatrimonialProfile profile) {
    if (isShortlisted(profile)) {
      shortlisted.removeWhere((item) => item.name == profile.name);
    } else {
      shortlisted.insert(0, profile);
    }
    notifyListeners();
  }

  void sendInterest(MatrimonialProfile profile) {
    if (interestSent(profile)) return;
    sentInterests.insert(0, profile);
    notifyListeners();
  }

  void updatePrivacy() => notifyListeners();
}

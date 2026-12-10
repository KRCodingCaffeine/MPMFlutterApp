import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:mpm/view/Matrimonial/matrimonial_store.dart';
import 'package:mpm/view/Matrimonial/matrimonial_theme.dart';
import 'package:mpm/view_model/controller/updateprofile/UdateProfileController.dart';

class CreateBiodataView extends StatefulWidget {
  const CreateBiodataView({super.key, this.existing});

  final MatrimonialBiodata? existing;

  @override
  State<CreateBiodataView> createState() => _CreateBiodataViewState();
}

class _CreateBiodataViewState extends State<CreateBiodataView> {
  static const _headerYellow = Color(0xFFF5C400);
  static const _continueGreen = Color(0xFF1B8A4A);
  static const _uploadGreen = Color(0xFF2E9B4F);
  static const _deleteRed = Color(0xFFE53935);
  static const _requiredRed = Color(0xFFD32F2F);
  static const _fieldBorder = Color(0xFFD0D5DD);
  static const _maxPhotoBytes = 5 * 1024 * 1024;

  static const _steps = ['Personal', 'Family', 'Edu & work', 'Preferences'];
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
  static const _heights = [
    "4'8\"",
    "5'0\"",
    "5'2\"",
    "5'4\"",
    "5'6\"",
    "5'8\"",
    "5'10\"",
    "6'0\"",
    "6'2\"",
  ];
  static const _ages = ['21', '23', '25', '27', '28', '30', '32', '35', '38', '40', '45'];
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

  final _picker = ImagePicker();
  int _step = 0;
  final List<String?> _photos = [null, null, null];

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

  final _fatherName = TextEditingController();
  final _fatherOcc = TextEditingController();
  final _motherName = TextEditingController();
  final _motherOcc = TextEditingController();
  final _brothers = TextEditingController();
  final _sisters = TextEditingController();
  String _familyType = '';
  final _aboutFamily = TextEditingController();

  String _education = '';
  final _occupation = TextEditingController();
  final _company = TextEditingController();
  String _income = '';
  final _workCity = TextEditingController();

  String _prefAgeFrom = '';
  String _prefAgeTo = '';
  String _prefHeight = '';
  String _prefEducation = '';
  String _prefOccupation = '';
  String _prefLocation = '';
  String _prefMarital = '';

  String get _sectionTitle {
    switch (_step) {
      case 0:
        return 'Personal Details';
      case 1:
        return 'Family';
      case 2:
        return 'Education & Work';
      default:
        return 'Partner Preferences';
    }
  }

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _apply(existing);
    } else {
      _prefillFromProfile();
    }
  }

  void _apply(MatrimonialBiodata data) {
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
    for (var index = 0; index < _photos.length; index++) {
      _photos[index] = index < paths.length ? paths[index] : null;
    }
    _fatherName.text = data.fatherName;
    _fatherOcc.text = data.fatherOccupation;
    _motherName.text = data.motherName;
    _motherOcc.text = data.motherOccupation;
    _brothers.text = data.brothers;
    _sisters.text = data.sisters;
    _familyType = data.familyType;
    _aboutFamily.text = data.aboutFamily;
    _education = data.education;
    _occupation.text = data.occupation;
    _company.text = data.company;
    _income = data.income;
    _workCity.text = data.workCity;
    _prefAgeFrom = data.prefAgeFrom;
    _prefAgeTo = data.prefAgeTo;
    _prefHeight = data.prefHeight;
    _prefEducation = data.prefEducation;
    _prefOccupation = data.prefOccupation;
    _prefLocation = data.prefLocation;
    _prefMarital = data.prefMarital;
  }

  void _prefillFromProfile() {
    if (!Get.isRegistered<UdateProfileController>()) return;
    final profile = Get.find<UdateProfileController>();
    final dob = profile.dob.value.trim();
    if (dob.isEmpty || dob == 'null') return;
    _dob = DateTime.tryParse(dob) ?? _parseDob(dob);
    final occupation = profile.occupationController.value.text.trim();
    if (occupation.isNotEmpty && occupation != 'null') {
      _occupation.text = occupation;
    }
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
    _fatherName.dispose();
    _fatherOcc.dispose();
    _motherName.dispose();
    _motherOcc.dispose();
    _brothers.dispose();
    _sisters.dispose();
    _aboutFamily.dispose();
    _occupation.dispose();
    _company.dispose();
    _workCity.dispose();
    super.dispose();
  }

  MatrimonialBiodata _collect() {
    final photos = _photos.whereType<String>().toList();
    final height = [_heightFeet, _heightInches].where((part) => part.isNotEmpty).join(' ');
    return MatrimonialBiodata(
      photoPath: photos.isEmpty ? null : photos.first,
      photoPaths: photos,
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
      fatherName: _fatherName.text.trim(),
      fatherOccupation: _fatherOcc.text.trim(),
      motherName: _motherName.text.trim(),
      motherOccupation: _motherOcc.text.trim(),
      brothers: _brothers.text.trim(),
      sisters: _sisters.text.trim(),
      familyType: _familyType,
      aboutFamily: _aboutFamily.text.trim(),
      education: _education,
      occupation: _occupation.text.trim(),
      company: _company.text.trim(),
      income: _income,
      workCity: _workCity.text.trim(),
      prefAgeFrom: _prefAgeFrom,
      prefAgeTo: _prefAgeTo,
      prefHeight: _prefHeight,
      prefEducation: _prefEducation,
      prefOccupation: _prefOccupation,
      prefLocation: _prefLocation,
      prefMarital: _prefMarital,
    );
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
    if (_photos.every((path) => path == null)) return 'Add at least one photo';
    if (_about.text.trim().isEmpty) return 'Tell us a little about yourself';
    return null;
  }

  void _save({required bool advance}) {
    if (_step == 0 && !_validatePersonal()) return;
    final messenger = ScaffoldMessenger.of(context);
    MatrimonialStore.instance.saveBiodata(_collect(), publish: false);
    if (!advance) {
      messenger.showSnackBar(const SnackBar(content: Text('Saved')));
      return;
    }
    if (_step < _steps.length - 1) {
      setState(() => _step++);
      return;
    }
    Navigator.pop(context);
    messenger.showSnackBar(const SnackBar(content: Text('Biodata saved as draft')));
  }

  void _back() {
    if (_step == 0) {
      Navigator.pop(context);
      return;
    }
    setState(() => _step--);
  }

  Future<void> _pickPhoto(int index, ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 70);
    if (picked == null || !mounted) return;
    final size = await File(picked.path).length();
    if (!mounted) return;
    if (size > _maxPhotoBytes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo must be 5MB or smaller')),
      );
      return;
    }
    setState(() => _photos[index] = picked.path);
  }

  void _showPhotoSheet(int index) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt, color: _uploadGreen),
                title: const Text('Take a picture'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickPhoto(index, ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.image, color: _uploadGreen),
                title: const Text('Choose from gallery'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickPhoto(index, ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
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
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: MatrimonialScaffold(
        title: 'Create biodata',
        onBack: _back,
        body: ListView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
          children: [
            _progress(),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [
                  BoxShadow(color: Color(0x14000000), blurRadius: 10, offset: Offset(0, 2)),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    color: _headerYellow,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Text(
                      _sectionTitle,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ...switch (_step) {
                          0 => _personalStep(),
                          1 => _familyStep(),
                          2 => _workStep(),
                          _ => _preferenceStep(),
                        },
                        const SizedBox(height: 8),
                        _actions(),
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

  Widget _progress() {
    return Row(
      children: [
        for (var index = 0; index < _steps.length; index++) ...[
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: index <= _step ? MatrimonialColors.primary : MatrimonialColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _steps[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: index == _step ? FontWeight.w700 : FontWeight.w500,
                    color: index <= _step ? MatrimonialColors.primaryText : MatrimonialColors.muted,
                  ),
                ),
              ],
            ),
          ),
          if (index < _steps.length - 1) const SizedBox(width: 8),
        ],
      ],
    );
  }

  Widget _actions() {
    final last = _step == _steps.length - 1;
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

  List<Widget> _personalStep() {
    return [
      _dateField(),
      _label('Height', required: true),
      Row(
        children: [
          Expanded(child: _boxDropdown(id: 'feet', value: _heightFeet, items: _feet, onChanged: (value) => setState(() => _heightFeet = value))),
          const SizedBox(width: 10),
          Expanded(child: _boxDropdown(id: 'inches', value: _heightInches, items: _inches, onChanged: (value) => setState(() => _heightInches = value))),
        ],
      ),
      const SizedBox(height: 14),
      _dropdown('Marital Status', _marital, const ['Single', 'Married', 'Divorced', 'Widowed', 'Awaiting divorce'], (value) => setState(() => _marital = value)),
      _birthTimeField(),
      _dropdown('Body Type', _bodyType, const ['Slim', 'Average', 'Athletic', 'Heavy'], (value) => setState(() => _bodyType = value)),
      _dropdown('Type Of Handicap', _handicap, const ['None', 'Physical', 'Visual', 'Hearing', 'Speech', 'Other'], (value) => setState(() => _handicap = value), required: false),
      _textField(label: 'Birth Place', controller: _birthPlace, required: true, capitalization: TextCapitalization.characters),
      _dropdown('Birth Place State', _birthState, _states, (value) => setState(() => _birthState = value)),
      _dropdown('Complexion', _complexion, const ['Very Fair', 'Fair', 'Wheatish', 'Wheatish Brown', 'Dark'], (value) => setState(() => _complexion = value)),
      const Text(
        'Photo * (Max File Size: 5MB)',
        style: TextStyle(color: _requiredRed, fontSize: 13, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 8),
      for (var index = 0; index < _photos.length; index++) _photoRow(index),
      const SizedBox(height: 6),
      const Text('Social Media Profiles', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      const SizedBox(height: 10),
      _socialField(
        controller: _facebook,
        hint: 'https://www.facebook.com/profile',
        icon: const Icon(Icons.facebook, color: Color(0xFF1877F2), size: 20),
      ),
      _socialField(
        controller: _instagram,
        hint: 'https://www.instagram.com/profile',
        icon: const Icon(Icons.camera_alt_outlined, color: Color(0xFFE1306C), size: 20),
      ),
      _socialField(
        controller: _linkedin,
        hint: 'https://www.linkedin.com/profile',
        icon: const Icon(Icons.work_outline, color: Color(0xFF0A66C2), size: 20),
      ),
      _textField(
        label: 'Tell us a little about yourself - Hobbies, Interests, Awards, Achievements etc',
        controller: _about,
        required: true,
        minLines: 4,
        maxLines: 6,
      ),
    ];
  }

  List<Widget> _familyStep() {
    return [
      _textField(label: "Father's name", controller: _fatherName),
      _textField(label: "Father's occupation", controller: _fatherOcc),
      _textField(label: "Mother's name", controller: _motherName),
      _textField(label: "Mother's occupation", controller: _motherOcc),
      _textField(label: 'Brothers', controller: _brothers, keyboard: TextInputType.number),
      _textField(label: 'Sisters', controller: _sisters, keyboard: TextInputType.number),
      _dropdown('Family type', _familyType, const ['Nuclear', 'Joint'], (value) => setState(() => _familyType = value), required: false),
      _textField(label: 'About family', controller: _aboutFamily, minLines: 3, maxLines: 5),
    ];
  }

  List<Widget> _workStep() {
    return [
      _dropdown('Education', _education, const ['High school', 'Diploma', 'Graduate', 'Post graduate', 'Doctorate', 'Other'], (value) => setState(() => _education = value), required: false),
      _textField(label: 'Occupation', controller: _occupation),
      _textField(label: 'Company / business', controller: _company),
      _dropdown('Annual income', _income, const ['Below 5 Lakh', '5-10 Lakh', '10-20 Lakh', '20-50 Lakh', 'Above 50 Lakh', 'Prefer not to say'], (value) => setState(() => _income = value), required: false),
      _textField(label: 'Work location', controller: _workCity),
    ];
  }

  List<Widget> _preferenceStep() {
    return [
      _dropdown('Age from', _prefAgeFrom, _ages, (value) => setState(() => _prefAgeFrom = value), required: false),
      _dropdown('Age to', _prefAgeTo, _ages, (value) => setState(() => _prefAgeTo = value), required: false),
      _dropdown('Preferred height', _prefHeight, ['Any', ..._heights], (value) => setState(() => _prefHeight = value), required: false),
      _dropdown('Preferred education', _prefEducation, const ['Any', 'Graduate', 'Post graduate', 'Doctorate'], (value) => setState(() => _prefEducation = value), required: false),
      _dropdown('Preferred occupation', _prefOccupation, const ['Any', 'Working', 'Business', 'Not working'], (value) => setState(() => _prefOccupation = value), required: false),
      _dropdown('Preferred location', _prefLocation, const ['Anywhere', 'Same city', 'Mumbai', 'Thane'], (value) => setState(() => _prefLocation = value), required: false),
      _dropdown('Preferred marital status', _prefMarital, const ['Single', 'Any'], (value) => setState(() => _prefMarital = value), required: false),
    ];
  }

  Widget _dateField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('Date Of Birth', required: true),
          InkWell(
            onTap: _pickDob,
            borderRadius: BorderRadius.circular(4),
            child: InputDecorator(
              decoration: _inputDecoration(suffix: const Icon(Icons.calendar_today_outlined, size: 18, color: Color(0xFF6B7280))),
              child: Text(
                _dob == null ? 'dd/mm/yyyy' : DateFormat('dd/MM/yyyy').format(_dob!),
                style: TextStyle(color: _dob == null ? MatrimonialColors.muted : MatrimonialColors.text, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _birthTimeField() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text.rich(
            TextSpan(
              text: 'Birth Time ',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF374151)),
              children: [
                TextSpan(text: '(12 Hours Format)', style: TextStyle(color: _requiredRed, fontSize: 12)),
                TextSpan(text: ' *', style: TextStyle(color: _requiredRed)),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: _boxDropdown(id: 'hour', value: _birthHour, items: _hours, onChanged: (value) => setState(() => _birthHour = value))),
              const SizedBox(width: 8),
              Expanded(child: _boxDropdown(id: 'minute', value: _birthMinute, items: _minutes, onChanged: (value) => setState(() => _birthMinute = value))),
              const SizedBox(width: 8),
              Expanded(child: _boxDropdown(id: 'period', value: _birthPeriod, items: const ['AM', 'PM'], onChanged: (value) => setState(() => _birthPeriod = value))),
            ],
          ),
        ],
      ),
    );
  }

  Widget _photoRow(int index) {
    final path = _photos[index];
    final name = path == null ? 'No file chosen' : path.split(Platform.pathSeparator).last;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => _showPhotoSheet(index),
              borderRadius: BorderRadius.circular(4),
              child: Container(
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: _fieldBorder),
                ),
                child: Row(
                  children: [
                    const Text('Choose File', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: MatrimonialColors.muted, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (path != null && File(path).existsSync()) ...[
            const SizedBox(width: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.file(File(path), width: 36, height: 36, fit: BoxFit.cover),
            ),
          ],
          const SizedBox(width: 8),
          _iconButton(color: _uploadGreen, icon: Icons.upload, onTap: () => _showPhotoSheet(index)),
          const SizedBox(width: 6),
          _iconButton(
            color: _deleteRed,
            icon: Icons.delete_outline,
            onTap: () => setState(() => _photos[index] = null),
          ),
        ],
      ),
    );
  }

  Widget _iconButton({required Color color, required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: SizedBox(width: 36, height: 36, child: Icon(icon, color: Colors.white, size: 18)),
      ),
    );
  }

  Widget _socialField({
    required TextEditingController controller,
    required String hint,
    required Widget icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.url,
        decoration: _inputDecoration(prefix: icon, hint: hint),
      ),
    );
  }

  Widget _textField({
    required String label,
    required TextEditingController controller,
    bool required = false,
    int minLines = 1,
    int maxLines = 1,
    TextInputType? keyboard,
    TextCapitalization capitalization = TextCapitalization.none,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(label, required: required),
          TextField(
            controller: controller,
            minLines: minLines,
            maxLines: maxLines,
            keyboardType: keyboard,
            textCapitalization: capitalization,
            decoration: _inputDecoration(),
          ),
        ],
      ),
    );
  }

  Widget _dropdown(String label, String value, List<String> items, ValueChanged<String> onChanged, {bool required = true}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label(label, required: required),
          _boxDropdown(id: label, value: value, items: items, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _boxDropdown({
    required String id,
    required String value,
    required List<String> items,
    required ValueChanged<String> onChanged,
  }) {
    final current = items.contains(value) ? value : null;
    return DropdownButtonFormField<String>(
      key: ValueKey(id),
      initialValue: current,
      isExpanded: true,
      decoration: _inputDecoration(),
      icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF6B7280)),
      items: [
        for (final item in items)
          DropdownMenuItem(
            value: item,
            child: Text(item, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14)),
          ),
      ],
      onChanged: (selected) {
        if (selected != null) onChanged(selected);
      },
    );
  }

  Widget _label(String text, {bool required = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text.rich(
        TextSpan(
          text: text,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Color(0xFF374151)),
          children: [
            if (required) const TextSpan(text: ' *', style: TextStyle(color: _requiredRed)),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({Widget? suffix, Widget? prefix, String? hint}) {
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
      prefixIcon: prefix,
      suffixIcon: suffix,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: _outline(),
      enabledBorder: _outline(),
      focusedBorder: _outline(color: MatrimonialColors.primary),
    );
  }

  OutlineInputBorder _outline({Color color = _fieldBorder}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: BorderSide(color: color),
    );
  }
}

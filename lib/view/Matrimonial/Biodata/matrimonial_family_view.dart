import 'package:flutter/material.dart';
import 'package:mpm/view/Matrimonial/Biodata/biodata_fields.dart';
import 'package:mpm/view/Matrimonial/Biodata/matrimonial_occupation_view.dart';
import 'package:mpm/view/Matrimonial/matrimonial_store.dart';

class MatrimonialFamilyView extends StatefulWidget {
  const MatrimonialFamilyView({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  final FamilyDetails initial;
  final ValueChanged<FamilyDetails> onChanged;

  @override
  State<MatrimonialFamilyView> createState() => _MatrimonialFamilyViewState();
}

class _MatrimonialFamilyViewState extends State<MatrimonialFamilyView> {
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
  static const _structures = ['Joint', 'Nuclear'];

  late final TextEditingController _nativePlace;
  late String _nativeState;
  late String _structure;
  late final TextEditingController _daddyName;
  late final TextEditingController _daddyOccupation;
  late final TextEditingController _daddyMobile;
  late final TextEditingController _daddyAddress;
  late final TextEditingController _daddyCity;
  late final TextEditingController _fatherName;
  late final TextEditingController _fatherMobile;
  late final TextEditingController _fatherAddress;
  late final TextEditingController _fatherCity;
  late String _fatherOccupation;
  late final TextEditingController _fatherCompany;
  late final TextEditingController _fatherNature;
  late final TextEditingController _fatherLocation;
  late final TextEditingController _motherName;
  late final TextEditingController _motherOccupation;
  late final TextEditingController _motherMobile;
  final List<TextEditingController> _controllers = [];
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    final data = widget.initial;
    _nativePlace = _controller(data.nativePlace);
    _nativeState = data.nativeState;
    _structure = data.structure;
    _daddyName = _controller(data.daddyName);
    _daddyOccupation = _controller(data.daddyOccupation);
    _daddyMobile = _controller(data.daddyMobile);
    _daddyAddress = _controller(data.daddyAddress);
    _daddyCity = _controller(data.daddyCity);
    _fatherName = _controller(data.fatherName);
    _fatherMobile = _controller(data.fatherMobile);
    _fatherAddress = _controller(data.fatherAddress);
    _fatherCity = _controller(data.fatherCity);
    _fatherOccupation = data.fatherOccupation;
    _fatherCompany = _controller(data.fatherCompany);
    _fatherNature = _controller(data.fatherNature);
    _fatherLocation = _controller(data.fatherLocation);
    _motherName = _controller(data.motherName);
    _motherOccupation = _controller(data.motherOccupation);
    _motherMobile = _controller(data.motherMobile);
  }

  TextEditingController _controller(String value) {
    final controller = TextEditingController(text: value)..addListener(_emit);
    _controllers.add(controller);
    return controller;
  }

  void _emit() {
    if (_closed) return;
    widget.onChanged(
      FamilyDetails(
        nativePlace: _nativePlace.text.trim(),
        nativeState: _nativeState,
        structure: _structure,
        daddyName: _daddyName.text.trim(),
        daddyOccupation: _daddyOccupation.text.trim(),
        daddyMobile: _daddyMobile.text.trim(),
        daddyAddress: _daddyAddress.text.trim(),
        daddyCity: _daddyCity.text.trim(),
        fatherName: _fatherName.text.trim(),
        fatherMobile: _fatherMobile.text.trim(),
        fatherAddress: _fatherAddress.text.trim(),
        fatherCity: _fatherCity.text.trim(),
        fatherOccupation: _fatherOccupation,
        fatherCompany: _fatherCompany.text.trim(),
        fatherNature: _fatherNature.text.trim(),
        fatherLocation: _fatherLocation.text.trim(),
        motherName: _motherName.text.trim(),
        motherOccupation: _motherOccupation.text.trim(),
        motherMobile: _motherMobile.text.trim(),
      ),
    );
  }

  @override
  void dispose() {
    _closed = true;
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _gap(BiodataFields.textField(labelText: 'Native Place', controller: _nativePlace)),
        _gap(BiodataFields.dropdown(
          id: 'native-state',
          labelText: 'Native Place State',
          value: _nativeState,
          items: _states,
          hint: 'SELECT STATE',
          required: true,
          onChanged: (value) => setState(() {
            _nativeState = value;
            _emit();
          }),
        )),
        _gap(BiodataFields.dropdown(
          id: 'family-structure',
          labelText: 'Your Family Structure',
          value: _structure,
          items: _structures,
          hint: 'Select Family Structure',
          required: true,
          onChanged: (value) => setState(() {
            _structure = value;
            _emit();
          }),
        )),
        BiodataFields.groupDivider(),
        _gap(BiodataFields.textField(labelText: "Daddy's Name (For Male only)", controller: _daddyName, required: true)),
        _gap(BiodataFields.textField(labelText: "Daddy's Occupation", controller: _daddyOccupation)),
        _gap(BiodataFields.phoneField(labelText: "Daddy's Mobile", controller: _daddyMobile)),
        _gap(BiodataFields.textField(labelText: "Daddy's Address", controller: _daddyAddress)),
        _gap(BiodataFields.textField(labelText: "Daddy's City", controller: _daddyCity)),
        BiodataFields.groupDivider(),
        _gap(BiodataFields.textField(labelText: "Father's Name (For Male only)", controller: _fatherName, required: true)),
        _gap(BiodataFields.phoneField(labelText: "Father's Mobile", controller: _fatherMobile, required: true)),
        _gap(BiodataFields.textField(labelText: "Father's Residence Address", controller: _fatherAddress)),
        _gap(BiodataFields.textField(labelText: "Father's City", controller: _fatherCity)),
        _gap(BiodataFields.dropdown(
          id: 'father-occupation',
          labelText: "Father's Occupation",
          value: _fatherOccupation,
          items: MatrimonialOccupationView.occupations,
          hint: 'SELECT OCCUPATION',
          required: true,
          onChanged: (value) => setState(() {
            _fatherOccupation = value;
            _emit();
          }),
        )),
        _gap(BiodataFields.textField(labelText: 'Company Name', controller: _fatherCompany)),
        _gap(BiodataFields.textField(labelText: 'Nature of Business', controller: _fatherNature)),
        _gap(BiodataFields.textField(labelText: 'Location', controller: _fatherLocation)),
        BiodataFields.groupDivider(),
        _gap(BiodataFields.textField(labelText: "Mother's Name (For Male only)", controller: _motherName, required: true)),
        _gap(BiodataFields.textField(labelText: "Mother's Occupation", controller: _motherOccupation)),
        BiodataFields.phoneField(labelText: "Mother's Mobile", controller: _motherMobile),
      ],
    );
  }

  Widget _gap(Widget child) {
    return Padding(padding: const EdgeInsets.only(bottom: 14), child: child);
  }
}

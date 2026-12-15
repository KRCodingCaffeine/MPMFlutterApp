import 'package:flutter/material.dart';
import 'package:mpm/view/Matrimonial/Biodata/biodata_fields.dart';
import 'package:mpm/view/Matrimonial/matrimonial_store.dart';

class MatrimonialNanihalView extends StatefulWidget {
  const MatrimonialNanihalView({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  final NanihalDetails initial;
  final ValueChanged<NanihalDetails> onChanged;

  @override
  State<MatrimonialNanihalView> createState() => _MatrimonialNanihalViewState();
}

class _MatrimonialNanihalViewState extends State<MatrimonialNanihalView> {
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

  late final TextEditingController _surname;
  late final TextEditingController _nativePlace;
  late String _nativeState;
  late final TextEditingController _nanajiName;
  late final TextEditingController _nanajiOccupation;
  late final TextEditingController _nanajiMobile;
  late final TextEditingController _nanajiAddress;
  late final TextEditingController _nanajiCity;
  late final TextEditingController _nanijiName;
  late final TextEditingController _nanijiOccupation;
  late final TextEditingController _nanijiMobile;
  final List<TextEditingController> _controllers = [];
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    final data = widget.initial;
    _surname = _controller(data.maternalSurname);
    _nativePlace = _controller(data.nativePlace);
    _nativeState = data.nativeState;
    _nanajiName = _controller(data.nanajiName);
    _nanajiOccupation = _controller(data.nanajiOccupation);
    _nanajiMobile = _controller(data.nanajiMobile);
    _nanajiAddress = _controller(data.nanajiAddress);
    _nanajiCity = _controller(data.nanajiCity);
    _nanijiName = _controller(data.nanijiName);
    _nanijiOccupation = _controller(data.nanijiOccupation);
    _nanijiMobile = _controller(data.nanijiMobile);
  }

  TextEditingController _controller(String value) {
    final controller = TextEditingController(text: value)..addListener(_emit);
    _controllers.add(controller);
    return controller;
  }

  void _emit() {
    if (_closed) return;
    widget.onChanged(
      NanihalDetails(
        maternalSurname: _surname.text.trim(),
        nativePlace: _nativePlace.text.trim(),
        nativeState: _nativeState,
        nanajiName: _nanajiName.text.trim(),
        nanajiOccupation: _nanajiOccupation.text.trim(),
        nanajiMobile: _nanajiMobile.text.trim(),
        nanajiAddress: _nanajiAddress.text.trim(),
        nanajiCity: _nanajiCity.text.trim(),
        nanijiName: _nanijiName.text.trim(),
        nanijiOccupation: _nanijiOccupation.text.trim(),
        nanijiMobile: _nanijiMobile.text.trim(),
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
        _gap(BiodataFields.textField(labelText: 'Maternal Surname', controller: _surname, required: true)),
        _gap(BiodataFields.textField(labelText: "Nanihal's Native Place", controller: _nativePlace, required: true)),
        _gap(BiodataFields.dropdown(
          id: 'nanihal-state',
          labelText: "Nanihal's Native State",
          value: _nativeState,
          items: _states,
          hint: 'SELECT STATE',
          required: true,
          onChanged: (value) => setState(() {
            _nativeState = value;
            _emit();
          }),
        )),
        BiodataFields.groupDivider(),
        _gap(BiodataFields.textField(labelText: "Nanaji's Full Name", controller: _nanajiName, required: true)),
        _gap(BiodataFields.textField(labelText: "Nanaji's Occupation", controller: _nanajiOccupation)),
        _gap(BiodataFields.phoneField(labelText: "Nanaji's Mobile", controller: _nanajiMobile)),
        _gap(BiodataFields.textField(labelText: "Nanaji's Address", controller: _nanajiAddress)),
        _gap(BiodataFields.textField(labelText: "Nanaji's City", controller: _nanajiCity)),
        BiodataFields.groupDivider(),
        _gap(BiodataFields.textField(
          labelText: "Naniji's First Name (first name only)",
          controller: _nanijiName,
          required: true,
          labelColor: BiodataFields.requiredRed,
        )),
        _gap(BiodataFields.textField(labelText: "Naniji's Occupation", controller: _nanijiOccupation)),
        BiodataFields.phoneField(labelText: "Naniji's Mobile", controller: _nanijiMobile),
      ],
    );
  }

  Widget _gap(Widget child) {
    return Padding(padding: const EdgeInsets.only(bottom: 14), child: child);
  }
}

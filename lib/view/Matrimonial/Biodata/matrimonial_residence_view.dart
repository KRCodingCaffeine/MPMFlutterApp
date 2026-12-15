import 'package:flutter/material.dart';
import 'package:mpm/view/Matrimonial/Biodata/biodata_fields.dart';

class ResidenceDetails {
  ResidenceDetails({
    this.line1 = '',
    this.line2 = '',
    this.pincode = '',
    this.city = '',
    this.state = '',
  });

  String line1;
  String line2;
  String pincode;
  String city;
  String state;
}

class MatrimonialResidenceView extends StatefulWidget {
  const MatrimonialResidenceView({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  final ResidenceDetails initial;
  final ValueChanged<ResidenceDetails> onChanged;

  @override
  State<MatrimonialResidenceView> createState() => _MatrimonialResidenceViewState();
}

class _MatrimonialResidenceViewState extends State<MatrimonialResidenceView> {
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

  late final TextEditingController _line1;
  late final TextEditingController _line2;
  late final TextEditingController _pincode;
  late final TextEditingController _city;
  late String _state;
  final List<TextEditingController> _controllers = [];
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    final data = widget.initial;
    _line1 = _controller(data.line1);
    _line2 = _controller(data.line2);
    _pincode = _controller(data.pincode);
    _city = _controller(data.city);
    _state = data.state;
  }

  TextEditingController _controller(String value) {
    final controller = TextEditingController(text: value)..addListener(_emit);
    _controllers.add(controller);
    return controller;
  }

  void _emit() {
    if (_closed) return;
    widget.onChanged(
      ResidenceDetails(
        line1: _line1.text.trim(),
        line2: _line2.text.trim(),
        pincode: _pincode.text.trim(),
        city: _city.text.trim(),
        state: _state,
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
        _gap(BiodataFields.textField(
          labelText: 'Residential Address 1',
          controller: _line1,
          required: true,
          hint: 'Address Line1',
        )),
        _gap(BiodataFields.textField(
          labelText: 'Residential Address 2',
          controller: _line2,
          hint: 'Address Line2',
        )),
        _gap(BiodataFields.textField(
          labelText: 'Pincode',
          controller: _pincode,
          required: true,
          hint: 'Pin code',
          keyboard: TextInputType.number,
        )),
        _gap(BiodataFields.textField(
          labelText: 'City',
          controller: _city,
          required: true,
          hint: 'CITY',
        )),
        BiodataFields.dropdown(
          id: 'residence-state',
          labelText: 'State',
          value: _state,
          items: _states,
          hint: 'SELECT STATE',
          required: true,
          onChanged: (value) => setState(() {
            _state = value;
            _emit();
          }),
        ),
      ],
    );
  }

  Widget _gap(Widget child) {
    return Padding(padding: const EdgeInsets.only(bottom: 14), child: child);
  }
}

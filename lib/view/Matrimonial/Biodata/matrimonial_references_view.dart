import 'package:flutter/material.dart';
import 'package:mpm/view/Matrimonial/Biodata/biodata_fields.dart';
import 'package:mpm/view/Matrimonial/matrimonial_store.dart';

class MatrimonialReferencesView extends StatefulWidget {
  const MatrimonialReferencesView({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  final List<BiodataReference> initial;
  final ValueChanged<List<BiodataReference>> onChanged;

  @override
  State<MatrimonialReferencesView> createState() => _MatrimonialReferencesViewState();
}

class _ReferenceEditors {
  _ReferenceEditors(BiodataReference data)
      : name = TextEditingController(text: data.name),
        mobile = TextEditingController(text: data.mobile),
        email = TextEditingController(text: data.email),
        relationship = TextEditingController(text: data.relationship);

  final TextEditingController name;
  final TextEditingController mobile;
  final TextEditingController email;
  final TextEditingController relationship;

  BiodataReference toReference() {
    return BiodataReference(
      name: name.text.trim(),
      mobile: mobile.text.trim(),
      email: email.text.trim(),
      relationship: relationship.text.trim(),
    );
  }

  void dispose() {
    name.dispose();
    mobile.dispose();
    email.dispose();
    relationship.dispose();
  }
}

class _MatrimonialReferencesViewState extends State<MatrimonialReferencesView> {
  late final List<_ReferenceEditors> _people;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    final source = List<BiodataReference>.from(widget.initial);
    while (source.length < 4) {
      source.add(BiodataReference());
    }
    _people = source.take(4).map(_ReferenceEditors.new).toList();
    for (final person in _people) {
      for (final controller in [person.name, person.mobile, person.email, person.relationship]) {
        controller.addListener(_emit);
      }
    }
  }

  void _emit() {
    if (_closed) return;
    widget.onChanged(_people.map((person) => person.toReference()).toList());
  }

  @override
  void dispose() {
    _closed = true;
    for (final person in _people) {
      person.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < _people.length; index++) ...[
          if (index > 0) BiodataFields.groupDivider(),
          Text('Reference ${index + 1}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          const SizedBox(height: 10),
          _gap(BiodataFields.textField(
            labelText: 'Name',
            controller: _people[index].name,
            required: index == 0,
          )),
          _gap(BiodataFields.phoneField(labelText: 'Mobile', controller: _people[index].mobile)),
          _gap(BiodataFields.textField(
            labelText: 'Email',
            controller: _people[index].email,
            keyboard: TextInputType.emailAddress,
          )),
          _gap(BiodataFields.textField(labelText: 'Relationship', controller: _people[index].relationship)),
        ],
      ],
    );
  }

  Widget _gap(Widget child) {
    return Padding(padding: const EdgeInsets.only(bottom: 14), child: child);
  }
}

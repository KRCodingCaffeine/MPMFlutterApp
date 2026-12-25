import 'package:flutter/material.dart';
import 'package:mpm/view/Matrimonial/matrimonial_theme.dart';

class BiodataFields {
  static const headerYellow = MatrimonialColors.accent;
  static const requiredRed = MatrimonialColors.danger;
  static const fieldBorder = Colors.black;
  static const groupLine = MatrimonialColors.border;

  static Widget label(String text, {bool required = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text.rich(
        TextSpan(
          text: text,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: color ?? MatrimonialColors.text),
          children: [
            if (required) const TextSpan(text: ' *', style: TextStyle(color: requiredRed)),
          ],
        ),
      ),
    );
  }

  static Widget groupDivider() {
    return const Padding(
      padding: EdgeInsets.only(top: 2, bottom: 16),
      child: Divider(color: groupLine, thickness: 1, height: 1),
    );
  }

  static InputDecoration decoration({Widget? suffix, Widget? prefix, String? hint}) {
    return InputDecoration(
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
      prefixIcon: prefix,
      suffixIcon: suffix,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      border: outline(),
      enabledBorder: outline(),
      focusedBorder: outline(color: MatrimonialColors.primary),
    );
  }

  static OutlineInputBorder outline({Color color = fieldBorder}) {
    return OutlineInputBorder(
      borderSide: BorderSide(color: color),
    );
  }

  static Widget phoneField({
    required String labelText,
    required TextEditingController controller,
    bool required = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        label(labelText, required: required),
        Row(
          children: [
            Container(
              width: 72,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.black),
              ),
              child: const Text('+91', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.phone,
                decoration: decoration(hint: 'Phone Number'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  static Widget textField({
    required String labelText,
    required TextEditingController controller,
    bool required = false,
    int minLines = 1,
    int maxLines = 1,
    TextInputType? keyboard,
    TextCapitalization capitalization = TextCapitalization.none,
    String? hint,
    Color? labelColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        label(labelText, required: required, color: labelColor),
        TextField(
          controller: controller,
          minLines: minLines,
          maxLines: maxLines,
          keyboardType: keyboard,
          textCapitalization: capitalization,
          decoration: decoration(hint: hint),
        ),
      ],
    );
  }

  static Widget dropdown({
    required String id,
    required String labelText,
    required String value,
    required List<String> items,
    required ValueChanged<String> onChanged,
    bool required = false,
    String? hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        label(labelText, required: required),
        boxDropdown(id: id, value: value, items: items, onChanged: onChanged, hint: hint),
      ],
    );
  }

  static Widget boxDropdown({
    required String id,
    required String value,
    required List<String> items,
    required ValueChanged<String> onChanged,
    String? hint,
  }) {
    final choices = [
      ...items,
      if (value.isNotEmpty && !items.contains(value)) value,
    ];
    final current = choices.contains(value) ? value : null;
    return DropdownButtonFormField<String>(
      key: ValueKey('$id-$current'),
      value: current,
      isExpanded: true,
      decoration: decoration(),
      hint: hint == null
          ? null
          : Text(hint, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13)),
      icon: const Icon(Icons.keyboard_arrow_down, color: MatrimonialColors.muted),
      items: [
        for (final item in choices)
          DropdownMenuItem(
            value: item,
            child: Text(item, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
          ),
      ],
      onChanged: (selected) {
        if (selected != null) onChanged(selected);
      },
    );
  }
}

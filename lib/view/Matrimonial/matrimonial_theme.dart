import 'package:flutter/material.dart';
import 'package:mpm/utils/color_helper.dart';
import 'package:mpm/utils/color_resources.dart';

class MatrimonialColors {
  static const Color background = Color(0xFFF4F6F8);
  static const Color primary = Color(0xFFB45309);
  static const Color primaryText = Color(0xFFB45309);
  static const Color primaryTint = Color(0xFFFFF4E5);
  static const Color accentTint = Color(0xFFFFF4E5);
  static const Color border = Color(0xFFE5E7EB);
  static const Color text = Color(0xFF1A1A1A);
  static const Color muted = Color(0xFF6B7280);

  static Color get appBar => ColorHelperClass.getColorFromHex(ColorResources.logo_color);
}

class MatrimonialScaffold extends StatelessWidget {
  const MatrimonialScaffold({
    super.key,
    required this.title,
    required this.body,
    this.bottom,
    this.onBack,
    this.actions,
  });

  final String title;
  final Widget body;
  final Widget? bottom;
  final VoidCallback? onBack;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MatrimonialColors.background,
      appBar: AppBar(
        backgroundColor: MatrimonialColors.appBar,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: onBack ?? () => Navigator.pop(context),
        ),
        actions: actions,
      ),
      body: body,
      bottomNavigationBar: bottom,
    );
  }
}

InputDecoration matrimonialFieldDecoration(String label, {String? hint}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    filled: true,
    fillColor: Colors.white,
    labelStyle: const TextStyle(color: MatrimonialColors.muted),
    floatingLabelStyle: const TextStyle(color: MatrimonialColors.primaryText),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: MatrimonialColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: MatrimonialColors.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: MatrimonialColors.primary, width: 1.4),
    ),
  );
}

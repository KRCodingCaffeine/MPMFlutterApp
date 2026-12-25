import 'package:flutter/material.dart';
import 'package:mpm/utils/color_helper.dart';
import 'package:mpm/utils/color_resources.dart';

class MatrimonialColors {
  static Color get appBar => ColorHelperClass.getColorFromHex(ColorResources.logo_color);

  static const Color background = Color(0xFFF5F6FA);
  static const Color primary = Color(0xFFCD4E2B);
  static const Color primaryText = Color(0xFFCD4E2B);
  static const Color primaryTint = Color(0xFFFBECE8);
  static const Color accent = Color(0xFFFAC70A);
  static const Color accentTint = Color(0xFFFFF6D4);
  static const Color success = Color(0xFF22C55E);
  static const Color danger = Color(0xFFEF4444);
  static const Color border = Color(0xFFE5E7EB);
  static const Color text = Color(0xFF1A1A1A);
  static const Color muted = Color(0xFF6B7280);
  static const Color card = Colors.white;

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.05),
          blurRadius: 10,
          offset: const Offset(0, 2),
        ),
      ];

  static ButtonStyle get primaryButton => FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xFFD1D5DB),
        disabledForegroundColor: Colors.white,
        elevation: 0,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      );

  static ButtonStyle get accentButton => FilledButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: text,
        elevation: 0,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      );

  static ButtonStyle get outlineButton => OutlinedButton.styleFrom(
        foregroundColor: primary,
        side: const BorderSide(color: primary),
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      );

  static ButtonStyle get dialogCancelButton => OutlinedButton.styleFrom(
        foregroundColor: ColorHelperClass.getColorFromHex(ColorResources.red_color),
        side: BorderSide(color: ColorHelperClass.getColorFromHex(ColorResources.red_color)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      );

  static ButtonStyle get dialogConfirmButton => ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      );
}

class MatrimonialScaffold extends StatelessWidget {
  const MatrimonialScaffold({
    super.key,
    required this.title,
    required this.body,
    this.bottom,
    this.onBack,
    this.actions,
    this.backgroundColor,
  });

  final String title;
  final Widget body;
  final Widget? bottom;
  final VoidCallback? onBack;
  final List<Widget>? actions;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor ?? MatrimonialColors.background,
      appBar: AppBar(
        backgroundColor: MatrimonialColors.appBar,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500, fontSize: 18),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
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
    labelStyle: const TextStyle(color: Colors.black),
    floatingLabelStyle: const TextStyle(color: MatrimonialColors.primary),
    hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
    border: const OutlineInputBorder(
      borderSide: BorderSide(color: Colors.black),
    ),
    enabledBorder: const OutlineInputBorder(
      borderSide: BorderSide(color: Colors.black),
    ),
    focusedBorder: const OutlineInputBorder(
      borderSide: BorderSide(color: MatrimonialColors.primary, width: 1.4),
    ),
  );
}

Future<bool> showMatrimonialConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Yes',
  String cancelLabel = 'No',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) {
      return AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
        contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
        actionsPadding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Divider(thickness: 1, color: Colors.grey),
          ],
        ),
        content: Text(message, style: const TextStyle(fontSize: 16, color: Colors.black87)),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx, false),
            style: MatrimonialColors.dialogCancelButton,
            child: Text(cancelLabel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: MatrimonialColors.dialogConfirmButton,
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return result == true;
}

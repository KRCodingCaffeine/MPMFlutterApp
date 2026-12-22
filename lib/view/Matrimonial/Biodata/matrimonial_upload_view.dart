import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class MatrimonialUploadView extends StatelessWidget {
  const MatrimonialUploadView({
    super.key,
    required this.biodataPath,
    required this.photoPath,
    required this.onBiodataPicked,
    required this.onPhotoPicked,
    required this.onUpload,
  });

  final String? biodataPath;
  final String? photoPath;
  final ValueChanged<String> onBiodataPicked;
  final ValueChanged<String> onPhotoPicked;
  final VoidCallback onUpload;

  static const _maxBytes = 5 * 1024 * 1024;

  Future<void> _choose(
    BuildContext context, {
    required List<String> extensions,
    required ValueChanged<String> onPicked,
  }) async {
    final result = await FilePicker.platform.pickFiles(allowedExtensions: extensions, type: FileType.custom);
    final path = result?.files.single.path;
    if (path == null) return;
    final size = await File(path).length();
    if (!context.mounted) return;
    if (size > _maxBytes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File must be 5MB or smaller')),
      );
      return;
    }
    onPicked(path);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _picker(
          context,
          title: 'Upload photo',
          hint: 'JPG, PNG or WEBP (Max 5MB)',
          path: photoPath,
          onTap: () => _choose(
            context,
            extensions: const ['jpg', 'jpeg', 'png', 'webp'],
            onPicked: onPhotoPicked,
          ),
        ),
        const SizedBox(height: 18),
        _picker(
          context,
          title: 'Upload biodata',
          hint: 'PDF or DOCX (Max 5MB). Legacy .doc and scanned PDFs are not supported.',
          path: biodataPath,
          required: true,
          onTap: () => _choose(
            context,
            extensions: const ['pdf', 'docx'],
            onPicked: onBiodataPicked,
          ),
        ),
        const SizedBox(height: 18),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            onPressed: onUpload,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFF5C400),
              foregroundColor: Colors.black,
              elevation: 0,
              minimumSize: const Size(140, 46),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            child: const Text('Upload', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
          ),
        ),
      ],
    );
  }

  Widget _picker(
    BuildContext context, {
    required String title,
    required String hint,
    required String? path,
    required VoidCallback onTap,
    bool required = false,
  }) {
    final name = (path == null || path.isEmpty) ? 'No file chosen' : path.split(Platform.pathSeparator).last;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: title,
            style: TextStyle(
              color: required ? const Color(0xFFD32F2F) : const Color(0xFF374151),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            children: [
              TextSpan(
                text: '  $hint',
                style: const TextStyle(fontWeight: FontWeight.w500, color: Color(0xFF6B7280)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(4),
            child: Container(
              height: 42,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: const Color(0xFFD0D5DD)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Choose File', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(width: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 180),
                    child: Text(
                      name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

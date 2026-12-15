import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class MatrimonialUploadView extends StatelessWidget {
  const MatrimonialUploadView({
    super.key,
    required this.filePath,
    required this.onPicked,
    required this.onUpload,
  });

  final String? filePath;
  final ValueChanged<String> onPicked;
  final VoidCallback onUpload;

  static const _maxBytes = 5 * 1024 * 1024;

  Future<void> _choose(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles();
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
    final name = (filePath == null || filePath!.isEmpty)
        ? 'No file chosen'
        : filePath!.split(Platform.pathSeparator).last;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text.rich(
          TextSpan(
            text: 'Upload Biodata ',
            style: TextStyle(color: Color(0xFFD32F2F), fontSize: 13, fontWeight: FontWeight.w600),
            children: [
              TextSpan(
                text: '* (Max File Size 5MB)',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: InkWell(
            onTap: () => _choose(context),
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
                    constraints: const BoxConstraints(maxWidth: 160),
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
}

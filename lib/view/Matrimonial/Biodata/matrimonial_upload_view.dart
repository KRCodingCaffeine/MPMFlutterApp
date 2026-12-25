import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:mpm/view/Matrimonial/matrimonial_theme.dart';

class MatrimonialUploadView extends StatelessWidget {
  const MatrimonialUploadView({
    super.key,
    required this.biodataPath,
    required this.photoPath,
    required this.onPhotoTap,
    required this.onBiodataTap,
    this.photoBusy = false,
    this.biodataBusy = false,
  });

  final String? biodataPath;
  final String? photoPath;
  final VoidCallback onPhotoTap;
  final VoidCallback onBiodataTap;
  final bool photoBusy;
  final bool biodataBusy;

  static const maxBytes = 5 * 1024 * 1024;

  static Future<String?> pickFile(
    BuildContext context, {
    List<String>? extensions,
    FileType type = FileType.custom,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      allowedExtensions: type == FileType.custom ? extensions : null,
      type: type,
    );
    final path = result?.files.single.path;
    if (path == null) return null;
    final size = await File(path).length();
    if (!context.mounted) return null;
    if (size > maxBytes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File must be 5MB or smaller')),
      );
      return null;
    }
    return path;
  }

  static Future<String?> pickPhoto(BuildContext context) {
    return pickFile(context, type: FileType.image);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _card(
          title: 'Upload photo',
          hint: 'JPG, PNG or WEBP (Max 5MB)',
          path: photoPath,
          busy: photoBusy,
          icon: Icons.photo_camera_outlined,
          onTap: photoBusy || biodataBusy ? null : onPhotoTap,
        ),
        const SizedBox(height: 12),
        _card(
          title: 'Upload biodata',
          hint: 'PDF or DOCX (Max 5MB). Matching fields are filled automatically after upload.',
          path: biodataPath,
          busy: biodataBusy,
          icon: Icons.upload_file,
          onTap: photoBusy || biodataBusy ? null : onBiodataTap,
        ),
      ],
    );
  }

  Widget _card({
    required String title,
    required String hint,
    required String? path,
    required bool busy,
    required IconData icon,
    required VoidCallback? onTap,
  }) {
    final name = (path == null || path.isEmpty) ? 'No file chosen' : path.split(Platform.pathSeparator).last;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.black),
          ),
          child: Row(
            children: [
              Container(
                height: 38,
                width: 38,
                decoration: BoxDecoration(
                  color: MatrimonialColors.primaryTint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: MatrimonialColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(hint, style: const TextStyle(fontSize: 12, color: MatrimonialColors.muted, height: 1.3)),
                    const SizedBox(height: 6),
                    Text(
                      busy ? 'Uploading...' : name,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: busy ? MatrimonialColors.primary : MatrimonialColors.text,
                      ),
                    ),
                  ],
                ),
              ),
              if (busy)
                const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: MatrimonialColors.primary),
                )
              else
                Icon(
                  path != null && path.isNotEmpty ? Icons.check_circle : Icons.arrow_forward_ios,
                  size: path != null && path.isNotEmpty ? 22 : 16,
                  color: path != null && path.isNotEmpty ? MatrimonialColors.success : Colors.black54,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

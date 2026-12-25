import 'package:flutter/material.dart';
import 'package:mpm/view/Matrimonial/matrimonial_media_viewer.dart';
import 'package:mpm/view/Matrimonial/matrimonial_theme.dart';

class MatrimonialProfileHeader extends StatelessWidget {
  const MatrimonialProfileHeader({
    super.key,
    required this.name,
    required this.photoPath,
    this.subtitle = '',
    this.badge,
    this.onPhotoTap,
  });

  final String name;
  final String photoPath;
  final String subtitle;
  final Widget? badge;
  final VoidCallback? onPhotoTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: MatrimonialColors.border),
        boxShadow: MatrimonialColors.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onTap: onPhotoTap,
            child: SizedBox(
              height: 260,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MatrimonialProfilePhoto(
                    path: photoPath,
                    name: name,
                    borderRadius: 0,
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0x66000000)],
                      ),
                    ),
                  ),
                  if (onPhotoTap != null)
                    const Positioned(
                      right: 12,
                      bottom: 12,
                      child: _PhotoHint(),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name.isEmpty ? 'Profile' : name,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.2),
                      ),
                    ),
                    if (badge != null) badge!,
                  ],
                ),
                if (subtitle.trim().isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 13, color: MatrimonialColors.muted, height: 1.3),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoHint extends StatelessWidget {
  const _PhotoHint();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.zoom_out_map, size: 14, color: Colors.white),
          SizedBox(width: 6),
          Text('View photo', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class MatrimonialInfoSection extends StatelessWidget {
  const MatrimonialInfoSection({
    super.key,
    required this.title,
    required this.icon,
    required this.rows,
  });

  final String title;
  final IconData icon;
  final List<MatrimonialInfoRow> rows;

  @override
  Widget build(BuildContext context) {
    final visible = rows.where((row) => row.value.trim().isNotEmpty).toList();
    if (visible.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MatrimonialColors.border),
        boxShadow: MatrimonialColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 32,
                width: 32,
                decoration: BoxDecoration(
                  color: MatrimonialColors.primaryTint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: MatrimonialColors.primary),
              ),
              const SizedBox(width: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            ],
          ),
          const SizedBox(height: 10),
          ...visible,
        ],
      ),
    );
  }
}

class MatrimonialInfoRow extends StatelessWidget {
  const MatrimonialInfoRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: MatrimonialColors.muted, fontSize: 12)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.35)),
        ],
      ),
    );
  }
}

class MatrimonialBottomBar extends StatelessWidget {
  const MatrimonialBottomBar({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 10,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: child,
        ),
      ),
    );
  }
}

class MatrimonialMediaActions extends StatelessWidget {
  const MatrimonialMediaActions({
    super.key,
    required this.onViewPhoto,
    required this.onViewBiodata,
    this.showPhoto = true,
    this.showBiodata = true,
    this.biodataBusy = false,
  });

  final VoidCallback? onViewPhoto;
  final VoidCallback? onViewBiodata;
  final bool showPhoto;
  final bool showBiodata;
  final bool biodataBusy;

  @override
  Widget build(BuildContext context) {
    if (!showPhoto && !showBiodata) return const SizedBox.shrink();
    return Row(
      children: [
        if (showPhoto)
          Expanded(
            child: _MediaActionButton(
              icon: Icons.photo_outlined,
              label: 'View photo',
              onPressed: onViewPhoto,
            ),
          ),
        if (showPhoto && showBiodata) const SizedBox(width: 10),
        if (showBiodata)
          Expanded(
            child: _MediaActionButton(
              icon: Icons.description_outlined,
              label: biodataBusy ? 'Opening...' : 'View biodata',
              onPressed: biodataBusy ? null : onViewBiodata,
            ),
          ),
      ],
    );
  }
}

class _MediaActionButton extends StatelessWidget {
  const _MediaActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: MatrimonialColors.outlineButton.copyWith(
        minimumSize: const WidgetStatePropertyAll(Size.fromHeight(44)),
      ),
    );
  }
}

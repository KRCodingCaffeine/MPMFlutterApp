import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:mpm/utils/images.dart';
import 'package:mpm/view/Matrimonial/Biodata/create_biodata_view.dart';
import 'package:mpm/view/Matrimonial/matrimonial_store.dart';
import 'package:mpm/view/Matrimonial/matrimonial_theme.dart';

class MyBiodataView extends StatelessWidget {
  const MyBiodataView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: MatrimonialStore.instance,
      builder: (context, _) {
        final store = MatrimonialStore.instance;
        final biodata = store.biodata;
        if (store.status == BiodataStatus.notCreated || biodata == null) {
          return MatrimonialScaffold(
            title: 'My biodata',
            body: _EmptyBiodata(
              onSelect: (type) => _openCreate(context, profileType: type),
            ),
          );
        }

        return MatrimonialScaffold(
          title: 'My biodata',
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Row(
                children: [
                  const Text(
                    'Your biodata',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  _chip(store),
                ],
              ),
              const SizedBox(height: 12),
              _section('Personal details', [
                _row('Profile', biodata.gender == 'Female' ? 'Bride' : biodata.gender == 'Male' ? 'Groom' : biodata.gender),
                _row('Date of birth', biodata.dob == null ? '' : DateFormat('dd/MM/yyyy').format(biodata.dob!)),
                _row('Height', biodata.heightLabel),
                _row('Marital status', biodata.maritalStatus),
                _row('Birth time', biodata.birthTimeLabel),
                _row('Body type', biodata.bodyType),
                _row('Type of handicap', biodata.handicap),
                _row('Birth place', biodata.birthPlace),
                _row('Birth place state', biodata.birthState),
                _row('Complexion', biodata.complexion),
                _row('Photos', biodata.photoPaths.isEmpty ? '' : '${biodata.photoPaths.length} added'),
                _row('Facebook', biodata.facebook),
                _row('Instagram', biodata.instagram),
                _row('LinkedIn', biodata.linkedin),
                _row('About', biodata.about),
              ]),
              _section('Family', [
                _row('Father', biodata.fatherName),
                _row("Father's occupation", biodata.fatherOccupation),
                _row('Mother', biodata.motherName),
                _row("Mother's occupation", biodata.motherOccupation),
                _row('Brothers', biodata.brothers),
                _row('Sisters', biodata.sisters),
                _row('Family type', biodata.familyType),
                _row('About family', biodata.aboutFamily),
              ]),
              _section('Education & work', [
                _row('Education', biodata.education),
                _row('Occupation', biodata.occupation),
                _row('Company', biodata.company),
                _row('Annual income', biodata.income),
                _row('Work location', biodata.workCity),
              ]),
              _section('Partner preferences', [
                _row('Age', _range(biodata.prefAgeFrom, biodata.prefAgeTo)),
                _row('Height', biodata.prefHeight),
                _row('Education', biodata.prefEducation),
                _row('Occupation', biodata.prefOccupation),
                _row('Location', biodata.prefLocation),
                _row('Marital status', biodata.prefMarital),
              ]),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => _openCreate(context, existing: biodata),
                style: OutlinedButton.styleFrom(
                  foregroundColor: MatrimonialColors.primaryText,
                  side: const BorderSide(color: MatrimonialColors.primary),
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Edit biodata'),
              ),
              if (store.status == BiodataStatus.draft) ...[
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: () async {
                    final error = await store.submit();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(error ?? 'Biodata is now live for mandal members')),
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: MatrimonialColors.primary,
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Publish biodata'),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _openCreate(
    BuildContext context, {
    MatrimonialBiodata? existing,
    String? profileType,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateBiodataView(
          existing: existing,
          profileType: profileType,
        ),
      ),
    );
  }

  Widget _chip(MatrimonialStore store) {
    final live = store.status == BiodataStatus.live;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: live ? MatrimonialColors.primaryTint : const Color(0xFFFFF4E5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        store.statusLabel,
        style: TextStyle(
          color: live ? MatrimonialColors.primaryText : const Color(0xFFB45309),
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> rows) {
    final visible = rows.whereType<_DetailRow>().where((row) => row.value.trim().isNotEmpty).toList();
    if (visible.isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 10),
          ...visible,
        ],
      ),
    );
  }

  Widget _row(String label, String value) => _DetailRow(label: label, value: value);

  String _range(String from, String to) {
    if (from.isEmpty && to.isEmpty) return '';
    if (from.isEmpty) return to;
    if (to.isEmpty) return from;
    return '$from – $to';
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: const TextStyle(color: MatrimonialColors.muted, fontSize: 13)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _EmptyBiodata extends StatelessWidget {
  const _EmptyBiodata({required this.onSelect});

  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      child: Column(
        children: [
          Container(
            height: 120,
            width: 120,
            decoration: const BoxDecoration(
              color: MatrimonialColors.primaryTint,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: SvgPicture.asset(Images.matrimonial, height: 64, width: 64),
          ),
          const SizedBox(height: 20),
          const Text(
            'Are you creating biodata for a Bride or a Groom?',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, height: 1.3),
          ),
          const SizedBox(height: 8),
          const Text(
            'Select one to continue to the biodata form',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: MatrimonialColors.muted, height: 1.4),
          ),
          const SizedBox(height: 28),
          _choiceCard(
            title: 'Bride',
            subtitle: 'Create biodata for a bride',
            icon: Icons.favorite_outline,
            onTap: () => onSelect('Bride'),
          ),
          const SizedBox(height: 12),
          _choiceCard(
            title: 'Groom',
            subtitle: 'Create biodata for a groom',
            icon: Icons.person_outline,
            onTap: () => onSelect('Groom'),
          ),
        ],
      ),
    );
  }

  Widget _choiceCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: MatrimonialColors.border),
          ),
          child: Row(
            children: [
              Container(
                height: 52,
                width: 52,
                decoration: const BoxDecoration(
                  color: MatrimonialColors.primaryTint,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: MatrimonialColors.primaryText),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: const TextStyle(fontSize: 13, color: MatrimonialColors.muted)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: MatrimonialColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

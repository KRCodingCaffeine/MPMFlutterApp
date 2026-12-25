import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:mpm/utils/images.dart';
import 'package:mpm/view/Matrimonial/Biodata/create_biodata_view.dart';
import 'package:mpm/view/Matrimonial/matrimonial_media_viewer.dart';
import 'package:mpm/view/Matrimonial/matrimonial_profile_widgets.dart';
import 'package:mpm/view/Matrimonial/matrimonial_store.dart';
import 'package:mpm/view/Matrimonial/matrimonial_theme.dart';

class MyBiodataView extends StatefulWidget {
  const MyBiodataView({super.key});

  @override
  State<MyBiodataView> createState() => _MyBiodataViewState();
}

class _MyBiodataViewState extends State<MyBiodataView> {
  String? _candidateId;
  bool _loadingCandidate = false;

  @override
  void initState() {
    super.initState();
    final store = MatrimonialStore.instance;
    _candidateId = store.activeCandidateMemberId ??
        (store.loggedInMemberId.isEmpty ? null : store.loggedInMemberId);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadAccountBiodata());
  }

  Future<void> _loadAccountBiodata() async {
    final store = MatrimonialStore.instance;
    setState(() => _loadingCandidate = true);
    if (store.loggedInMemberId.isEmpty || store.familyCandidates.isEmpty) {
      await store.refresh();
    }
    _candidateId = store.activeCandidateMemberId ??
        (store.loggedInMemberId.isEmpty ? null : store.loggedInMemberId);
    final candidateId = _candidateId;
    String? error;
    if (candidateId != null && candidateId.isNotEmpty) {
      error = await store.loadCandidateProfile(candidateId);
    }
    await store.loadLists();
    if (!mounted) return;
    setState(() {
      _candidateId = store.activeCandidateMemberId ?? _candidateId;
      _loadingCandidate = false;
    });
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _loadSelectedCandidate() async {
    final store = MatrimonialStore.instance;
    if (store.hasAccountBiodata) {
      await _loadAccountBiodata();
      return;
    }
    final candidateId = _candidateId;
    if (candidateId == null || candidateId.isEmpty) return;
    setState(() => _loadingCandidate = true);
    final error = await store.loadCandidateProfile(candidateId);
    await store.loadLists();
    if (!mounted) return;
    setState(() => _loadingCandidate = false);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: MatrimonialStore.instance,
      builder: (context, _) {
        final store = MatrimonialStore.instance;
        final biodata = store.biodata;
        final showEmpty = !store.hasBiodataContent;
        if (_loadingCandidate) {
          return const MatrimonialScaffold(
            title: 'My biodata',
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (showEmpty || biodata == null) {
          return MatrimonialScaffold(
            title: 'My biodata',
            body: _EmptyBiodata(
              memberName: store.memberName,
              loggedInMemberId: store.loggedInMemberId,
              selectedCandidateId: _candidateId,
              candidates: store.familyCandidates,
              allowCandidatePicker: !store.hasAccountBiodata,
              onCandidateChanged: (candidateId) async {
                setState(() => _candidateId = candidateId);
                await _loadSelectedCandidate();
              },
              onUpload: (candidateId) => _openCreate(
                context,
                startWithUpload: true,
                candidateMemberId: candidateId,
              ),
              onFill: (candidateId) => _openCreate(
                context,
                candidateMemberId: candidateId,
              ),
            ),
          );
        }

        final profileLabel = biodata.gender == 'Female' ? 'Bride' : biodata.gender == 'Male' ? 'Groom' : biodata.gender;
        final subtitle = [
          if (profileLabel.trim().isNotEmpty) profileLabel,
          if (biodata.age != null) '${biodata.age} yrs',
          if (biodata.city.trim().isNotEmpty) biodata.city,
          if (store.biodataMobile.trim().isNotEmpty) store.biodataMobile,
        ].join(' · ');
        return MatrimonialScaffold(
          title: 'My biodata',
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              if (!store.hasAccountBiodata && store.familyCandidates.length > 1) ...[
                DropdownButtonFormField<String>(
                  value: _candidateId,
                  decoration: matrimonialFieldDecoration('Whose biodata is this?'),
                  items: [
                    for (final row in store.familyCandidates)
                      DropdownMenuItem(
                        value: '${row['member_id']}',
                        child: Text(
                          '${row['first_name'] ?? ''} ${row['last_name'] ?? ''} (${row['member_code'] ?? row['member_id']})',
                        ),
                      ),
                  ],
                  onChanged: (value) async {
                    setState(() => _candidateId = value);
                    await _loadSelectedCandidate();
                  },
                ),
                const SizedBox(height: 16),
              ],
              MatrimonialProfileHeader(
                name: store.biodataName,
                photoPath: store.viewablePhotoPath,
                subtitle: subtitle,
                badge: _chip(store),
                onPhotoTap: store.hasUploadedPhoto
                    ? () => MatrimonialMediaViewer.viewPhoto(context, store.viewablePhotoPath)
                    : null,
              ),
              const SizedBox(height: 16),
              MatrimonialInfoSection(
                title: 'Personal details',
                icon: Icons.person_outline,
                rows: [
                  MatrimonialInfoRow(label: 'Name', value: store.biodataName),
                  MatrimonialInfoRow(label: 'Mobile', value: store.biodataMobile),
                  MatrimonialInfoRow(label: 'Email', value: store.biodataEmail),
                  MatrimonialInfoRow(label: 'Profile', value: profileLabel),
                  MatrimonialInfoRow(label: 'Date of birth', value: biodata.dob == null ? '' : DateFormat('dd/MM/yyyy').format(biodata.dob!)),
                  MatrimonialInfoRow(label: 'Height', value: biodata.heightLabel),
                  MatrimonialInfoRow(label: 'Marital status', value: biodata.maritalStatus),
                  MatrimonialInfoRow(label: 'Birth time', value: biodata.birthTimeLabel),
                  MatrimonialInfoRow(label: 'Body type', value: biodata.bodyType),
                  MatrimonialInfoRow(label: 'Type of handicap', value: biodata.handicap),
                  MatrimonialInfoRow(label: 'Birth place', value: biodata.birthPlace),
                  MatrimonialInfoRow(label: 'Birth place state', value: biodata.birthState),
                  MatrimonialInfoRow(label: 'Complexion', value: biodata.complexion),
                  MatrimonialInfoRow(label: 'Facebook', value: biodata.facebook),
                  MatrimonialInfoRow(label: 'Instagram', value: biodata.instagram),
                  MatrimonialInfoRow(label: 'LinkedIn', value: biodata.linkedin),
                  MatrimonialInfoRow(label: 'About', value: biodata.about),
                ],
              ),
              MatrimonialInfoSection(
                title: 'Family',
                icon: Icons.family_restroom,
                rows: [
                  MatrimonialInfoRow(label: 'Father', value: biodata.fatherName),
                  MatrimonialInfoRow(label: "Father's occupation", value: biodata.fatherOccupation),
                  MatrimonialInfoRow(label: 'Mother', value: biodata.motherName),
                  MatrimonialInfoRow(label: "Mother's occupation", value: biodata.motherOccupation),
                  MatrimonialInfoRow(label: 'Brothers', value: biodata.brothers),
                  MatrimonialInfoRow(label: 'Sisters', value: biodata.sisters),
                  MatrimonialInfoRow(label: 'Family type', value: biodata.familyType),
                  MatrimonialInfoRow(label: 'About family', value: biodata.aboutFamily),
                ],
              ),
              MatrimonialInfoSection(
                title: 'Education & work',
                icon: Icons.work_outline,
                rows: [
                  MatrimonialInfoRow(label: 'Education', value: biodata.education),
                  MatrimonialInfoRow(label: 'Occupation', value: biodata.occupation),
                  MatrimonialInfoRow(label: 'Company', value: biodata.company),
                  MatrimonialInfoRow(label: 'Annual income', value: biodata.income),
                  MatrimonialInfoRow(label: 'Work location', value: biodata.workCity),
                ],
              ),
              MatrimonialInfoSection(
                title: 'Partner preferences',
                icon: Icons.favorite_border,
                rows: [
                  MatrimonialInfoRow(label: 'Age', value: _range(biodata.prefAgeFrom, biodata.prefAgeTo)),
                  MatrimonialInfoRow(label: 'Height', value: biodata.prefHeight),
                  MatrimonialInfoRow(label: 'Education', value: biodata.prefEducation),
                  MatrimonialInfoRow(label: 'Occupation', value: biodata.prefOccupation),
                  MatrimonialInfoRow(label: 'Location', value: biodata.prefLocation),
                  MatrimonialInfoRow(label: 'Marital status', value: biodata.prefMarital),
                ],
              ),
            ],
          ),
          bottom: MatrimonialBottomBar(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                MatrimonialMediaActions(
                  showPhoto: store.hasUploadedPhoto,
                  showBiodata: store.hasUploadedBiodataFile,
                  onViewPhoto: () => MatrimonialMediaViewer.viewPhoto(context, store.viewablePhotoPath),
                  onViewBiodata: () => MatrimonialMediaViewer.viewBiodata(context, store.viewableBiodataPath),
                ),
                if (store.hasUploadedPhoto || store.hasUploadedBiodataFile) const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => _openCreate(
                    context,
                    existing: biodata,
                    candidateMemberId: store.activeCandidateMemberId ?? _candidateId,
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit biodata'),
                  style: MatrimonialColors.outlineButton,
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
                    style: MatrimonialColors.primaryButton,
                    child: const Text('Publish biodata'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openCreate(
    BuildContext context, {
    MatrimonialBiodata? existing,
    String? profileType,
    String? candidateMemberId,
    bool startWithUpload = false,
  }) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateBiodataView(
          existing: existing,
          profileType: profileType,
          candidateMemberId: candidateMemberId,
          startWithUpload: startWithUpload,
        ),
      ),
    );
    if (!mounted) return;
    _candidateId = MatrimonialStore.instance.activeCandidateMemberId ?? candidateMemberId ?? _candidateId;
    await _loadAccountBiodata();
  }

  Widget _chip(MatrimonialStore store) {
    final live = store.status == BiodataStatus.live;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: live ? MatrimonialColors.primaryTint : MatrimonialColors.accentTint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        store.statusLabel,
        style: TextStyle(
          color: live ? MatrimonialColors.primaryText : MatrimonialColors.primary,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  String _range(String from, String to) {
    if (from.isEmpty && to.isEmpty) return '';
    if (from.isEmpty) return to;
    if (to.isEmpty) return from;
    return '$from – $to';
  }
}

class _EmptyBiodata extends StatefulWidget {
  const _EmptyBiodata({
    required this.onUpload,
    required this.onFill,
    required this.onCandidateChanged,
    required this.memberName,
    required this.loggedInMemberId,
    required this.selectedCandidateId,
    required this.candidates,
    required this.allowCandidatePicker,
  });

  final ValueChanged<String?> onUpload;
  final ValueChanged<String?> onFill;
  final ValueChanged<String?> onCandidateChanged;
  final String memberName;
  final String loggedInMemberId;
  final String? selectedCandidateId;
  final List<Map<String, dynamic>> candidates;
  final bool allowCandidatePicker;

  @override
  State<_EmptyBiodata> createState() => _EmptyBiodataState();
}

class _EmptyBiodataState extends State<_EmptyBiodata> {
  String? _candidateId;

  @override
  void initState() {
    super.initState();
    _candidateId = widget.selectedCandidateId ??
        (widget.loggedInMemberId.isEmpty ? null : widget.loggedInMemberId);
  }

  @override
  void didUpdateWidget(covariant _EmptyBiodata oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedCandidateId != oldWidget.selectedCandidateId) {
      _candidateId = widget.selectedCandidateId;
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = MatrimonialStore.instance;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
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
                  'Start with your biodata file',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, height: 1.3),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Upload a PDF or Word biodata first. We fill matching details, and use name, mobile and email from the selected member.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: MatrimonialColors.muted, height: 1.4),
                ),
                if (widget.allowCandidatePicker && widget.candidates.length > 1) ...[
                  const SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    value: _candidateId,
                    decoration: matrimonialFieldDecoration('Whose biodata is this?'),
                    items: [
                      for (final row in widget.candidates)
                        DropdownMenuItem(
                          value: '${row['member_id']}',
                          child: Text(
                            '${row['first_name'] ?? ''} ${row['last_name'] ?? ''} (${row['member_code'] ?? row['member_id']})',
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      setState(() => _candidateId = value);
                      widget.onCandidateChanged(value);
                    },
                  ),
                ],
                const SizedBox(height: 28),
                _choiceCard(
                  title: 'Upload biodata',
                  subtitle: 'PDF or DOCX — we fetch matching fields automatically',
                  icon: Icons.upload_file,
                  onTap: () => widget.onUpload(_candidateId),
                ),
                const SizedBox(height: 12),
                _choiceCard(
                  title: 'Fill form manually',
                  subtitle: 'Skip the file and enter details yourself',
                  icon: Icons.edit_outlined,
                  onTap: () => widget.onFill(_candidateId),
                ),
              ],
            ),
          ),
        ),
        if (store.hasUploadedPhoto || store.hasUploadedBiodataFile)
          MatrimonialBottomBar(
            child: MatrimonialMediaActions(
              showPhoto: store.hasUploadedPhoto,
              showBiodata: store.hasUploadedBiodataFile,
              onViewPhoto: () => MatrimonialMediaViewer.viewPhoto(context, store.viewablePhotoPath),
              onViewBiodata: () => MatrimonialMediaViewer.viewBiodata(context, store.viewableBiodataPath),
            ),
          ),
      ],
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
            boxShadow: MatrimonialColors.cardShadow,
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

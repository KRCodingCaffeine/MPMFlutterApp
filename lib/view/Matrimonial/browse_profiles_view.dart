import 'package:flutter/material.dart';
import 'package:mpm/view/Matrimonial/matrimonial_filter_sheet.dart';
import 'package:mpm/view/Matrimonial/matrimonial_media_viewer.dart';
import 'package:mpm/view/Matrimonial/matrimonial_preferences_view.dart';
import 'package:mpm/view/Matrimonial/matrimonial_profile_widgets.dart';
import 'package:mpm/view/Matrimonial/matrimonial_store.dart';
import 'package:mpm/view/Matrimonial/matrimonial_theme.dart';

class BrowseProfilesView extends StatefulWidget {
  const BrowseProfilesView({super.key});

  @override
  State<BrowseProfilesView> createState() => _BrowseProfilesViewState();
}

class _BrowseProfilesViewState extends State<BrowseProfilesView> {
  final TextEditingController _search = TextEditingController();
  MatrimonialSearchFilters _filters = MatrimonialSearchFilters();
  bool _filtersApplied = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _search.addListener(() {
      if (!mounted) return;
      _applyLocalFilters();
      setState(() {});
    });
    _bootstrap();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    setState(() => _loading = true);
    await MatrimonialStore.instance.refresh();
    await _runSearch();
  }

  void _applyLocalFilters() {
    MatrimonialStore.instance.applyLocalBrowseFilters(
      query: _search.text,
      filters: _filtersApplied ? _filters.toLocalMap() : null,
      filtersApplied: _filtersApplied,
    );
  }

  Future<void> _runSearch() async {
    setState(() => _loading = true);
    await MatrimonialStore.instance.search();
    if (mounted) {
      _applyLocalFilters();
      setState(() => _loading = false);
    }
  }

  Future<void> _openFilters() async {
    final result = await showMatrimonialFilterSheet(context, initial: _filters);
    if (result == null || !mounted) return;
    setState(() {
      _filters = result;
      _filtersApplied = result.hasFilters;
    });
    _applyLocalFilters();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: MatrimonialStore.instance,
      builder: (context, _) {
        final store = MatrimonialStore.instance;
        final profiles = store.searchResults;
        return MatrimonialScaffold(
          title: 'Browse profiles',
          actions: [
            IconButton(
              icon: const Icon(Icons.tune),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MatrimonialPreferencesView()),
                );
                if (mounted) _applyLocalFilters();
              },
            ),
          ],
          body: Column(
            children: [
              Container(
                color: Colors.white,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[300]!),
                        ),
                        child: TextField(
                          controller: _search,
                          onSubmitted: (_) => _applyLocalFilters(),
                          decoration: InputDecoration(
                            hintText: 'Search name, city or work',
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            prefixIcon: const Icon(Icons.search, color: Colors.grey),
                            suffixIcon: _search.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.close, color: Colors.grey),
                                    onPressed: () {
                                      _search.clear();
                                      _applyLocalFilters();
                                    },
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: _openFilters,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _filtersApplied ? MatrimonialColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _filtersApplied ? MatrimonialColors.primary : Colors.grey[300]!,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withValues(alpha: 0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.filter_alt,
                          color: _filtersApplied ? Colors.white : MatrimonialColors.primary,
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    store.preferencesSaved
                        ? 'Showing ${store.searchMatchLabel.toLowerCase()} using your partner preferences'
                        : 'Showing ${store.searchMatchLabel.toLowerCase()} matching your biodata',
                    style: const TextStyle(fontSize: 13, color: MatrimonialColors.muted),
                  ),
                ),
              ),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator(color: MatrimonialColors.primary))
                    : profiles.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                store.gateMessage ?? 'No profiles match this search',
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: MatrimonialColors.muted, height: 1.4),
                              ),
                            ),
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                            itemCount: profiles.length,
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.62,
                            ),
                            itemBuilder: (context, index) {
                              final profile = profiles[index];
                              return MatrimonialProfileTile(
                                profile: profile,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ProfileDetailView(profile: profile),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class MatrimonialProfileTile extends StatelessWidget {
  const MatrimonialProfileTile({super.key, required this.profile, required this.onTap});

  final MatrimonialProfile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final store = MatrimonialStore.instance;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: MatrimonialColors.border),
            boxShadow: MatrimonialColors.cardShadow,
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    MatrimonialProfilePhoto(
                      path: profile.photoUrl,
                      name: profile.name,
                      borderRadius: 0,
                    ),
                    if (store.isShortlisted(profile))
                      const Positioned(
                        top: 8,
                        right: 8,
                        child: Icon(Icons.favorite, color: Colors.white, size: 20),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${profile.age} yrs · ${profile.height}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: MatrimonialColors.muted, fontSize: 12),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      profile.city,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: MatrimonialColors.text),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileDetailView extends StatefulWidget {
  const ProfileDetailView({super.key, required this.profile});

  final MatrimonialProfile profile;

  @override
  State<ProfileDetailView> createState() => _ProfileDetailViewState();
}

class _ProfileDetailViewState extends State<ProfileDetailView> {
  late MatrimonialProfile _profile;
  bool _openingBiodata = false;

  @override
  void initState() {
    super.initState();
    _profile = widget.profile;
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final detail = await MatrimonialStore.instance.loadDetail(widget.profile.id);
    if (!mounted || detail == null) return;
    setState(() {
      _profile = widget.profile.copyWith(
        photoUrl: detail.photoUrl.isNotEmpty ? detail.photoUrl : widget.profile.photoUrl,
        biodataUrl: detail.biodataUrl.isNotEmpty ? detail.biodataUrl : widget.profile.biodataUrl,
        about: detail.about.isNotEmpty ? detail.about : widget.profile.about,
        mobile: detail.mobile.isNotEmpty ? detail.mobile : widget.profile.mobile,
      );
    });
  }

  Future<void> _viewBiodata() async {
    setState(() => _openingBiodata = true);
    await MatrimonialMediaViewer.viewBiodata(context, _profile.biodataUrl);
    if (mounted) setState(() => _openingBiodata = false);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: MatrimonialStore.instance,
      builder: (context, _) {
        final store = MatrimonialStore.instance;
        final profile = _profile;
        final shortlisted = store.isShortlisted(profile);
        final sent = store.interestSent(profile);
        final subtitle = [
          if (profile.age > 0) '${profile.age} yrs',
          if (profile.city.trim().isNotEmpty) profile.city,
          if (profile.occupation.trim().isNotEmpty) profile.occupation,
        ].join(' · ');
        return MatrimonialScaffold(
          title: 'Profile',
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              MatrimonialProfileHeader(
                name: profile.name,
                photoPath: profile.photoUrl,
                subtitle: subtitle,
                onPhotoTap: profile.photoUrl.trim().isEmpty
                    ? null
                    : () => MatrimonialMediaViewer.viewPhoto(context, profile.photoUrl),
              ),
              if (profile.about.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: MatrimonialColors.border),
                    boxShadow: MatrimonialColors.cardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('About', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      const SizedBox(height: 8),
                      Text(profile.about, style: const TextStyle(height: 1.4, fontSize: 13)),
                    ],
                  ),
                ),
              ],
              MatrimonialInfoSection(
                title: 'Profile details',
                icon: Icons.badge_outlined,
                rows: [
                  MatrimonialInfoRow(label: 'Gender', value: profile.gender),
                  MatrimonialInfoRow(label: 'Height', value: profile.height),
                  MatrimonialInfoRow(label: 'Education', value: profile.education),
                  MatrimonialInfoRow(label: 'Occupation', value: profile.occupation),
                  MatrimonialInfoRow(label: 'Zone', value: profile.zone),
                  MatrimonialInfoRow(label: 'City', value: profile.city),
                  MatrimonialInfoRow(label: 'Mobile', value: profile.mobile),
                ],
              ),
            ],
          ),
          bottom: MatrimonialBottomBar(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                MatrimonialMediaActions(
                  showPhoto: profile.photoUrl.trim().isNotEmpty,
                  showBiodata: profile.biodataUrl.trim().isNotEmpty,
                  biodataBusy: _openingBiodata,
                  onViewPhoto: () => MatrimonialMediaViewer.viewPhoto(context, profile.photoUrl),
                  onViewBiodata: _viewBiodata,
                ),
                if (profile.photoUrl.trim().isNotEmpty || profile.biodataUrl.trim().isNotEmpty)
                  const SizedBox(height: 10),
                Row(
                  children: [
                    if (!sent) ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => store.toggleShortlist(profile),
                          icon: Icon(shortlisted ? Icons.favorite : Icons.favorite_border),
                          label: Text(shortlisted ? 'Shortlisted' : 'Shortlist'),
                          style: MatrimonialColors.outlineButton,
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: sent
                            ? null
                            : () async {
                                await store.sendInterest(profile);
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Interest sent to ${profile.name}'),
                                    backgroundColor: MatrimonialColors.success,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                        icon: const Icon(Icons.send_outlined, size: 18),
                        label: Text(sent ? 'Sent' : 'Send interest'),
                        style: MatrimonialColors.primaryButton,
                      ),
                    ),
                    if (sent) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            await store.hideProfile(profile);
                            if (!context.mounted) return;
                            Navigator.pop(context);
                          },
                          style: MatrimonialColors.outlineButton,
                          child: const Text('Not Suitable'),
                        ),
                      ),
                    ],
                  ],
                ),
                if (!sent) ...[
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: () async {
                      await store.hideProfile(profile);
                      if (!context.mounted) return;
                      Navigator.pop(context);
                    },
                    style: TextButton.styleFrom(foregroundColor: MatrimonialColors.muted),
                    child: const Text('Not Suitable'),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

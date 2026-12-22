import 'package:flutter/material.dart';
import 'package:mpm/view/Matrimonial/matrimonial_preferences_view.dart';
import 'package:mpm/view/Matrimonial/matrimonial_store.dart';
import 'package:mpm/view/Matrimonial/matrimonial_theme.dart';

class BrowseProfilesView extends StatefulWidget {
  const BrowseProfilesView({super.key});

  @override
  State<BrowseProfilesView> createState() => _BrowseProfilesViewState();
}

class _BrowseProfilesViewState extends State<BrowseProfilesView> {
  final TextEditingController _search = TextEditingController();
  final TextEditingController _ageMin = TextEditingController();
  final TextEditingController _ageMax = TextEditingController();
  final TextEditingController _college = TextEditingController();
  final TextEditingController _maternal = TextEditingController();
  final TextEditingController _paternal = TextEditingController();
  String _gender = 'All';
  String _handicap = 'any';
  bool _businessOnly = false;
  bool _requireCollege = false;

  @override
  void initState() {
    super.initState();
    _runSearch();
  }

  @override
  void dispose() {
    _search.dispose();
    _ageMin.dispose();
    _ageMax.dispose();
    _college.dispose();
    _maternal.dispose();
    _paternal.dispose();
    super.dispose();
  }

  Map<String, dynamic> get _filters {
    return {
      'q': _search.text.trim(),
      if (_gender == 'Female') 'profile_type': 'bride',
      if (_gender == 'Male') 'profile_type': 'groom',
      if (_ageMin.text.trim().isNotEmpty) 'age_min': _ageMin.text.trim(),
      if (_ageMax.text.trim().isNotEmpty) 'age_max': _ageMax.text.trim(),
      if (_college.text.trim().isNotEmpty) 'college_name': _college.text.trim(),
      if (_maternal.text.trim().isNotEmpty) 'maternal_surname': _maternal.text.trim(),
      if (_paternal.text.trim().isNotEmpty) 'paternal_text': _paternal.text.trim(),
      'handicap_filter': _handicap,
      if (_businessOnly) 'business_only': '1',
      if (_requireCollege) 'require_college_name': '1',
    };
  }

  Future<void> _runSearch() {
    return MatrimonialStore.instance.search(_filters);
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
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MatrimonialPreferencesView()),
                );
              },
            ),
          ],
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  controller: _search,
                  onSubmitted: (_) => _runSearch(),
                  decoration: matrimonialFieldDecoration('Search', hint: 'Name, city or work').copyWith(
                    prefixIcon: const Icon(Icons.search, color: MatrimonialColors.primary),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.filter_list),
                      onPressed: _openFilters,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final label in const ['All', 'Female', 'Male'])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(label == 'Female' ? 'Bride' : label == 'Male' ? 'Groom' : label),
                          selected: _gender == label,
                          selectedColor: MatrimonialColors.primaryTint,
                          labelStyle: TextStyle(
                            color: _gender == label ? MatrimonialColors.primaryText : MatrimonialColors.muted,
                            fontWeight: FontWeight.w600,
                          ),
                          side: const BorderSide(color: MatrimonialColors.border),
                          onSelected: (_) {
                            setState(() => _gender = label);
                            _runSearch();
                          },
                        ),
                      ),
                  ],
                ),
              ),
              if (store.gateMessage != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Text(store.gateMessage!, style: const TextStyle(color: MatrimonialColors.muted)),
                ),
              Expanded(
                child: profiles.isEmpty
                    ? const Center(
                        child: Text(
                          'No profiles match this search',
                          style: TextStyle(color: MatrimonialColors.muted),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: profiles.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final profile = profiles[index];
                          return _ProfileCard(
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

  Future<void> _openFilters() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: _ageMin, decoration: matrimonialFieldDecoration('Age from'), keyboardType: TextInputType.number),
              const SizedBox(height: 8),
              TextField(controller: _ageMax, decoration: matrimonialFieldDecoration('Age to'), keyboardType: TextInputType.number),
              const SizedBox(height: 8),
              TextField(controller: _college, decoration: matrimonialFieldDecoration('College')),
              const SizedBox(height: 8),
              TextField(controller: _maternal, decoration: matrimonialFieldDecoration('Maternal surname')),
              const SizedBox(height: 8),
              TextField(controller: _paternal, decoration: matrimonialFieldDecoration('Paternal surname / place')),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _requireCollege,
                onChanged: (value) => setState(() => _requireCollege = value),
                title: const Text('Require college name'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _businessOnly,
                onChanged: (value) => setState(() => _businessOnly = value),
                title: const Text('Business only'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.pop(context);
                  _runSearch();
                },
                child: const Text('Apply filters'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.profile, required this.onTap});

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
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: MatrimonialColors.primaryTint,
                child: Text(
                  profile.name.isEmpty ? '?' : profile.name.substring(0, 1),
                  style: const TextStyle(
                    color: MatrimonialColors.primaryText,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profile.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(
                      '${profile.age} yrs · ${profile.height} · ${profile.education}',
                      style: const TextStyle(color: MatrimonialColors.muted, fontSize: 12),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${profile.occupation} · ${profile.city}',
                      style: const TextStyle(fontSize: 12, color: MatrimonialColors.text),
                    ),
                    if (profile.mobile.isNotEmpty)
                      Text(profile.mobile, style: const TextStyle(fontSize: 12, color: MatrimonialColors.primaryText)),
                  ],
                ),
              ),
              if (store.isShortlisted(profile))
                const Icon(Icons.favorite, color: Color(0xFFB45309), size: 18),
              const Icon(Icons.chevron_right, color: MatrimonialColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileDetailView extends StatelessWidget {
  const ProfileDetailView({super.key, required this.profile});

  final MatrimonialProfile profile;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: MatrimonialStore.instance,
      builder: (context, _) {
        final store = MatrimonialStore.instance;
        final shortlisted = store.isShortlisted(profile);
        final sent = store.interestSent(profile);
        return MatrimonialScaffold(
          title: 'Profile',
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: MatrimonialColors.primaryTint,
                      child: Text(
                        profile.name.isEmpty ? '?' : profile.name.substring(0, 1),
                        style: const TextStyle(
                          color: MatrimonialColors.primaryText,
                          fontWeight: FontWeight.w700,
                          fontSize: 28,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(profile.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(
                      '${profile.age} yrs · ${profile.city}',
                      style: const TextStyle(color: MatrimonialColors.muted),
                    ),
                    const SizedBox(height: 12),
                    Text(profile.about, textAlign: TextAlign.center, style: const TextStyle(height: 1.4)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _info('Gender', profile.gender),
              _info('Height', profile.height),
              _info('Education', profile.education),
              _info('Occupation', profile.occupation),
              _info('Zone', profile.zone),
              _info('City', profile.city),
              if (profile.mobile.isNotEmpty) _info('Mobile', profile.mobile),
            ],
          ),
          bottom: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      if (!sent) ...[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => store.toggleShortlist(profile),
                            icon: Icon(shortlisted ? Icons.favorite : Icons.favorite_border),
                            label: Text(shortlisted ? 'Shortlisted' : 'Shortlist'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFB45309),
                              side: const BorderSide(color: Color(0xFFB45309)),
                              minimumSize: const Size.fromHeight(48),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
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
                                      backgroundColor: const Color(0xFF1B8A4A),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                                },
                          icon: const Icon(Icons.send_outlined, size: 18),
                          label: Text(sent ? 'Sent' : 'Send interest'),
                          style: FilledButton.styleFrom(
                            backgroundColor: MatrimonialColors.primary,
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () async {
                      await store.hideProfile(profile);
                      if (!context.mounted) return;
                      Navigator.pop(context);
                    },
                    child: const Text('Not Suitable'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _info(String label, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: MatrimonialColors.muted))),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

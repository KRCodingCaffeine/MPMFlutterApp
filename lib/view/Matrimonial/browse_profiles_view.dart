import 'package:flutter/material.dart';
import 'package:mpm/view/Matrimonial/matrimonial_store.dart';
import 'package:mpm/view/Matrimonial/matrimonial_theme.dart';

class BrowseProfilesView extends StatefulWidget {
  const BrowseProfilesView({super.key});

  @override
  State<BrowseProfilesView> createState() => _BrowseProfilesViewState();
}

class _BrowseProfilesViewState extends State<BrowseProfilesView> {
  final TextEditingController _search = TextEditingController();
  String _gender = 'All';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<MatrimonialProfile> get _visible {
    final query = _search.text.trim().toLowerCase();
    return MatrimonialStore.profiles.where((profile) {
      final matchesGender = _gender == 'All' || profile.gender == _gender;
      final matchesQuery = query.isEmpty ||
          profile.name.toLowerCase().contains(query) ||
          profile.city.toLowerCase().contains(query) ||
          profile.zone.toLowerCase().contains(query) ||
          profile.occupation.toLowerCase().contains(query);
      return matchesGender && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: MatrimonialStore.instance,
      builder: (context, _) {
        final profiles = _visible;
        return MatrimonialScaffold(
          title: 'Browse profiles',
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: matrimonialFieldDecoration('Search', hint: 'Name, city, zone or work').copyWith(
                    prefixIcon: const Icon(Icons.search, color: MatrimonialColors.primary),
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
                          onSelected: (_) => setState(() => _gender = label),
                        ),
                      ),
                  ],
                ),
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
                  profile.name.substring(0, 1),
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
                      '${profile.occupation} · ${profile.zone}',
                      style: const TextStyle(fontSize: 12, color: MatrimonialColors.text),
                    ),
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
                        profile.name.substring(0, 1),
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
            ],
          ),
          bottom: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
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
                          : () {
                              store.sendInterest(profile);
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
            ),
          ),
        );
      },
    );
  }

  Widget _info(String label, String value) {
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

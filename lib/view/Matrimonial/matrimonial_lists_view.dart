import 'package:flutter/material.dart';
import 'package:mpm/view/Matrimonial/browse_profiles_view.dart';
import 'package:mpm/view/Matrimonial/matrimonial_store.dart';
import 'package:mpm/view/Matrimonial/matrimonial_theme.dart';

enum MatrimonialListKind { received, sent, shortlisted, notSuitable }

class MatrimonialListsView extends StatefulWidget {
  const MatrimonialListsView({super.key, required this.kind});

  final MatrimonialListKind kind;

  @override
  State<MatrimonialListsView> createState() => _MatrimonialListsViewState();
}

class _MatrimonialListsViewState extends State<MatrimonialListsView> {
  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final store = MatrimonialStore.instance;
    if (store.loggedInMemberId.isEmpty) {
      await store.refresh();
    } else {
      await store.resolveDiscoveryActor();
      await store.loadLists();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: MatrimonialStore.instance,
      builder: (context, _) {
        final store = MatrimonialStore.instance;
        final profiles = switch (widget.kind) {
          MatrimonialListKind.received => store.receivedInterests,
          MatrimonialListKind.sent => store.sentInterests,
          MatrimonialListKind.shortlisted => store.shortlisted,
          MatrimonialListKind.notSuitable => store.notSuitable,
        };
        final title = switch (widget.kind) {
          MatrimonialListKind.received => 'Interests received',
          MatrimonialListKind.sent => 'Interests sent',
          MatrimonialListKind.shortlisted => 'Shortlisted',
          MatrimonialListKind.notSuitable => 'Not Suitable',
        };
        final empty = switch (widget.kind) {
          MatrimonialListKind.received => 'Interests from other members will appear here.',
          MatrimonialListKind.sent => 'Profiles you send an interest to will appear here.',
          MatrimonialListKind.shortlisted => 'Profiles you shortlist will appear here.',
          MatrimonialListKind.notSuitable => 'Profiles you mark Not Suitable will appear here. You can undo.',
        };
        final icon = switch (widget.kind) {
          MatrimonialListKind.received => Icons.mail_outline,
          MatrimonialListKind.sent => Icons.send_outlined,
          MatrimonialListKind.shortlisted => Icons.favorite_border,
          MatrimonialListKind.notSuitable => Icons.block_outlined,
        };

        return MatrimonialScaffold(
          title: title,
          body: profiles.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          height: 72,
                          width: 72,
                          decoration: const BoxDecoration(
                            color: MatrimonialColors.primaryTint,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(icon, color: MatrimonialColors.primary, size: 32),
                        ),
                        const SizedBox(height: 16),
                        Text(empty, textAlign: TextAlign.center, style: const TextStyle(color: MatrimonialColors.muted, height: 1.4)),
                      ],
                    ),
                  ),
                )
              : widget.kind == MatrimonialListKind.notSuitable
                  ? ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: profiles.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final profile = profiles[index];
                        return Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          child: ListTile(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            leading: CircleAvatar(
                              backgroundColor: MatrimonialColors.primaryTint,
                              child: Text(
                                profile.name.isEmpty ? '?' : profile.name.substring(0, 1),
                                style: const TextStyle(color: MatrimonialColors.primaryText, fontWeight: FontWeight.w700),
                              ),
                            ),
                            title: Text(profile.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: Text('${profile.age} yrs · ${profile.city}'),
                            trailing: TextButton(
                              onPressed: () => store.hideProfile(profile, undo: true),
                              style: TextButton.styleFrom(foregroundColor: MatrimonialColors.primary),
                              child: const Text('Undo'),
                            ),
                          ),
                        );
                      },
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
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
                              MaterialPageRoute(builder: (_) => ProfileDetailView(profile: profile)),
                            );
                          },
                        );
                      },
                    ),
        );
      },
    );
  }
}

class MatrimonialPrivacyView extends StatelessWidget {
  const MatrimonialPrivacyView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: MatrimonialStore.instance,
      builder: (context, _) {
        final privacy = MatrimonialStore.instance.privacy;
        return MatrimonialScaffold(
          title: 'Privacy',
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _switchTile(
                title: 'Show my photo',
                subtitle: 'Other members can see the photo on your biodata',
                value: privacy.showPhoto,
                onChanged: (value) => MatrimonialStore.instance.updatePrivacy(showPhoto: value),
              ),
              _switchTile(
                title: 'Show my mobile number',
                subtitle: 'Eligible searchers see your mobile when this is on. Interest does not have to be accepted.',
                value: privacy.showMobile,
                onChanged: (value) => MatrimonialStore.instance.updatePrivacy(showMobile: value),
              ),
              _switchTile(
                title: 'Mandal members only',
                subtitle: 'Your profile stays inside the logged-in mandal',
                value: privacy.membersOnly,
                onChanged: null,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: MatrimonialColors.primaryTint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lock_outline, color: MatrimonialColors.primaryText, size: 18),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Profiles are visible only to logged-in mandal members.',
                        style: TextStyle(color: MatrimonialColors.primaryText, fontSize: 13, height: 1.35),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _switchTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool>? onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MatrimonialColors.border),
        boxShadow: MatrimonialColors.cardShadow,
      ),
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        activeTrackColor: MatrimonialColors.primary,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        subtitle: Text(subtitle, style: const TextStyle(color: MatrimonialColors.muted, fontSize: 12)),
      ),
    );
  }
}

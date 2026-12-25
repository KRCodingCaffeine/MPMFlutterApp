import 'package:flutter/material.dart';
import 'package:mpm/view/Matrimonial/browse_profiles_view.dart';
import 'package:mpm/view/Matrimonial/matrimonial_lists_view.dart';
import 'package:mpm/view/Matrimonial/matrimonial_preferences_view.dart';
import 'package:mpm/view/Matrimonial/matrimonial_store.dart';
import 'package:mpm/view/Matrimonial/matrimonial_theme.dart';
import 'package:mpm/view/Matrimonial/my_biodata_view.dart';

class MatrimonialHomeView extends StatefulWidget {
  const MatrimonialHomeView({super.key});

  @override
  State<MatrimonialHomeView> createState() => _MatrimonialHomeViewState();
}

class _MatrimonialHomeViewState extends State<MatrimonialHomeView> {
  @override
  void initState() {
    super.initState();
    MatrimonialStore.instance.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: MatrimonialStore.instance,
      builder: (context, _) {
        final store = MatrimonialStore.instance;
        return MatrimonialScaffold(
          title: 'Matrimonial',
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              if (!store.eligible && store.error == null && !store.loading)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Matrimonial is available to activated mandal members.',
                    style: TextStyle(color: MatrimonialColors.muted, height: 1.4),
                  ),
                ),
              _ActionCard(
                icon: Icons.search,
                iconColor: MatrimonialColors.primary,
                iconBackground: MatrimonialColors.primaryTint,
                title: 'Browse profiles',
                subtitle: store.eligible ? 'Find a match in the mandal' : 'Complete and publish biodata to search',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BrowseProfilesView()),
                  );
                },
              ),
              const SizedBox(height: 12),
              _ActionCard(
                icon: Icons.assignment_ind_outlined,
                iconColor: MatrimonialColors.primaryText,
                iconBackground: MatrimonialColors.primaryTint,
                title: 'My biodata',
                subtitle: 'Status: ${store.statusLabel}',
                trailing: _StatusBadge(status: store.status),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MyBiodataView()),
                  );
                },
              ),
              const SizedBox(height: 20),
              const Text(
                'Quick actions',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: MatrimonialColors.text,
                ),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.65,
                children: [
                  _QuickAction(
                    icon: Icons.mail_outline,
                    label: 'Interests received',
                    count: store.receivedInterests.length,
                    onTap: () { _openList(context, MatrimonialListKind.received); },
                  ),
                  _QuickAction(
                    icon: Icons.send_outlined,
                    label: 'Interests sent',
                    count: store.sentInterests.length,
                    onTap: () { _openList(context, MatrimonialListKind.sent); },
                  ),
                  _QuickAction(
                    icon: Icons.favorite_border,
                    label: 'Shortlisted',
                    count: store.shortlisted.length,
                    onTap: () { _openList(context, MatrimonialListKind.shortlisted); },
                  ),
                  _QuickAction(
                    icon: Icons.block_outlined,
                    label: 'Not Suitable',
                    count: store.notSuitable.length,
                    onTap: () { _openList(context, MatrimonialListKind.notSuitable); },
                  ),
                  _QuickAction(
                    icon: Icons.tune,
                    label: 'Preferences',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MatrimonialPreferencesView()),
                      );
                    },
                  ),
                  _QuickAction(
                    icon: Icons.shield_outlined,
                    label: 'Privacy',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MatrimonialPrivacyView()),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openList(BuildContext context, MatrimonialListKind kind) async {
    await MatrimonialStore.instance.loadLists();
    if (!context.mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MatrimonialListsView(kind: kind)),
    );
    await MatrimonialStore.instance.loadLists();
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 0,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: MatrimonialColors.border),
            boxShadow: MatrimonialColors.cardShadow,
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                height: 46,
                width: 46,
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 13, color: MatrimonialColors.muted),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                trailing!,
                const SizedBox(width: 6),
              ],
              const Icon(Icons.chevron_right, color: MatrimonialColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final BiodataStatus status;

  @override
  Widget build(BuildContext context) {
    late final Color background;
    late final Color foreground;
    switch (status) {
      case BiodataStatus.live:
        background = MatrimonialColors.primaryTint;
        foreground = MatrimonialColors.primaryText;
      case BiodataStatus.draft:
        background = MatrimonialColors.accentTint;
        foreground = MatrimonialColors.primary;
      case BiodataStatus.notCreated:
        background = const Color(0xFFF3F4F6);
        foreground = MatrimonialColors.muted;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        MatrimonialStore.instance.statusLabel,
        style: TextStyle(color: foreground, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.count = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: MatrimonialColors.border),
            boxShadow: MatrimonialColors.cardShadow,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                height: 36,
                width: 36,
                decoration: BoxDecoration(
                  color: MatrimonialColors.primaryTint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: MatrimonialColors.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, height: 1.2),
                ),
              ),
              if (count > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: MatrimonialColors.accentTint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$count',
                    style: const TextStyle(
                      color: MatrimonialColors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

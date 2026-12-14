import 'package:flutter/material.dart';

import '../i18n.dart';
import '../session.dart';
import '../widgets/ui.dart';
import '../widgets/update_card.dart';

/// Account, app language, version and updates, and signing out.
class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  bool _checking = false;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final session = SessionScope.of(context);
    final user = session.user!;
    final company = session.company!;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.tabMore, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          SectionCard(
            child: Row(
              children: [
                Avatar(user.name, size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        user.email,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(color: context.semantic.foregroundMuted),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s.isAr ? company.nameAr : company.name,
                        style: TextStyle(color: context.accent.accentText, fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const UpdateCard(),
          if (session.update != null) const SizedBox(height: 16),
          SectionCard(
            title: s.appLanguage,
            icon: Icons.translate,
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'ar', label: Text('العربية')),
                ButtonSegment(value: 'en', label: Text('English')),
              ],
              selected: {session.language},
              showSelectedIcon: false,
              onSelectionChanged: (v) => session.setLanguage(v.first),
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(s.appVersion),
                  trailing: Text(session.version, textDirection: TextDirection.ltr),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.system_update_outlined),
                  title: Text(s.checkUpdates),
                  trailing: _checking
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.chevron_right),
                  onTap: _checking
                      ? null
                      : () async {
                          setState(() => _checking = true);
                          final found = await session.checkForUpdate();
                          if (!context.mounted) return;
                          setState(() => _checking = false);
                          if (!found) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.upToDate)));
                          }
                        },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.logout, color: context.semantic.danger),
                  title: Text(s.signOut, style: TextStyle(color: context.semantic.danger)),
                  onTap: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(s.signOutConfirm),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(s.cancel)),
                          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(s.signOut)),
                        ],
                      ),
                    );
                    if (ok == true) await session.logout();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

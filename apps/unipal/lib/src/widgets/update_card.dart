import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../i18n.dart';
import '../session.dart';
import 'ui.dart';

/// Shown when the hub has a newer build than this one. Download opens the signed link in the browser,
/// which hands the APK to Android's installer.
class UpdateCard extends StatelessWidget {
  const UpdateCard({super.key});

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final update = session.update;
    if (update == null) return const SizedBox.shrink();
    final s = context.s;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.accent.accentSubtle,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.accent.accent.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.system_update_outlined, color: context.accent.accentText, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.updateAvailable(update.version), style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(s.updateLine, style: TextStyle(fontSize: 12.5, color: context.semantic.foregroundMuted)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () async {
              // The link is signed for a short time, so ask for a fresh one right before opening it.
              await session.checkForUpdate();
              final url = session.update?.downloadUrl ?? update.downloadUrl;
              await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
            },
            style: FilledButton.styleFrom(
              backgroundColor: context.accent.accent,
              foregroundColor: context.accent.accentForeground,
            ),
            child: Text(s.download),
          ),
        ],
      ),
    );
  }
}

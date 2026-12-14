import 'package:flutter/material.dart';
import 'package:unipal_api/unipal_api.dart';
import 'package:unipal_brand/unipal_brand.dart';
import 'package:url_launcher/url_launcher.dart';

import '../i18n.dart';

/// Brand colors that Material's ColorScheme has no slot for: success, warning, danger and the accent tints.
extension BrandColors on BuildContext {
  UnipalSemanticColors get semantic => Theme.of(this).extension<UnipalAccent>()!.semantic;
  UnipalBrandColors get accent => Theme.of(this).extension<UnipalAccent>()!.colors;
}

/// Initials on a tinted circle. The tint is picked from the name, so a person keeps the same one.
class Avatar extends StatelessWidget {
  const Avatar(this.name, {super.key, this.size = 40});

  final String? name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final words = (name ?? '?').trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    // Two Latin initials (AL), one Arabic letter: joined Arabic initials read as a word.
    final arabic = words.isNotEmpty && RegExp(r'[\u0600-\u06FF]').hasMatch(words.first);
    final initials = words.isEmpty
        ? '?'
        : words.length == 1 || arabic
        ? words.first.characters.first
        : '${words[0].characters.first}${words[1].characters.first}';
    final accent = (name ?? '').codeUnits.fold(0, (a, b) => a + b).isEven;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: accent ? context.accent.accentSubtle : context.semantic.surface,
      ),
      child: Text(
        initials.toUpperCase(),
        style: TextStyle(
          fontSize: size * 0.34,
          fontWeight: FontWeight.w700,
          color: accent ? context.accent.accentText : context.semantic.foregroundMuted,
        ),
      ),
    );
  }
}

/// A small rounded label with a tint.
class Pill extends StatelessWidget {
  const Pill(this.label, {super.key, required this.color, this.solid = false, this.icon, this.dot = false});

  final String label;
  final Color color;
  final bool solid;
  final IconData? icon;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final fg = solid ? context.accent.accentForeground : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: solid ? color : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          if (icon != null) ...[Icon(icon, size: 13, color: fg), const SizedBox(width: 4)],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: fg, height: 1.2),
            ),
          ),
        ],
      ),
    );
  }
}

class StagePill extends StatelessWidget {
  const StagePill(this.stage, {super.key});

  final String stage;

  @override
  Widget build(BuildContext context) {
    final s = context.semantic;
    final (color, solid) = switch (stage) {
      'won' => (s.success, false),
      'lost' || 'excluded' => (s.danger, false),
      'paused' || 'ghosted' => (s.warning, false),
      'negotiation' || 'verbal_commit' => (context.accent.accent, true),
      'new' => (s.foregroundMuted, false),
      _ => (context.accent.accentText, false),
    };
    return Pill(context.s.stage(stage), color: color, solid: solid, dot: true);
  }
}

/// Overdue in red, today in amber, later dates muted.
class DueChip extends StatelessWidget {
  const DueChip(this.date, {super.key});

  final DateTime? date;

  @override
  Widget build(BuildContext context) {
    final d = date;
    if (d == null) return const SizedBox.shrink();
    final days = dateOnly(d).difference(dateOnly(DateTime.now())).inDays;
    final color = days < 0
        ? context.semantic.danger
        : days == 0
        ? context.semantic.warning
        : context.semantic.foregroundMuted;
    return Pill(context.s.due(d), color: color, icon: Icons.event_outlined);
  }
}

/// A white rounded card with an optional title row.
class SectionCard extends StatelessWidget {
  const SectionCard({super.key, this.title, this.icon, this.action, required this.child, this.padding});

  final String? title;
  final IconData? icon;
  final Widget? action;
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.semantic.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: context.semantic.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 8, 6),
              child: Row(
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20, color: context.accent.accentText),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      title!,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  ?action,
                ],
              ),
            ),
          Padding(padding: padding ?? const EdgeInsets.all(16), child: child),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.line});

  final IconData icon;
  final String title;
  final String? line;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(color: context.accent.accentSubtle, shape: BoxShape.circle),
            child: Icon(icon, size: 30, color: context.accent.accentText),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (line != null) ...[
            const SizedBox(height: 4),
            Text(
              line!,
              textAlign: TextAlign.center,
              style: TextStyle(color: context.semantic.foregroundMuted),
            ),
          ],
        ],
      ),
    );
  }
}

/// Opens WhatsApp, the dialer or the mail app.
abstract final class Contact {
  static Future<bool> whatsapp(String phone) => launchUrl(
    Uri.parse('https://wa.me/${phone.replaceAll(RegExp(r'\D'), '')}'),
    mode: LaunchMode.externalApplication,
  );

  static Future<bool> call(String phone) => launchUrl(Uri(scheme: 'tel', path: phone));

  static Future<bool> email(String address) => launchUrl(Uri(scheme: 'mailto', path: address));
}

/// Round WhatsApp and call buttons for list rows.
class ContactButtons extends StatelessWidget {
  const ContactButtons(this.phone, {super.key});

  final String? phone;

  @override
  Widget build(BuildContext context) {
    final p = phone;
    if (p == null || p.isEmpty) return const SizedBox.shrink();
    final s = context.s;
    Widget button(IconData icon, String tip, VoidCallback onTap, Color color) => IconButton.outlined(
      tooltip: tip,
      onPressed: onTap,
      icon: Icon(icon, size: 18, color: color),
      style: IconButton.styleFrom(
        minimumSize: const Size(38, 38),
        fixedSize: const Size(38, 38),
        side: BorderSide(color: context.semantic.border),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        button(Icons.chat_outlined, s.whatsapp, () => Contact.whatsapp(p), context.semantic.success),
        const SizedBox(width: 6),
        button(Icons.call_outlined, s.call, () => Contact.call(p), context.semantic.foreground),
      ],
    );
  }
}

/// One lead in a list: avatar, name, owner and last contact, stage and follow-up, contact buttons.
class LeadTile extends StatelessWidget {
  const LeadTile(this.lead, {super.key, required this.onTap});

  final Lead lead;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final muted = context.semantic.foregroundMuted;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 12, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Avatar(lead.displayName),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          lead.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                        ),
                      ),
                      if (lead.isVic) ...[
                        const SizedBox(width: 4),
                        Icon(Icons.star_rounded, size: 16, color: context.semantic.warning),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${lead.owner?.name ?? s.unassigned} · ${s.lastContact(lead.daysSinceLastContact)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.5, color: muted),
                  ),
                  if (lead.nextAction case final next? when next.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      next,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12.5, color: context.semantic.foreground),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(spacing: 6, runSpacing: 6, children: [StagePill(lead.stage), DueChip(lead.nextFollowUpOn)]),
                ],
              ),
            ),
            const SizedBox(width: 8),
            ContactButtons(lead.phone),
          ],
        ),
      ),
    );
  }
}

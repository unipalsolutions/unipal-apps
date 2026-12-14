import 'package:flutter/material.dart';
import 'package:unipal_api/unipal_api.dart';

import '../i18n.dart';
import '../session.dart';
import '../widgets/async_view.dart';
import '../widgets/ui.dart';
import 'lead_sheets.dart';

/// One lead: who they are, how to reach them, what happens next, and every contact so far.
class LeadScreen extends StatefulWidget {
  const LeadScreen({super.key, required this.id});

  final String id;

  @override
  State<LeadScreen> createState() => _LeadScreenState();
}

class _LeadScreenState extends State<LeadScreen> {
  final _view = GlobalKey<AsyncViewState<Lead>>();

  Future<void> _log(Lead lead, {String type = 'whatsapp'}) async {
    if (await showLogContactSheet(context, lead, type: type)) {
      if (mounted) _toast(context.s.contactLogged);
      await _view.currentState?.reload();
    }
  }

  void _toast(String text, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), action: action, behavior: SnackBarBehavior.floating));
  }

  /// After WhatsApp or a call, offer to log it: that is the moment people remember to.
  Future<void> _reach(Lead lead, String type, Future<bool> Function() open) async {
    final canManage = SessionScope.of(context).company!.can('crm.manage');
    await open();
    if (!mounted || !canManage) return;
    _toast(
      context.s.logThis,
      action: SnackBarAction(
        label: context.s.logContact,
        onPressed: () => _log(lead, type: type),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final company = session.company!;
    final canManage = company.can('crm.manage');
    final s = context.s;

    return Scaffold(
      appBar: AppBar(),
      body: AsyncView<Lead>(
        key: _view,
        load: () => session.guard((api) => api.lead(company.slug, widget.id)),
        builder: (context, lead, reload) {
          final muted = context.semantic.foregroundMuted;
          final text = Theme.of(context).textTheme;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
            children: [
              // Who.
              Row(
                children: [
                  Avatar(lead.displayName, size: 60),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(lead.displayName, style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                        if (lead.organizationName != null && lead.contactName != lead.organizationName)
                          Text(lead.contactName, style: TextStyle(color: muted)),
                        Text(lead.reference, style: TextStyle(color: muted, fontSize: 12.5)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  StagePill(lead.stage),
                  if (lead.isVic) Pill('VIC', color: context.semantic.warning, icon: Icons.star_rounded),
                  if (lead.dataQuality == 'incomplete') Pill(s.incomplete, color: context.semantic.warning),
                ],
              ),
              const SizedBox(height: 16),

              // Reach them.
              Row(
                children: [
                  if (lead.phone case final phone? when phone.isNotEmpty) ...[
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _reach(lead, 'whatsapp', () => Contact.whatsapp(phone)),
                        style: FilledButton.styleFrom(
                          backgroundColor: context.semantic.success,
                          foregroundColor: context.semantic.surfaceRaised,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        icon: const Icon(Icons.chat_outlined, size: 20),
                        label: Text(s.whatsapp),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _reach(lead, 'call', () => Contact.call(phone)),
                        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                        icon: const Icon(Icons.call_outlined, size: 20),
                        label: Text(s.call),
                      ),
                    ),
                  ],
                  if (lead.email case final email? when email.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    IconButton.outlined(
                      tooltip: s.sendEmail,
                      onPressed: () => _reach(lead, 'email', () => Contact.email(email)),
                      style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
                      icon: const Icon(Icons.mail_outline),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),

              // Where it stands.
              SectionCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Fact(
                            s.nextFollowUp,
                            lead.nextFollowUpOn == null ? Text(s.none) : DueChip(lead.nextFollowUpOn),
                          ),
                          VerticalDivider(width: 1, color: context.semantic.border),
                          _Fact(s.lastContactLabel, Text(s.ago(lead.daysSinceLastContact))),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: context.semantic.border),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Fact(s.owner, Text(lead.owner?.name ?? s.unassigned)),
                          VerticalDivider(width: 1, color: context.semantic.border),
                          _Fact(s.proposalValue, Text(s.aed(lead.proposalValue), textDirection: TextDirection.ltr)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (lead.nextAction case final next? when next.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: context.accent.accentSubtle,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.flag_outlined, color: context.accent.accentText, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.nextStep,
                              style: TextStyle(
                                fontSize: 12,
                                color: context.accent.accentText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(next, style: const TextStyle(fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (canManage) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: FilledButton.icon(
                        onPressed: () => _log(lead),
                        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                        icon: const Icon(Icons.add_comment_outlined),
                        label: Text(s.logContact),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: OutlinedButton(
                        onPressed: () async {
                          if (await showStageSheet(context, lead)) {
                            _toast(s.stageChanged);
                            await reload();
                          }
                        },
                        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                        child: Text(s.changeStage, textAlign: TextAlign.center),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 20),

              // History.
              SectionCard(
                title: s.history,
                icon: Icons.forum_outlined,
                child: lead.activities.isEmpty
                    ? Text(s.noHistory, style: TextStyle(color: muted))
                    : Column(
                        children: [
                          for (final (i, a) in lead.activities.indexed)
                            _TimelineItem(activity: a, last: i == lead.activities.length - 1),
                        ],
                      ),
              ),
              const SizedBox(height: 16),

              // Details.
              SectionCard(
                title: s.details,
                icon: Icons.info_outline,
                child: Column(
                  children: [
                    _Row(s.contactPerson, lead.contactName),
                    _Row(s.phone, lead.phone, ltr: true),
                    _Row(s.email, lead.email, ltr: true),
                    _Row(s.source, [s.sourceLabel(lead.source), lead.sourceDetail].whereType<String>().join(' · ')),
                    _Row(s.services, lead.services.isEmpty ? null : lead.services.map(s.service).join('، ')),
                    _Row(s.language, lead.preferredLanguage == null ? null : s.languageName(lead.preferredLanguage!)),
                    _Row(s.industry, lead.industry),
                    _Row(s.inStage, s.daysInStage(lead.daysInStage)),
                  ],
                ),
              ),
              if (lead.message != null || lead.notes != null) ...[
                const SizedBox(height: 16),
                SectionCard(
                  title: s.notes,
                  icon: Icons.sticky_note_2_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (lead.message case final message?) ...[
                        Text(s.websiteMessage, style: TextStyle(fontSize: 12, color: muted)),
                        const SizedBox(height: 4),
                        Text(message),
                        if (lead.notes != null) const SizedBox(height: 12),
                      ],
                      if (lead.notes case final notes?) Text(notes, style: TextStyle(color: muted)),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 12, color: context.semantic.foregroundMuted)),
            const SizedBox(height: 6),
            DefaultTextStyle.merge(
              style: const TextStyle(fontWeight: FontWeight.w700),
              child: value,
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.ltr = false});

  final String label;
  final String? value;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: TextStyle(color: context.semantic.foregroundMuted)),
          ),
          Expanded(
            child: Text(
              value == null || value!.isEmpty ? context.s.none : value!,
              textDirection: ltr && value != null ? TextDirection.ltr : null,
              textAlign: TextAlign.start,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({required this.activity, required this.last});

  final LeadActivity activity;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final a = activity;
    final muted = context.semantic.foregroundMuted;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(color: context.accent.accentSubtle, shape: BoxShape.circle),
                child: Icon(activityIcons[a.type] ?? Icons.circle_outlined, size: 17, color: context.accent.accentText),
              ),
              if (!last) Expanded(child: Container(width: 1.5, color: context.semantic.border)),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : 18, top: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(s.activity(a.type), style: const TextStyle(fontWeight: FontWeight.w700)),
                      if (a.outcome case final o?) ...[const SizedBox(width: 6), Pill(s.outcomeLabel(o), color: muted)],
                    ],
                  ),
                  Text(
                    '${a.user?.name ?? s.none} · ${s.dateTime(a.occurredAt)}',
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  if (a.nextStep case final next? when next.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Icon(Icons.flag_outlined, size: 15, color: context.accent.accentText),
                        ),
                        const SizedBox(width: 6),
                        Expanded(child: Text(next)),
                      ],
                    ),
                  ],
                  if (a.notes case final notes? when notes.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(notes, style: TextStyle(color: muted)),
                  ],
                  if (a.nextFollowUpOn != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${s.followUpOn}: ${s.date(a.nextFollowUpOn)}',
                      style: TextStyle(fontSize: 12, color: context.accent.accentText),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

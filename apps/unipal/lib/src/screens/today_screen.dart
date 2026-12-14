import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:unipal_api/unipal_api.dart';

import '../i18n.dart';
import '../session.dart';
import '../widgets/async_view.dart';
import '../widgets/ui.dart';
import '../widgets/update_card.dart';

typedef _TodayData = ({Pipeline pipeline, Paged<Lead> due, bool mine});

/// The start screen: a greeting, the day's numbers, and the follow-ups due, the user's own first.
class TodayScreen extends StatelessWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final company = session.company!;
    final s = context.s;
    if (!company.can('crm.view')) return Center(child: Text(s.noPermission));

    return AsyncView<_TodayData>(
      load: () => session.guard((api) async {
        final results = await Future.wait([
          api.pipeline(company.slug),
          api.leads(company.slug, ownerId: 'me', followUpDue: true, sort: 'follow_up'),
        ]);
        final pipeline = results[0] as Pipeline;
        final mine = results[1] as Paged<Lead>;
        // Someone with no leads of their own (a manager) sees the team's instead.
        if (mine.total > 0 || pipeline.followUpsDue == 0) return (pipeline: pipeline, due: mine, mine: true);
        final team = await api.leads(company.slug, followUpDue: true, sort: 'follow_up');
        return (pipeline: pipeline, due: team, mine: false);
      }),
      builder: (context, data, reload) {
        final p = data.pipeline;
        final myDue = data.mine ? data.due.total : 0;
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            _Header(dueCount: myDue),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const UpdateCard(),
                  if (session.update != null) const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.55,
                    children: [
                      _Stat(
                        icon: Icons.event_available_outlined,
                        value: myDue,
                        label: s.myDue,
                        color: context.semantic.danger,
                        onTap: () => context.go('/leads?mine=1&due=1'),
                      ),
                      _Stat(
                        icon: Icons.groups_outlined,
                        value: p.followUpsDue,
                        label: s.teamDue,
                        color: context.accent.accentText,
                        onTap: () => context.go('/leads?due=1'),
                      ),
                      _Stat(
                        icon: Icons.schedule_outlined,
                        value: p.stale14,
                        label: s.staleLeads,
                        color: context.semantic.warning,
                      ),
                      _Stat(
                        icon: Icons.emoji_events_outlined,
                        value: p.wonLeads,
                        label: s.wonDeals,
                        color: context.semantic.success,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SectionCard(
                    title: data.mine ? s.myDueTitle : s.teamDueTitle,
                    icon: Icons.notifications_active_outlined,
                    padding: EdgeInsets.zero,
                    action: data.due.total > data.due.items.length
                        ? TextButton(
                            onPressed: () => context.go(data.mine ? '/leads?mine=1&due=1' : '/leads?due=1'),
                            child: Text('${s.seeAll} (${data.due.total})'),
                          )
                        : null,
                    child: data.due.items.isEmpty
                        ? EmptyState(icon: Icons.celebration_outlined, title: s.allCaughtUp, line: s.allCaughtUpLine)
                        : Column(
                            children: [
                              for (final (i, lead) in data.due.items.take(20).indexed) ...[
                                if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
                                LeadTile(
                                  lead,
                                  onTap: () async {
                                    await context.push('/lead/${lead.id}');
                                    await reload();
                                  },
                                ),
                              ],
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.dueCount});

  final int dueCount;

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final session = SessionScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final onHeader = scheme.onPrimary;
    return Container(
      padding: EdgeInsets.fromLTRB(20, MediaQuery.paddingOf(context).top + 16, 20, 24),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(s.longDate(now), style: TextStyle(color: onHeader.withValues(alpha: 0.65), fontSize: 13)),
              ),
              Avatar(session.user?.name, size: 36),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            s.greeting(now),
            style: TextStyle(color: context.accent.accent, fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 2),
          Text(
            session.user?.name ?? '',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: onHeader, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(s.dueSummary(dueCount), style: TextStyle(color: onHeader.withValues(alpha: 0.8), fontSize: 15)),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.value, required this.label, required this.color, this.onTap});

  final IconData icon;
  final int value;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.semantic.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: context.semantic.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 19, color: color),
                  ),
                  const Spacer(),
                  Text(
                    '$value',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: context.semantic.foreground),
                  ),
                ],
              ),
              Text(
                label,
                maxLines: 2,
                style: TextStyle(fontSize: 13, color: context.semantic.foregroundMuted, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

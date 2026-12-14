import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:unipal_api/unipal_api.dart';

import '../i18n.dart';
import '../session.dart';
import '../widgets/ui.dart';

/// All leads, newest first, or the due ones soonest first. Search, "mine", "due" and a stage filter;
/// the list loads 50 at a time as it scrolls.
class LeadsScreen extends StatefulWidget {
  const LeadsScreen({super.key, this.mine = false, this.due = false});

  final bool mine;
  final bool due;

  @override
  State<LeadsScreen> createState() => _LeadsScreenState();
}

class _LeadsScreenState extends State<LeadsScreen> {
  late bool _mine = widget.mine;
  late bool _due = widget.due;
  String? _stage;
  String _search = '';
  Timer? _debounce;

  final _scroll = ScrollController();
  final List<Lead> _items = [];
  int _page = 0;
  int _total = 0;
  bool _hasMore = true;
  bool _loading = false;
  Object? _error;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 600) _loadMore();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    _generation++;
    setState(() {
      _items.clear();
      _page = 0;
      _hasMore = true;
      _error = null;
      _loading = false;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    final generation = _generation;
    final session = SessionScope.of(context);
    setState(() => _loading = true);
    try {
      final page = await session.guard(
        (api) => api.leads(
          session.company!.slug,
          ownerId: _mine ? 'me' : null,
          followUpDue: _due,
          stage: _stage,
          search: _search.isEmpty ? null : _search,
          sort: _due ? 'follow_up' : null,
          page: _page + 1,
        ),
      );
      if (!mounted || generation != _generation) return;
      setState(() {
        _items.addAll(page.items);
        _page = page.page;
        _total = page.total;
        _hasMore = page.hasMore;
      });
    } catch (e) {
      if (mounted && generation == _generation) setState(() => _error = e);
    } finally {
      if (mounted && generation == _generation) setState(() => _loading = false);
    }
  }

  void _set(VoidCallback change) {
    setState(change);
    _refresh();
  }

  Future<void> _pickStage() async {
    final s = context.s;
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final stage in [null, ...leadStages])
              ListTile(
                leading: stage == null ? const Icon(Icons.all_inclusive) : StagePill(stage),
                title: stage == null ? Text(s.allStages) : null,
                trailing: _stage == stage ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(context, stage ?? ''),
              ),
          ],
        ),
      ),
    );
    if (picked != null) _set(() => _stage = picked.isEmpty ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final session = SessionScope.of(context);
    if (!session.company!.can('crm.view')) return Center(child: Text(s.noPermission));
    final canManage = session.company!.can('crm.manage');

    return Scaffold(
      appBar: AppBar(
        title: Text(s.leadsTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(112),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: s.searchHint,
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                  ),
                  onChanged: (v) {
                    _debounce?.cancel();
                    _debounce = Timer(const Duration(milliseconds: 400), () => _set(() => _search = v.trim()));
                  },
                ),
              ),
              SizedBox(
                height: 56,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  children: [
                    FilterChip(
                      avatar: const Icon(Icons.person_outline, size: 18),
                      label: Text(s.mine),
                      selected: _mine,
                      onSelected: (v) => _set(() => _mine = v),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      avatar: const Icon(Icons.event_outlined, size: 18),
                      label: Text(s.dueOnly),
                      selected: _due,
                      onSelected: (v) => _set(() => _due = v),
                    ),
                    const SizedBox(width: 8),
                    InputChip(
                      label: Text(_stage == null ? s.allStages : s.stage(_stage!)),
                      selected: _stage != null,
                      onPressed: _pickStage,
                      onDeleted: _stage == null ? null : () => _set(() => _stage = null),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      avatar: _stage == null ? const Icon(Icons.filter_list, size: 18) : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: () async {
                final created = await context.push<bool>('/lead/new');
                if (created == true) await _refresh();
              },
              backgroundColor: context.accent.accent,
              foregroundColor: context.accent.accentForeground,
              elevation: 2,
              icon: const Icon(Icons.person_add_alt_1_outlined),
              label: Text(s.newLead, style: const TextStyle(fontWeight: FontWeight.w700)),
            )
          : null,
      body: RefreshIndicator(onRefresh: _refresh, child: _body(context)),
    );
  }

  Widget _body(BuildContext context) {
    final s = context.s;
    if (_items.isEmpty && _error != null) {
      return ListView(
        children: [
          const SizedBox(height: 80),
          Icon(Icons.cloud_off_outlined, size: 40, color: context.semantic.foregroundMuted),
          const SizedBox(height: 12),
          Text(s.loadFailed, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Center(
            child: OutlinedButton(onPressed: _refresh, child: Text(s.retry)),
          ),
        ],
      );
    }
    if (_items.isEmpty && !_loading && !_hasMore) {
      return ListView(
        children: [EmptyState(icon: Icons.search_off, title: s.noLeads, line: s.noLeadsLine)],
      );
    }
    return ListView.separated(
      controller: _scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: _items.length + 2,
      separatorBuilder: (_, i) => i == 0 ? const SizedBox.shrink() : const Divider(height: 1, indent: 68),
      itemBuilder: (context, i) {
        if (i == 0) {
          return Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 4),
            child: Text(
              _page == 0 ? '' : s.count(_total),
              style: TextStyle(fontSize: 12.5, color: context.semantic.foregroundMuted),
            ),
          );
        }
        if (i == _items.length + 1) {
          return _loading
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              : const SizedBox(height: 8);
        }
        final lead = _items[i - 1];
        return LeadTile(
          lead,
          onTap: () async {
            final session = SessionScope.of(context);
            await context.push('/lead/${lead.id}');
            // Refresh just this row, so the list keeps its place.
            try {
              final fresh = await session.guard((api) => api.lead(session.company!.slug, lead.id));
              final at = _items.indexWhere((l) => l.id == lead.id);
              if (mounted && at >= 0) setState(() => _items[at] = fresh);
            } catch (_) {}
          },
        );
      },
    );
  }
}

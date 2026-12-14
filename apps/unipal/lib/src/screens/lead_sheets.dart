import 'package:flutter/material.dart';
import 'package:unipal_api/unipal_api.dart';

import '../i18n.dart';
import '../session.dart';
import '../widgets/ui.dart';

const activityIcons = {
  'whatsapp': Icons.chat_outlined,
  'call': Icons.call_outlined,
  'email': Icons.mail_outline,
  'meeting': Icons.groups_outlined,
  'proposal': Icons.description_outlined,
  'follow_up': Icons.update,
  'note': Icons.sticky_note_2_outlined,
};

/// Bottom sheet to log a contact: type, outcome, next step, follow-up date and notes.
/// Returns true when it was saved.
Future<bool> showLogContactSheet(BuildContext context, Lead lead, {String type = 'whatsapp'}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => _LogContactSheet(lead: lead, initialType: type),
  );
  return saved == true;
}

class _LogContactSheet extends StatefulWidget {
  const _LogContactSheet({required this.lead, required this.initialType});

  final Lead lead;
  final String initialType;

  @override
  State<_LogContactSheet> createState() => _LogContactSheetState();
}

class _LogContactSheetState extends State<_LogContactSheet> {
  late String _type = widget.initialType;
  String? _outcome;
  DateTime? _followUp;
  final _nextStep = TextEditingController();
  final _notes = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _nextStep.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final session = SessionScope.of(context);
    final s = context.s;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      String? text(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
      await session.guard(
        (api) => api.addActivity(
          session.company!.slug,
          widget.lead.id,
          type: _type,
          outcome: _outcome,
          nextStep: text(_nextStep),
          nextFollowUpOn: _followUp,
          notes: text(_notes),
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      setState(() {
        _busy = false;
        _error = s.saveFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final today = dateOnly(DateTime.now());
    final quick = {
      s.tomorrow: today.add(const Duration(days: 1)),
      s.in3Days: today.add(const Duration(days: 3)),
      s.nextWeek: today.add(const Duration(days: 7)),
    };
    final label = Theme.of(context).textTheme.labelLarge?.copyWith(color: context.semantic.foregroundMuted);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.logContact, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            Text(widget.lead.displayName, style: TextStyle(color: context.semantic.foregroundMuted)),
            const SizedBox(height: 18),
            Text(s.contactType, style: label),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in activityTypes)
                  ChoiceChip(
                    showCheckmark: false,
                    avatar: Icon(activityIcons[t], size: 18),
                    label: Text(s.activity(t)),
                    selected: _type == t,
                    onSelected: (_) => setState(() => _type = t),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text(s.outcome, style: label),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final o in activityOutcomes)
                  ChoiceChip(
                    label: Text(s.outcomeLabel(o)),
                    selected: _outcome == o,
                    onSelected: (v) => setState(() => _outcome = v ? o : null),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _nextStep,
              decoration: InputDecoration(labelText: s.nextStep, hintText: s.nextStepHint),
            ),
            const SizedBox(height: 18),
            Text(s.followUpOn, style: label),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in quick.entries)
                  ChoiceChip(
                    label: Text(e.key),
                    selected: _followUp == e.value,
                    onSelected: (v) => setState(() => _followUp = v ? e.value : null),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.calendar_month_outlined, size: 18),
                  label: Text(_followUp != null && !quick.containsValue(_followUp) ? s.date(_followUp) : s.pickDate),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: today,
                      lastDate: today.add(const Duration(days: 365)),
                      initialDate: _followUp ?? today.add(const Duration(days: 1)),
                    );
                    if (picked != null) setState(() => _followUp = picked);
                  },
                ),
              ],
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _notes,
              minLines: 2,
              maxLines: 5,
              decoration: InputDecoration(labelText: s.notesOptional),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: context.semantic.danger)),
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _busy ? null : _save,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              icon: const Icon(Icons.check),
              label: Text(_busy ? s.saving : s.save),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet to move a lead to another stage, asking for the reason where the API needs one.
/// Returns true when it was saved.
Future<bool> showStageSheet(BuildContext context, Lead lead) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => _StageSheet(lead: lead),
  );
  return saved == true;
}

class _StageSheet extends StatefulWidget {
  const _StageSheet({required this.lead});

  final Lead lead;

  @override
  State<_StageSheet> createState() => _StageSheetState();
}

class _StageSheetState extends State<_StageSheet> {
  late String _stage = widget.lead.stage;
  late String? _reason = widget.lead.lostReason;
  bool _busy = false;
  String? _error;

  bool get _needsReason => stagesWithReason.contains(_stage);

  Future<void> _save() async {
    final session = SessionScope.of(context);
    final s = context.s;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await session.guard(
        (api) => api.updateLead(session.company!.slug, widget.lead.id, {
          'stage': _stage,
          if (_needsReason) 'lost_reason': _reason,
        }),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      setState(() {
        _busy = false;
        _error = s.saveFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(s.changeStage, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final stage in leadStages)
                ChoiceChip(
                  label: Text(s.stage(stage)),
                  selected: _stage == stage,
                  onSelected: (_) => setState(() => _stage = stage),
                ),
            ],
          ),
          if (_needsReason) ...[
            const SizedBox(height: 18),
            Text(s.reason, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in lostReasons)
                  ChoiceChip(
                    label: Text(s.lostReason(r)),
                    selected: _reason == r,
                    onSelected: (_) => setState(() => _reason = r),
                  ),
              ],
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: context.semantic.danger)),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _busy || _stage == widget.lead.stage || (_needsReason && _reason == null) ? null : _save,
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            child: Text(_busy ? s.saving : s.save),
          ),
        ],
      ),
    );
  }
}

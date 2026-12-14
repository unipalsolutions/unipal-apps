import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:unipal_api/unipal_api.dart';

import '../i18n.dart';
import '../session.dart';
import '../widgets/ui.dart';

/// Adds a lead. The API makes the signed-in user its owner.
class NewLeadScreen extends StatefulWidget {
  const NewLeadScreen({super.key});

  @override
  State<NewLeadScreen> createState() => _NewLeadScreenState();
}

class _NewLeadScreenState extends State<NewLeadScreen> {
  final _form = GlobalKey<FormState>();
  final _company = TextEditingController();
  final _contact = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _sourceDetail = TextEditingController();
  final _nextStep = TextEditingController();
  final _notes = TextEditingController();
  String _source = 'website';
  String? _language;
  final Set<String> _services = {};
  bool _vic = false;
  DateTime? _followUp;
  bool _busy = false;
  Map<String, List<String>> _errors = const {};

  @override
  void dispose() {
    for (final c in [_company, _contact, _phone, _email, _sourceDetail, _nextStep, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final session = SessionScope.of(context);
    final s = context.s;
    setState(() {
      _busy = true;
      _errors = const {};
    });
    String? text(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();
    try {
      final lead = await session.guard(
        (api) => api.createLead(session.company!.slug, {
          'contact_name': _contact.text.trim(),
          'organization_name': text(_company),
          'phone': text(_phone),
          'email': text(_email),
          'source': _source,
          'source_detail': text(_sourceDetail),
          'preferred_language': _language,
          'services': _services.toList(),
          'is_vic': _vic,
          'next_action': text(_nextStep),
          'next_follow_up_on': _followUp?.toIso8601String().substring(0, 10),
          'notes': text(_notes),
        }),
      );
      if (!mounted) return;
      context.pop(true);
      context.push('/lead/${lead.id}');
    } on ApiException catch (e) {
      setState(() {
        _busy = false;
        _errors = e.errors;
      });
      if (e.errors.isEmpty && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.saveFailed)));
      }
    } catch (_) {
      setState(() => _busy = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.saveFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    String? apiError(String field) => _errors[field]?.first;
    final today = dateOnly(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: Text(s.newLeadTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            _Section(
              title: s.contactSection,
              children: [
                TextFormField(
                  controller: _contact,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(labelText: '${s.contactName} *', errorText: apiError('contact_name')),
                  validator: (v) => v == null || v.trim().isEmpty ? s.required : null,
                ),
                TextFormField(
                  controller: _company,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(labelText: s.company),
                ),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: s.phone,
                    hintText: '+971 5X XXX XXXX',
                    errorText: apiError('phone'),
                  ),
                  validator: (v) => (v ?? '').trim().isEmpty && _email.text.trim().isEmpty ? s.phoneOrEmail : null,
                ),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textDirection: TextDirection.ltr,
                  decoration: InputDecoration(labelText: s.email, errorText: apiError('email')),
                  validator: (v) {
                    final value = (v ?? '').trim();
                    return value.isNotEmpty && !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)
                        ? s.invalidEmail
                        : null;
                  },
                ),
                Text(s.preferredLanguage, style: Theme.of(context).textTheme.labelLarge),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final l in ['ar', 'en', 'other'])
                      ChoiceChip(
                        label: Text(s.languageName(l)),
                        selected: _language == l,
                        onSelected: (v) => setState(() => _language = v ? l : null),
                      ),
                  ],
                ),
              ],
            ),
            _Section(
              title: s.sourceSection,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _source,
                  decoration: InputDecoration(labelText: '${s.source} *'),
                  items: [for (final v in leadSources) DropdownMenuItem(value: v, child: Text(s.sourceLabel(v)))],
                  onChanged: (v) => setState(() => _source = v ?? _source),
                ),
                TextFormField(
                  controller: _sourceDetail,
                  decoration: InputDecoration(labelText: s.sourceDetail),
                ),
                Text(s.services, style: Theme.of(context).textTheme.labelLarge),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final v in leadServices)
                      FilterChip(
                        label: Text(s.service(v)),
                        selected: _services.contains(v),
                        onSelected: (on) => setState(() => on ? _services.add(v) : _services.remove(v)),
                      ),
                  ],
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _vic,
                  onChanged: (v) => setState(() => _vic = v),
                  secondary: Icon(Icons.star_rounded, color: context.semantic.warning),
                  title: Text(s.vic),
                ),
              ],
            ),
            _Section(
              title: s.followUpSection,
              children: [
                TextFormField(
                  controller: _nextStep,
                  decoration: InputDecoration(labelText: s.nextStep, hintText: s.nextStepHint),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      firstDate: today,
                      lastDate: today.add(const Duration(days: 365)),
                      initialDate: _followUp ?? today.add(const Duration(days: 1)),
                    );
                    if (picked != null) setState(() => _followUp = picked);
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    alignment: AlignmentDirectional.centerStart,
                  ),
                  icon: const Icon(Icons.event_outlined),
                  label: Text(_followUp == null ? s.followUpOn : '${s.followUpOn}: ${s.date(_followUp)}'),
                ),
                TextFormField(
                  controller: _notes,
                  minLines: 2,
                  maxLines: 6,
                  decoration: InputDecoration(labelText: s.notes, helperText: s.notesNoPasswords),
                ),
              ],
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _busy ? null : _save,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
              icon: const Icon(Icons.check),
              label: Text(_busy ? s.saving : s.save),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: SectionCard(
        title: title,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, child) in children.indexed) ...[if (i > 0) const SizedBox(height: 14), child],
          ],
        ),
      ),
    );
  }
}

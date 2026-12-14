// Mirrors the API Resources in unipal-api (modules/*/Http/Resources). Keep both sides in step.

class User {
  const User({required this.id, required this.name, required this.email});

  factory User.fromJson(Map<String, dynamic> json) =>
      User(id: json['id'] as String, name: json['name'] as String, email: json['email'] as String? ?? '');

  final String id;
  final String name;
  final String email;
}

class Company {
  const Company({
    required this.id,
    required this.slug,
    required this.name,
    required this.nameAr,
    required this.isParent,
    this.role,
    this.abilities = const {},
  });

  factory Company.fromJson(Map<String, dynamic> json) => Company(
    id: json['id'] as String,
    slug: json['slug'] as String,
    name: json['name'] as String,
    nameAr: json['name_ar'] as String,
    isParent: json['is_parent'] as bool? ?? false,
    role: json['role'] as String?,
    abilities: {...?(json['abilities'] as List?)?.cast<String>()},
  );

  final String id;

  /// group, advisors, tax or solutions: the same ids as the brands in unipal-brand.
  final String slug;
  final String name;
  final String nameAr;
  final bool isParent;
  final String? role;
  final Set<String> abilities;

  bool can(String ability) => abilities.contains(ability);
}

class Me {
  const Me({required this.user, required this.companies});

  factory Me.fromJson(Map<String, dynamic> json) => Me(
    user: User.fromJson(json['user'] as Map<String, dynamic>),
    companies: [for (final c in json['companies'] as List) Company.fromJson(c as Map<String, dynamic>)],
  );

  final User user;
  final List<Company> companies;
}

class Member {
  const Member({required this.id, required this.name, required this.role});

  factory Member.fromJson(Map<String, dynamic> json) =>
      Member(id: json['id'] as String, name: json['name'] as String, role: json['role'] as String?);

  final String id;
  final String name;
  final String? role;
}

/// Stages in pipeline order (LeadStage in unipal-api).
const leadStages = [
  'new',
  'contacted',
  'meeting_scheduled',
  'meeting_held',
  'proposal_sent',
  'negotiation',
  'verbal_commit',
  'won',
  'lost',
  'paused',
  'ghosted',
  'excluded',
];

/// Stages that need a reason (lost_reason) when a lead moves into them.
const stagesWithReason = {'lost', 'paused'};

const leadSources = [
  'website',
  'referral',
  'social_ads',
  'marketing_agency',
  'linkedin',
  'cold_call',
  'event',
  'existing_client',
  'partner',
  'other',
];

const activityTypes = ['whatsapp', 'call', 'meeting', 'email', 'proposal', 'follow_up', 'note'];

const activityOutcomes = ['positive', 'neutral', 'negative', 'no_response', 'won', 'lost'];

const lostReasons = ['price', 'no_response', 'competitor', 'not_a_fit', 'timing', 'cancelled', 'other'];

const leadServices = ['vat', 'corporate_tax', 'e_invoicing', 'accounting', 'internal_audit'];

class LeadActivity {
  const LeadActivity({
    required this.id,
    required this.type,
    required this.occurredAt,
    this.outcome,
    this.nextStep,
    this.notes,
    this.nextFollowUpOn,
    this.user,
  });

  factory LeadActivity.fromJson(Map<String, dynamic> json) => LeadActivity(
    id: json['id'] as String,
    type: json['type'] as String,
    outcome: json['outcome'] as String?,
    nextStep: json['next_step'] as String?,
    notes: json['notes'] as String?,
    nextFollowUpOn: _date(json['next_follow_up_on']),
    occurredAt: DateTime.parse(json['occurred_at'] as String).toLocal(),
    user: json['user'] == null ? null : User.fromJson(json['user'] as Map<String, dynamic>),
  );

  final String id;
  final String type;
  final String? outcome;
  final String? nextStep;
  final String? notes;
  final DateTime? nextFollowUpOn;
  final DateTime occurredAt;
  final User? user;
}

class Lead {
  const Lead({
    required this.id,
    required this.reference,
    required this.stage,
    required this.source,
    required this.contactName,
    required this.probability,
    this.sourceDetail,
    this.organizationName,
    this.isVic = false,
    this.preferredLanguage,
    this.email,
    this.phone,
    this.industry,
    this.services = const [],
    this.proposalValue,
    this.weightedValue,
    this.daysSinceLastContact,
    this.nextAction,
    this.nextFollowUpOn,
    this.lostReason,
    this.message,
    this.notes,
    this.daysInStage = 0,
    this.dataQuality,
    this.ageingStatus,
    this.owner,
    this.activities = const [],
  });

  factory Lead.fromJson(Map<String, dynamic> json) => Lead(
    id: json['id'] as String,
    reference: json['reference'] as String,
    stage: json['stage'] as String,
    source: json['source'] as String,
    sourceDetail: json['source_detail'] as String?,
    contactName: json['contact_name'] as String,
    organizationName: json['organization_name'] as String?,
    isVic: json['is_vic'] as bool? ?? false,
    preferredLanguage: json['preferred_language'] as String?,
    email: json['email'] as String?,
    phone: json['phone'] as String?,
    industry: json['industry'] as String?,
    services: [...?(json['services'] as List?)?.cast<String>()],
    probability: json['probability'] as int? ?? 0,
    proposalValue: _decimal(json['proposal_value']),
    weightedValue: _decimal(json['weighted_value']),
    daysSinceLastContact: json['days_since_last_contact'] as int?,
    nextAction: json['next_action'] as String?,
    nextFollowUpOn: _date(json['next_follow_up_on']),
    lostReason: json['lost_reason'] as String?,
    message: json['message'] as String?,
    notes: json['notes'] as String?,
    daysInStage: json['days_in_stage'] as int? ?? 0,
    dataQuality: json['data_quality'] as String?,
    ageingStatus: json['ageing_status'] as String?,
    owner: json['owner'] == null ? null : User.fromJson(json['owner'] as Map<String, dynamic>),
    activities: [
      for (final a in (json['activities'] as List?) ?? const []) LeadActivity.fromJson(a as Map<String, dynamic>),
    ],
  );

  final String id;
  final String reference;
  final String stage;
  final String source;
  final String? sourceDetail;
  final String contactName;
  final String? organizationName;
  final bool isVic;
  final String? preferredLanguage;
  final String? email;
  final String? phone;
  final String? industry;
  final List<String> services;
  final int probability;

  /// AED.
  final double? proposalValue;
  final double? weightedValue;
  final int? daysSinceLastContact;
  final String? nextAction;
  final DateTime? nextFollowUpOn;
  final String? lostReason;
  final String? message;
  final String? notes;
  final int daysInStage;

  /// complete or incomplete, as the API works it out.
  final String? dataQuality;

  /// active, stale_14, stale_30, or the stage for leads that are no longer open.
  final String? ageingStatus;
  final User? owner;
  final List<LeadActivity> activities;

  /// The company name when there is one, else the contact's name.
  String get displayName => organizationName?.trim().isNotEmpty == true ? organizationName! : contactName;
}

/// One page of a paginated Laravel resource collection.
class Paged<T> {
  const Paged({required this.items, required this.page, required this.lastPage, required this.total});

  final List<T> items;
  final int page;
  final int lastPage;
  final int total;

  bool get hasMore => page < lastPage;
}

class PipelineStage {
  const PipelineStage({required this.stage, required this.leads, required this.value, required this.weightedValue});

  final String stage;
  final int leads;
  final double value;
  final double weightedValue;
}

class Pipeline {
  const Pipeline({
    required this.stages,
    required this.openLeads,
    required this.weightedForecast,
    required this.followUpsDue,
    this.totalLeads = 0,
    this.wonLeads = 0,
    this.stale14 = 0,
    this.stale30 = 0,
  });

  factory Pipeline.fromJson(Map<String, dynamic> json) => Pipeline(
    stages: [
      for (final s in json['stages'] as List)
        PipelineStage(
          stage: s['stage'] as String,
          leads: s['leads'] as int,
          value: (s['value'] as num).toDouble(),
          weightedValue: (s['weighted_value'] as num).toDouble(),
        ),
    ],
    totalLeads: json['total_leads'] as int? ?? 0,
    openLeads: json['open_leads'] as int,
    wonLeads: json['won_leads'] as int? ?? 0,
    weightedForecast: (json['weighted_forecast'] as num).toDouble(),
    followUpsDue: json['follow_ups_due'] as int,
    stale14: json['stale_14'] as int? ?? 0,
    stale30: json['stale_30'] as int? ?? 0,
  );

  final List<PipelineStage> stages;
  final int totalLeads;
  final int openLeads;
  final int wonLeads;
  final double weightedForecast;
  final int followUpsDue;
  final int stale14;
  final int stale30;
}

/// A published build of the app, from `GET /v1/apps/{platform}/latest`.
class AppRelease {
  const AppRelease({
    required this.version,
    required this.buildNumber,
    required this.size,
    required this.downloadUrl,
    this.notes,
  });

  factory AppRelease.fromJson(Map<String, dynamic> json) => AppRelease(
    version: json['version'] as String,
    buildNumber: json['build_number'] as int,
    size: json['size'] as int? ?? 0,
    notes: json['notes'] as String?,
    downloadUrl: json['download_url'] as String,
  );

  final String version;
  final int buildNumber;

  /// Bytes.
  final int size;
  final String? notes;

  /// Signed and short-lived: open it right away, never store it.
  final String downloadUrl;
}

double? _decimal(Object? value) => value == null ? null : double.parse(value.toString());

DateTime? _date(Object? value) => value == null ? null : DateTime.parse(value as String);

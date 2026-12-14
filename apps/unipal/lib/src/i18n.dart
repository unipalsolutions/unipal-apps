import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// The app's words in Arabic and English. Arabic is the default; the user switches from the More tab
/// or the sign-in screen. Enum labels use the same Arabic wording as the hub.
class S {
  const S(this.lang);

  final String lang;

  static const supported = ['ar', 'en'];

  bool get isAr => lang == 'ar';

  String _(String ar, String en) => isAr ? ar : en;

  // ---- general ----------------------------------------------------------------
  String get appName => _('يونيبال', 'UniPal');
  String get retry => _('إعادة المحاولة', 'Try again');
  String get loadFailed => _('تعذّر تحميل البيانات. تحقق من الإنترنت.', 'Could not load. Check your connection.');
  String get noPermission => _('ليست لديك صلاحية على هذا القسم.', 'You do not have access to this section.');
  String get save => _('حفظ', 'Save');
  String get saving => _('جارٍ الحفظ…', 'Saving…');
  String get cancel => _('إلغاء', 'Cancel');
  String get saved => _('تم الحفظ', 'Saved');
  String get saveFailed => _('تعذّر الحفظ. حاول مرة أخرى.', 'Could not save. Please try again.');
  String get required => _('مطلوب', 'Required');
  String get none => '—';

  // ---- sign in ------------------------------------------------------------------
  String get welcomeBack => _('أهلاً بعودتك', 'Welcome back');
  String get signInLine => _('سجّل الدخول وابدأ يومك من حيث توقفت.', 'Sign in and pick up where you left off.');
  String get email => _('البريد الإلكتروني', 'Email');
  String get password => _('كلمة المرور', 'Password');
  String get signIn => _('دخول', 'Sign in');
  String get signingIn => _('جارٍ الدخول…', 'Signing in…');
  String get wrongCredentials => _('البريد أو كلمة المرور غير صحيحة.', 'Wrong email or password.');
  String get tooManyAttempts => _('محاولات كثيرة. انتظر دقيقة ثم حاول.', 'Too many attempts. Wait a minute.');
  String get signInFailed => _('تعذّر تسجيل الدخول. حاول مرة أخرى.', 'Could not sign in. Please try again.');
  String get offline =>
      _('تعذّر الاتصال بالخادم. تحقق من الإنترنت.', 'Cannot reach the server. Check your connection.');
  String get tagline => _('كل علاقة ناجحة تبدأ بمتابعة.', 'Every great relationship starts with a follow-up.');

  // ---- navigation -----------------------------------------------------------------
  String get tabToday => _('اليوم', 'Today');
  String get tabLeads => _('العملاء', 'Leads');
  String get tabMore => _('المزيد', 'More');

  // ---- today ------------------------------------------------------------------------
  String greeting(DateTime now) => now.hour < 12
      ? _('صباح الخير', 'Good morning')
      : now.hour < 17
      ? _('مساء الخير', 'Good afternoon')
      : _('مساء الخير', 'Good evening');
  String dueSummary(int n) => n == 0
      ? _('لا متابعات مستحقة عليك اليوم.', 'No follow-ups due today.')
      : _(
          'عندك $n ${n == 1 ? 'متابعة مستحقة' : 'متابعات مستحقة'} اليوم.',
          'You have $n follow-up${n == 1 ? '' : 's'} due today.',
        );
  String get myDue => _('متابعاتي', 'My follow-ups');
  String get teamDue => _('مستحقة للفريق', 'Team due');
  String get staleLeads => _('بلا تواصل +14 يوم', 'No contact 14+ days');
  String get wonDeals => _('تم الكسب', 'Won');
  String get myDueTitle => _('متابعاتي المستحقة', 'My follow-ups due');
  String get teamDueTitle => _('متابعات الفريق المستحقة', 'Team follow-ups due');
  String get allCaughtUp => _('أنجزت كل متابعاتك', 'You are all caught up');
  String get allCaughtUpLine => _('لا يوجد ما يستحق اليوم. يوم موفّق!', 'Nothing due today. Have a great day!');
  String get seeAll => _('عرض الكل', 'See all');

  // ---- leads ------------------------------------------------------------------------------
  String get leadsTitle => _('العملاء المحتملون', 'Leads');
  String get searchHint => _('ابحث بالاسم أو الشركة أو الهاتف', 'Search name, company or phone');
  String get mine => _('عملائي', 'Mine');
  String get dueOnly => _('المستحقة', 'Due');
  String get allStages => _('كل المراحل', 'All stages');
  String get noLeads => _('لا نتائج', 'No results');
  String get noLeadsLine => _('جرّب تغيير البحث أو الفلاتر.', 'Try a different search or filter.');
  String get newLead => _('عميل محتمل', 'New lead');
  String count(int n) => _('$n نتيجة', '$n result${n == 1 ? '' : 's'}');
  String get unassigned => _('بلا مسؤول', 'Unassigned');
  String lastContact(int? days) => days == null
      ? _('لم يُتواصل بعد', 'Not contacted yet')
      : days == 0
      ? _('تواصل اليوم', 'Contacted today')
      : _('آخر تواصل قبل $days يوم', 'Last contact $days d ago');

  // ---- lead -------------------------------------------------------------------------------
  String get whatsapp => _('واتساب', 'WhatsApp');
  String get call => _('اتصال', 'Call');
  String get sendEmail => _('بريد', 'Email');
  String get logContact => _('تسجيل تواصل', 'Log contact');
  String get changeStage => _('تغيير المرحلة', 'Change stage');
  String get nextFollowUp => _('المتابعة القادمة', 'Next follow-up');
  String ago(int? days) => days == null
      ? _('لم يُتواصل بعد', 'Not yet')
      : days == 0
      ? _('اليوم', 'Today')
      : _('قبل $days يوم', '$days days ago');
  String get lastContactLabel => _('آخر تواصل', 'Last contact');
  String get proposalValue => _('قيمة العرض', 'Proposal');
  String get owner => _('المسؤول', 'Owner');
  String get nextStep => _('الخطوة التالية', 'Next step');
  String get details => _('التفاصيل', 'Details');
  String get contactPerson => _('الشخص', 'Contact');
  String get phone => _('الهاتف', 'Phone');
  String get source => _('المصدر', 'Source');
  String get services => _('الخدمات', 'Services');
  String get language => _('اللغة', 'Language');
  String get industry => _('القطاع', 'Industry');
  String get notes => _('ملاحظات', 'Notes');
  String get websiteMessage => _('رسالة من الموقع', 'Message from the website');
  String get history => _('سجل التواصل', 'Contact history');
  String get noHistory => _('لا يوجد تواصل مسجّل بعد.', 'No contact logged yet.');
  String get incomplete => _('بيانات ناقصة', 'Incomplete');
  String get logThis => _('سجّل هذا التواصل', 'Log this contact');
  String get inStage => _('في هذه المرحلة', 'In this stage');
  String daysInStage(int d) => d == 0 ? _('منذ اليوم', 'Since today') : _('منذ $d يوم', 'For $d days');

  // ---- log contact ----------------------------------------------------------------
  String get contactType => _('نوع التواصل', 'Type');
  String get outcome => _('النتيجة', 'Outcome');
  String get nextStepHint => _('مثلاً: إرسال العرض يوم الأحد', 'e.g. Send the proposal on Sunday');
  String get followUpOn => _('موعد المتابعة', 'Follow up on');
  String get tomorrow => _('غداً', 'Tomorrow');
  String get in3Days => _('بعد 3 أيام', 'In 3 days');
  String get nextWeek => _('الأسبوع القادم', 'Next week');
  String get pickDate => _('تاريخ آخر', 'Pick a date');
  String get notesOptional => _('ملاحظات (اختياري)', 'Notes (optional)');
  String get contactLogged => _('تم تسجيل التواصل', 'Contact logged');

  // ---- stage ------------------------------------------------------------------------
  String get reason => _('السبب', 'Reason');
  String get stageChanged => _('تم تغيير المرحلة', 'Stage updated');

  // ---- new lead ---------------------------------------------------------------------
  String get newLeadTitle => _('عميل محتمل جديد', 'New lead');
  String get company => _('الشركة', 'Company');
  String get contactName => _('اسم الشخص', 'Contact name');
  String get vic => _('عميل مهم (VIC)', 'Important client (VIC)');
  String get preferredLanguage => _('لغة التواصل', 'Preferred language');
  String get sourceDetail => _('تفاصيل المصدر', 'Source detail');
  String get notesNoPasswords => _('لا تكتب كلمات مرور هنا.', 'Never write passwords here.');
  String get contactSection => _('بيانات التواصل', 'Contact');
  String get sourceSection => _('المصدر', 'Source');
  String get followUpSection => _('المتابعة', 'Follow-up');
  String get phoneOrEmail => _('أدخل الهاتف أو البريد', 'Enter a phone or an email');
  String get invalidEmail => _('بريد غير صحيح', 'Invalid email');

  // ---- more -------------------------------------------------------------------------
  String get account => _('الحساب', 'Account');
  String get appLanguage => _('لغة التطبيق', 'App language');
  String get appVersion => _('نسخة التطبيق', 'App version');
  String get checkUpdates => _('البحث عن تحديث', 'Check for updates');
  String get upToDate => _('لديك أحدث نسخة', 'You have the latest version');
  String get signOut => _('تسجيل الخروج', 'Sign out');
  String get signOutConfirm => _('هل تريد تسجيل الخروج؟', 'Sign out of UniPal?');
  String updateAvailable(String v) => _('نسخة جديدة متاحة: $v', 'New version available: $v');
  String get updateLine => _('حمّل النسخة الجديدة وثبّتها فوق الحالية.', 'Download it and install over this one.');
  String get download => _('تنزيل', 'Download');

  // ---- enums ---------------------------------------------------------------------------
  String stage(String v) => (isAr ? _stagesAr : _stagesEn)[v] ?? v;
  String sourceLabel(String v) => (isAr ? _sourcesAr : _sourcesEn)[v] ?? v;
  String activity(String v) => (isAr ? _activitiesAr : _activitiesEn)[v] ?? v;
  String outcomeLabel(String v) => (isAr ? _outcomesAr : _outcomesEn)[v] ?? v;
  String lostReason(String v) => (isAr ? _reasonsAr : _reasonsEn)[v] ?? v;
  String service(String v) => (isAr ? _servicesAr : _servicesEn)[v] ?? v;
  String languageName(String v) => (isAr ? _languagesAr : _languagesEn)[v] ?? v;

  // ---- formats --------------------------------------------------------------------------
  /// Day and month, with the year when it is not this year. Digits stay Latin, like the hub.
  String date(DateTime? d) {
    if (d == null) return none;
    final pattern = d.year == DateTime.now().year ? 'd MMM' : 'd MMM y';
    return latinDigits(DateFormat(pattern, lang).format(d));
  }

  String dateTime(DateTime d) => latinDigits(DateFormat('d MMM · HH:mm', lang).format(d));

  String longDate(DateTime d) => latinDigits(DateFormat('EEEE d MMMM', lang).format(d));

  /// Overdue, today, tomorrow, or the date.
  String due(DateTime d) {
    final days = dateOnly(d).difference(dateOnly(DateTime.now())).inDays;
    if (days < 0) return _('متأخر ${-days} يوم', '${-days} d overdue');
    if (days == 0) return _('اليوم', 'Today');
    if (days == 1) return tomorrow;
    return date(d);
  }

  String aed(num? v) => v == null ? none : 'AED ${NumberFormat.decimalPattern('en').format(v.round())}';
}

String latinDigits(String s) => s.replaceAllMapped(RegExp('[٠-٩]'), (m) => '${m[0]!.codeUnitAt(0) - 0x0660}');

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

extension SContext on BuildContext {
  S get s => S(Localizations.localeOf(this).languageCode);
}

const _stagesAr = {
  'new': 'جديد',
  'contacted': 'تم التواصل',
  'meeting_scheduled': 'اجتماع مجدول',
  'meeting_held': 'تم الاجتماع',
  'proposal_sent': 'عرض مُرسل',
  'negotiation': 'تفاوض',
  'verbal_commit': 'موافقة مبدئية',
  'won': 'تم الكسب',
  'lost': 'خسارة',
  'paused': 'متوقف',
  'ghosted': 'لا يرد',
  'excluded': 'مستبعد',
};
const _stagesEn = {
  'new': 'New',
  'contacted': 'Contacted',
  'meeting_scheduled': 'Meeting scheduled',
  'meeting_held': 'Meeting held',
  'proposal_sent': 'Proposal sent',
  'negotiation': 'Negotiation',
  'verbal_commit': 'Verbal commit',
  'won': 'Won',
  'lost': 'Lost',
  'paused': 'Paused',
  'ghosted': 'Ghosted',
  'excluded': 'Excluded',
};
const _sourcesAr = {
  'website': 'الموقع',
  'marketing_agency': 'وكالة تسويق',
  'social_ads': 'إعلانات سوشيال',
  'referral': 'إحالة',
  'linkedin': 'LinkedIn',
  'cold_call': 'اتصال مباشر',
  'event': 'فعالية',
  'existing_client': 'عميل حالي',
  'partner': 'شريك',
  'other': 'أخرى',
};
const _sourcesEn = {
  'website': 'Website',
  'marketing_agency': 'Marketing agency',
  'social_ads': 'Social ads',
  'referral': 'Referral',
  'linkedin': 'LinkedIn',
  'cold_call': 'Cold call',
  'event': 'Event',
  'existing_client': 'Existing client',
  'partner': 'Partner',
  'other': 'Other',
};
const _activitiesAr = {
  'whatsapp': 'واتساب',
  'call': 'مكالمة',
  'email': 'بريد',
  'meeting': 'اجتماع',
  'proposal': 'عرض سعر',
  'follow_up': 'متابعة',
  'note': 'ملاحظة',
};
const _activitiesEn = {
  'whatsapp': 'WhatsApp',
  'call': 'Call',
  'email': 'Email',
  'meeting': 'Meeting',
  'proposal': 'Proposal',
  'follow_up': 'Follow-up',
  'note': 'Note',
};
const _outcomesAr = {
  'positive': 'إيجابي',
  'neutral': 'محايد',
  'negative': 'سلبي',
  'no_response': 'لا رد',
  'won': 'كسب',
  'lost': 'خسارة',
};
const _outcomesEn = {
  'positive': 'Positive',
  'neutral': 'Neutral',
  'negative': 'Negative',
  'no_response': 'No response',
  'won': 'Won',
  'lost': 'Lost',
};
const _reasonsAr = {
  'no_response': 'لا رد',
  'price': 'السعر',
  'competitor': 'منافس',
  'not_a_fit': 'غير مناسب',
  'timing': 'التوقيت',
  'cancelled': 'أُلغي',
  'not_recorded': 'غير مسجّل',
  'other': 'أخرى',
};
const _reasonsEn = {
  'no_response': 'No response',
  'price': 'Price',
  'competitor': 'Competitor',
  'not_a_fit': 'Not a fit',
  'timing': 'Timing',
  'cancelled': 'Cancelled',
  'not_recorded': 'Not recorded',
  'other': 'Other',
};
const _servicesAr = {
  'vat': 'VAT',
  'corporate_tax': 'ضريبة الشركات',
  'e_invoicing': 'الفوترة الإلكترونية',
  'accounting': 'المحاسبة',
  'internal_audit': 'التدقيق الداخلي',
};
const _servicesEn = {
  'vat': 'VAT',
  'corporate_tax': 'Corporate tax',
  'e_invoicing': 'E-invoicing',
  'accounting': 'Accounting',
  'internal_audit': 'Internal audit',
};
const _languagesAr = {'ar': 'عربي', 'en': 'إنجليزي', 'other': 'أخرى'};
const _languagesEn = {'ar': 'Arabic', 'en': 'English', 'other': 'Other'};

import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'doctor_name': 'Dr. Muhammad Magdy Sakr',
      'doctor_first_name': 'DR. MUHAMMAD MAGDY',
      'doctor_last_name': 'SAKR DENTAL',
      'doctor_title': 'General Dental Practitioner | Restorative & Aesthetic Dentistry',
      'hero_badge': 'ESTHETIC & RESTORATIVE DENTISTRY',
      'hero_title_1': 'Clinical Mastery.',
      'hero_title_2': 'Exceptional Smiles.',
      'hero_description': 'Dr. Muhammad Magdy Sakr specializes in minimally invasive protocols and bio-emulation, ensuring every restoration mimics the natural beauty of your teeth with high-magnification precision.',
      'hero_primary_cta': 'View Clinical Cases',
      'hero_secondary_cta': 'Contact Expert',
      'nav_home': 'Home',
      'nav_cases': 'Cases',
      'nav_workflow': 'Workflow',
      'nav_contact': 'Contact',
      'nav_cta': 'Book Consultation',
      'workflow_header': 'Modern Protocols',
      'workflow_title': 'Clinical Workflow & Technology',
      'cases_header': 'Clinical Excellence',
      'cases_title': 'Documented Success Cases',
      'view_details': 'View Details',
      'clinical_steps': 'Clinical Steps',
      'materials_used': 'Materials Used',
      'swipe_hint': 'Swipe left/right to see Before & After',
      'success_rate': 'Success Rate',
      'clinical_cases_count': 'Clinical Cases',
      'all': 'All',
      'anterior': 'Anterior',
      'posterior': 'Posterior',
      'endo': 'Endodontics',
      'veneers': 'Veneers',
    },
    'ar': {
      'doctor_name': 'د. محمد مجدي صقر',
      'doctor_first_name': 'د. محمد مجدي',
      'doctor_last_name': 'صقر لطب الأسنان',
      'doctor_title': 'ممارس عام أسنان | تجميل وتركيبات الأسنان',
      'hero_badge': 'طب الأسنان التجميلي والترميمي',
      'hero_title_1': 'إتقان إكلينيكي.',
      'hero_title_2': 'ابتسامات استثنائية.',
      'hero_description': 'يتخصص الدكتور محمد مجدي صقر في البروتوكولات طفيفة التوغل والمحاكاة الحيوية، مما يضمن أن كل ترميم يحاكي الجمال الطبيعي لأسنانك بدقة تكبير عالية.',
      'hero_primary_cta': 'عرض الحالات السريرية',
      'hero_secondary_cta': 'تواصل مع الخبير',
      'nav_home': 'الرئيسية',
      'nav_cases': 'الحالات',
      'nav_workflow': 'خطوات العمل',
      'nav_contact': 'تواصل معنا',
      'nav_cta': 'احجز استشارة',
      'workflow_header': 'البروتوكولات الحديثة',
      'workflow_title': 'سير العمل السريري والتكنولوجيا',
      'cases_header': 'التميز السريري',
      'cases_title': 'حالات نجاح موثقة',
      'view_details': 'عرض التفاصيل',
      'clinical_steps': 'الخطوات السريرية',
      'materials_used': 'المواد المستخدمة',
      'swipe_hint': 'اسحب لليمين/اليسار لرؤية القبل والبعد',
      'success_rate': 'نسبة النجاح',
      'clinical_cases_count': 'حالة سريرية',
      'all': 'الكل',
      'anterior': 'أسنان أمامية',
      'posterior': 'أسنان خلفية',
      'endo': 'علاج عصب',
      'veneers': 'فينير',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]![key] ?? key;
  }
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;
}

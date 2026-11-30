import '../../domain/entities/case_category.dart';
import '../../domain/entities/clinical_case.dart';
import '../../domain/entities/doctor_profile.dart';
import '../../domain/entities/site_settings.dart';

/// Source-backed initial dataset curated directly from
/// "Muhammad Magdy Sakr Portfolio.pdf" (48 pages).
/// No fabricated degrees, success rates, case counts, clinic hours, or testimonials.
class PdfSeedData {
  PdfSeedData._();

  static const String catRestorativeId = 'cat-restorative';
  static const String catEndodonticsId = 'cat-endodontics';
  static const String catSurgeryId = 'cat-oral-surgery';

  static DoctorProfile initialProfile() {
    return const DoctorProfile(
      fullNameEn: 'Dr. Muhammad Magdy Sakr',
      fullNameAr: 'د. محمد مجدي صقر',
      brandShortEn: 'DR. MUHAMMAD SAKR',
      brandShortAr: 'د. محمد مجدي صقر',
      headlineEn: 'Evidence-Based Restorative, Endodontic & Surgical Dental Care',
      headlineAr: 'طب أسنان قائم على الدليل العلمي في الترميم وعلاج الجذور والجراحة',
      degreeEn: 'Bachelor of Oral and Dental Medicine, Ahram Canadian University (ACU), 2025',
      degreeAr: 'بكالوريوس طب وجراحة الفم والأسنان — جامعة الأهرام الكندية (ACU)، 2025',
      graduationYear: 2025,
      bioEn:
          'Passionate and detail-oriented dental graduate committed to applying evidence-based clinical protocols and delivering patient-centered dental care. Works under magnification using dental loupes and documents clinical workflows with Nikon D5300 dental photography.',
      bioAr:
          'طبيب أسنان شغوف ودقيق بالتفاصيل، ملتزم بتطبيق البروتوكولات العلاجية القائمة على الدليل العلمي وتقديم رعاية عالية الجودة للمرضى. يعتمد على التكبير البصري باستخدام عدسات التكبير الطبية (Loupes) وتوثيق الخطوات السريرية بالتصوير الطبي بكاميرا Nikon D5300.',
      portraitPath: 'assets/clinical/doctor_portrait.jpg',
      graduationPhotoPath: 'assets/clinical/doctor_graduation.jpg',
      clinicalActionPhotoPath: 'assets/clinical/doctor_clinical_bw.jpg',
      credentials: [
        DoctorCredential(
          id: 'cred-edu-1',
          type: CredentialType.education,
          titleEn: 'Bachelor of Oral and Dental Medicine',
          titleAr: 'بكالوريوس طب وجراحة الفم والأسنان',
          subtitleEn: 'Ahram Canadian University (ACU)',
          subtitleAr: 'جامعة الأهرام الكندية (ACU)',
          periodEn: 'Class of 2025',
          periodAr: 'دفعة 2025',
          sortOrder: 1,
        ),
        DoctorCredential(
          id: 'cred-exp-1',
          type: CredentialType.experience,
          titleEn: 'Dental Operator — Smilence Clinic',
          titleAr: 'طبيب أسنان ممارس — عيادة Smilence',
          subtitleEn: 'Hands-on clinical practice in restorative, endodontic, and surgical procedures',
          subtitleAr: 'ممارسة سريرية عملية في حالات الترميم التحفظي وعلاج الجذور والخلع الجراحي',
          periodEn: '6 Months',
          periodAr: '6 أشهر',
          sortOrder: 2,
        ),
        DoctorCredential(
          id: 'cred-exp-2',
          type: CredentialType.experience,
          titleEn: 'Clinical Observer — Multiple Dental Clinics',
          titleAr: 'مراقب سريري في عدة عيادات أسنان',
          subtitleEn: 'Continuous clinical observation and interdisciplinary case exposure',
          subtitleAr: 'متابعة سريرية مستمرة وتطوير مهني في بروتوكولات العلاج المختلفة',
          periodEn: 'Ongoing Development',
          periodAr: 'تطوير مهني مستمر',
          sortOrder: 3,
        ),
        DoctorCredential(
          id: 'cred-cert-1',
          type: CredentialType.certification,
          titleEn: 'Certified Clinical Dental Photography',
          titleAr: 'دورة معتمدة في التصوير الفوتوغرافي السريري للأسنان',
          subtitleEn: 'Proficient in standardized intraoral & clinical documentation using Nikon D5300',
          subtitleAr: 'إتقان التوثيق الفوتوغرافي السريري للأسنان باستخدام كاميرا Nikon D5300',
          periodEn: 'Certified Course',
          periodAr: 'شهادة معتمدة',
          sortOrder: 4,
        ),
        DoctorCredential(
          id: 'cred-skill-1',
          type: CredentialType.skill,
          titleEn: 'Magnification-Assisted Clinical Procedures',
          titleAr: 'إجراءات سريرية مدعومة بعدسات التكبير (Loupes)',
          subtitleEn: 'Works with magnifying loupes and rubber dam isolation for enhanced clinical precision',
          subtitleAr: 'العمل بعدسات التكبير الطبية والعزل بالحاجز المطاطي لرفع دقة التشخيص والعلاج',
          periodEn: 'Clinical Standard',
          periodAr: 'معيار سريري',
          sortOrder: 5,
        ),
      ],
    );
  }

  static SiteSettings initialSettings() {
    return const SiteSettings(
      defaultLocale: 'en',
      phone: '01060698775',
      whatsapp: '01060698775',
      email: 'mohammedmagdysakr1919@gmail.com',
      instagramUrl: 'https://www.instagram.com/dr.muhammadmagdysakr',
      linkedinUrl: '',
      clinicLocationEn: '',
      clinicLocationAr: '',
      clinicHoursEn: '',
      clinicHoursAr: '',
      seoTitleEn: 'Dr. Muhammad Magdy Sakr | Dental Clinical Portfolio',
      seoTitleAr: 'د. محمد مجدي صقر | بورتفوليو الحالات السريرية لطب الأسنان',
      seoDescriptionEn:
          'Documented restorative, endodontic, and oral surgery dental cases by Dr. Muhammad Magdy Sakr (ACU 2025).',
      seoDescriptionAr:
          'بورتفوليو سريري موثق لحالات الترميم التحفظي وعلاج الجذور وجراحة الفم للدكتور محمد مجدي صقر.',
      enableInquiries: true,
      enablePdfDownload: false,
    );
  }

  static List<SiteSection> initialSections() {
    return const [
      SiteSection(
        key: 'hero',
        titleEn: 'Documented Clinical Precision.',
        titleAr: 'دقة سريرية موثقة بالصورة والأشعة.',
        subtitleEn:
            'Explore step-by-step restorative, endodontic, and oral surgery cases documented under rubber dam isolation and magnification.',
        subtitleAr:
            'تصفح حالات موثقة خطوة بخطوة في الترميم التحفظي وعلاج الجذور وجراحة الفم تحت العزل المطاطي وعدسات التكبير.',
        sortOrder: 1,
      ),
      SiteSection(
        key: 'about',
        titleEn: 'Qualifications & Clinical Practice',
        titleAr: 'المؤهلات والممارسة السريرية',
        subtitleEn: 'Academic foundation, clinical training, and documentation standards.',
        subtitleAr: 'التأهيل الأكاديمي والخبرة العملية ومعايير التوثيق السريري.',
        sortOrder: 2,
      ),
      SiteSection(
        key: 'services',
        titleEn: 'Documented Areas of Practice',
        titleAr: 'المجالات السريرية الموثقة',
        subtitleEn: 'Core clinical disciplines reflected across the documented portfolio.',
        subtitleAr: 'المجالات السريرية الأساسية الموثقة داخل البورتفوليو.',
        sortOrder: 3,
      ),
      SiteSection(
        key: 'featured_cases',
        titleEn: 'Selected Clinical Cases',
        titleAr: 'مختارات من الحالات السريرية',
        subtitleEn: 'Structured case narratives with patient summaries, radiographs, and treatment sequences.',
        subtitleAr: 'حالات منظمة تشمل ملخصاً مبسطاً للمريض، الأشعة، ومراحل العلاج بالصور.',
        sortOrder: 4,
      ),
      SiteSection(
        key: 'faq',
        titleEn: 'Frequently Asked Questions',
        titleAr: 'الأسئلة الشائعة',
        subtitleEn: 'Helpful guidance about documented treatments and consultation inquiries.',
        subtitleAr: 'إجابات واضحة حول الحالات الموثقة وطلبات الاستشارة.',
        sortOrder: 5,
      ),
      SiteSection(
        key: 'contact',
        titleEn: 'Contact & Consultation Inquiry',
        titleAr: 'التواصل وطلب الاستشارة',
        subtitleEn: 'Reach out directly or send an inquiry request.',
        subtitleAr: 'تواصل مباشرة أو أرسل طلب استفسار وسنعاود التواصل معك.',
        sortOrder: 6,
      ),
    ];
  }

  static List<CaseCategory> initialCategories() {
    return const [
      CaseCategory(
        id: catRestorativeId,
        slug: 'restorative',
        nameEn: 'Restorative Dentistry',
        nameAr: 'الترميم التحفظي',
        descriptionEn:
            'Vital pulp preservation, immediate dentin sealing (IDS), resin coating, deep marginal elevation (DME), direct composite restorations, and crowns.',
        descriptionAr:
            'الحفاظ على حيوية العصب، العزل الفوري للعاج (IDS)، رفع الحواف العميقة (DME)، الحشوات التجميلية المباشرة والتركيبات.',
        sortOrder: 1,
      ),
      CaseCategory(
        id: catEndodonticsId,
        slug: 'endodontics',
        nameEn: 'Endodontics',
        nameAr: 'علاج الجذور والعصب',
        descriptionEn:
            'Primary root canal therapy and endodontic retreatment documented with preoperative, master cone, obturation, and negative radiographs.',
        descriptionAr:
            'علاج العصب الأولي وإعادة علاج الجذور مع التوثيق الإشعاعي الكامل لمراحل العلاج.',
        sortOrder: 2,
      ),
      CaseCategory(
        id: catSurgeryId,
        slug: 'oral-surgery',
        nameEn: 'Oral Surgery',
        nameAr: 'جراحة الفم والخلع الجراحي',
        descriptionEn:
            'Surgical extraction of impacted and severely curved molars planned with preoperative panoramic and CBCT imaging.',
        descriptionAr:
            'الخلع الجراحي لضروس العقل المطمورة والجذور شديدة الانحناء بتخطيط إشعاعي دقيق (بانوراما وCBCT).',
        sortOrder: 3,
      ),
    ];
  }

  static List<ClinicalService> initialServices() {
    return const [
      ClinicalService(
        id: 'srv-1',
        categoryId: catRestorativeId,
        titleEn: 'Vital Pulp & Biomimetic Restorations',
        titleAr: 'الترميم التحفظي والحفاظ على العصب',
        descriptionEn:
            'Conservative caries removal under rubber dam isolation with Immediate Dentin Sealing (IDS), Resin Coating (RC), and Deep Marginal Elevation (DME).',
        descriptionAr:
            'إزالة التسوس التحفظية تحت العزل المطاطي مع العزل الفوري للعاج وتبطين الراتنج ورفع الحواف العميقة.',
        iconKey: 'healing',
        sortOrder: 1,
      ),
      ClinicalService(
        id: 'srv-2',
        categoryId: catEndodonticsId,
        titleEn: 'Root Canal Therapy & Retreatment',
        titleAr: 'علاج الجذور وإعادة علاج العصب',
        descriptionEn:
            'Endodontic management of necrotic and previously treated teeth with radiographic verification at access, master cone, and obturation stages.',
        descriptionAr:
            'علاج الجذور وإعادة العلاج للحالات المعقدة مع التحقق الإشعاعي في كل مرحلة حتى الحشو النهائي.',
        iconKey: 'biotech',
        sortOrder: 2,
      ),
      ClinicalService(
        id: 'srv-3',
        categoryId: catSurgeryId,
        titleEn: 'Impacted Wisdom & Complex Extractions',
        titleAr: 'الخلع الجراحي لضرس العقل والحالات المعقدة',
        descriptionEn:
            'Preoperative radiographic and CBCT assessment, flap design, controlled sectioning, and suturing for impacted lower third molars.',
        descriptionAr:
            'التقييم الإشعاعي والمقطعي المسبق وتصميم الشريحة الجراحية والخياطة الدقيقة لضروس العقل المطمورة.',
        iconKey: 'medical_services',
        sortOrder: 3,
      ),
      ClinicalService(
        id: 'srv-4',
        categoryId: catRestorativeId,
        titleEn: 'Magnification & Clinical Photography',
        titleAr: 'التكبير البصري والتوثيق السريري',
        descriptionEn:
            'Procedures assisted by magnifying loupes and documented via Nikon D5300 clinical photography for clear patient communication.',
        descriptionAr:
            'إجراءات دقيقة باستخدام عدسات التكبير الطبية وتوثيق واضح بالصور لشرح خطة العلاج للمريض.',
        iconKey: 'camera_alt',
        sortOrder: 4,
      ),
    ];
  }

  static List<FaqItem> initialFaqs() {
    return const [
      FaqItem(
        id: 'faq-1',
        questionEn: 'Why are rubber dam isolation and magnifying loupes used in these cases?',
        questionAr: 'لماذا يتم استخدام الحاجز المطاطي (Rubber Dam) وعدسات التكبير أثناء العلاج؟',
        answerEn:
            'Rubber dam isolation keeps the tooth dry and protected from saliva contamination during bonding and root canal procedures, while magnifying loupes improve visual precision.',
        answerAr:
            'يحافظ الحاجز المطاطي على جفاف السن وعزله عن اللعاب لضمان أعلى قوة التصاق ونظافة أثناء علاج العصب والحشو، بينما توفر عدسات التكبير دقة بصرية عالية للتفاصيل الدقيقة.',
        sortOrder: 1,
      ),
      FaqItem(
        id: 'faq-2',
        questionEn: 'Does sending an inquiry on this website confirm an appointment?',
        questionAr: 'هل إرسال طلب استفسار عبر الموقع يعني تأكيد موعد فوري بالعيادة؟',
        answerEn:
            'No. Submitting an inquiry sends your request so Dr. Muhammad can reply and coordinate suitable timing. An appointment is confirmed only after direct confirmation.',
        answerAr:
            'لا؛ إرسال الاستفسار يسجّل طلبك للتواصل والرد عليك وتنسيق الموعد المناسب، ولا يُعد الموعد مؤكداً إلا بعد التأكيد المباشر.',
        sortOrder: 2,
      ),
      FaqItem(
        id: 'faq-3',
        questionEn: 'Are the clinical photos and radiographs in this portfolio real documented cases?',
        questionAr: 'هل الصور السريرية والأشعة المعروضة لحالات موثقة حقيقية؟',
        answerEn:
            'Yes. Every published case is documented directly from Dr. Muhammad Magdy Sakr’s clinical portfolio, showing sequential clinical photographs and radiographs without AI alteration.',
        answerAr:
            'نعم، كل حالة منشورة موثقة مباشرة من البورتفوليو السريري للدكتور محمد مجدي صقر بتسلسل الصور والأشعة الحقيقية دون أي تعديل بالذكاء الاصطناعي.',
        sortOrder: 3,
      ),
    ];
  }

  static List<ClinicalCase> initialCases() {
    final now = DateTime(2026, 11, 30, 12, 0);
    return [
      // 1. Restorative 01 (PDF pp. 3-6) — Comparable preop/final clinical photos!
      ClinicalCase(
        id: 'case-rest-01',
        slug: 'vital-pulp-preservation-lower-6',
        categoryId: catRestorativeId,
        status: CaseStatus.published,
        titleEn: 'Vital Pulp Preservation & Composite Build-Up — Lower 6',
        titleAr: 'الحفاظ على حيوية العصب والترميم المباشر — ضرس سفلي سادس',
        patientSummaryEn:
            'A deeply decayed lower molar was treated conservatively under isolation to keep the nerve healthy and rebuild the tooth with a natural-looking composite restoration.',
        patientSummaryAr:
            'تم علاج تسوس عميق في الضرس السفلي السادس بطريقة تحفظية تحت العزل الكامل للحفاظ على حيوية العصب وتجنب سحب العصب، ثم إعادة بناء السن بحشوة تجميلية متماسكة.',
        clinicalDescriptionEn:
            'The patient presented with a badly decayed lower 6. Cold test was positive (pain relieved after 4 seconds), hot test was negative, and no periapical abnormalities were present. Treatment focused on preserving pulp vitality through rubber dam isolation, selective caries removal, immediate dentin sealing (IDS), resin coating (RC), marginal elevation, and composite build-up.',
        clinicalDescriptionAr:
            'حضر المريض بتسوس عميق في الضرس السفلي السادس. كان اختبار البارد إيجابياً مع زوال الألم خلال 4 ثوانٍ، واختبار الساخن سلبياً، بدون آفات حول ذروة الجذر. ركزت الخطة على الحفاظ على حيوية العصب بالعزل المطاطي وإزالة التسوس والعزل الفوري للعاج (IDS) وتبطين الراتنج (RC) ثم رفع الحواف وبناء الكومبوزيت.',
        presentingComplaintEn: 'Badly decayed lower 6; positive cold test (relieved after 4 seconds); negative hot test; no periapical abnormalities.',
        presentingComplaintAr: 'تسوس عميق بالضرس السفلي السادس؛ اختبار البارد إيجابي يزول بعد 4 ثوانٍ؛ اختبار الساخن سلبي؛ لا توجد آفات ذروية.',
        materialsEn: 'Rubber dam isolation, Immediate Dentin Sealing (IDS), Resin Coating (RC), Marginal Elevation, Direct Composite Build-Up.',
        materialsAr: 'عزل مطاطي، عزل فوري للعاج (IDS)، تبطين بالراتنج (RC)، رفع حواف، بناء مباشر بالكومبوزيت.',
        tags: const ['Lower 6', 'Vital Pulp', 'IDS', 'Rubber Dam'],
        coverImagePath: 'assets/clinical/rest01_final.jpg',
        beforeComparePath: 'assets/clinical/rest01_preop.jpg',
        afterComparePath: 'assets/clinical/rest01_final.jpg',
        isFeatured: true,
        displayOrder: 1,
        sourcePdfPages: const [3, 4, 5, 6],
        piiCleared: true,
        permissionConfirmed: true,
        publishedRevision: 1,
        updatedAt: now,
        stages: const [
          CaseStage(
            id: 'r01-s1',
            order: 1,
            titleEn: 'Vitality Assessment & Rubber Dam Isolation',
            titleAr: 'تقييم حيوية العصب والعزل المطاطي',
            notesEn: 'Positive cold test (pain relieved after 4s), negative hot test, no periapical pathology. Isolated to preserve pulp vitality.',
            notesAr: 'اختبار البارد إيجابي (يزول خلال 4 ثوانٍ) ولا توجد التهابات ذروية؛ تم عزل السن للحفاظ على حيوية العصب.',
          ),
          CaseStage(
            id: 'r01-s2',
            order: 2,
            titleEn: 'Caries Removal, IDS & Resin Coating',
            titleAr: 'إزالة التسوس والعزل الفوري للعاج (IDS) وتبطين الراتنج',
            notesEn: 'Immediate dentin sealing and resin coating performed to maximize bond strength and minimize post-operative hypersensitivity.',
            notesAr: 'تطبيق العزل الفوري للعاج وتبطين الراتنج لتحقيق أعلى قوة التصاق وتقليل الحساسية بعد العلاج.',
          ),
          CaseStage(
            id: 'r01-s3',
            order: 3,
            titleEn: 'Marginal Elevation & Composite Build-Up',
            titleAr: 'رفع الحواف وبناء الكومبوزيت النهائي',
            notesEn: 'Completed marginal elevation and anatomical direct composite restoration under isolation.',
            notesAr: 'إتمام رفع الحواف وإعادة البناء التشريحي بالكومبوزيت تحت العزل.',
          ),
        ],
        media: const [
          CaseMediaItem(
            id: 'r01-m1',
            mediaAssetId: 'ma-rest01-preop',
            pathOrUrl: 'assets/clinical/rest01_preop.jpg',
            mediaType: ClinicalMediaType.clinicalPhoto,
            stageLabelEn: 'Preoperative Isolation',
            stageLabelAr: 'العزل قبل العلاج',
            captionEn: 'Badly decayed vital lower 6 isolated under rubber dam.',
            captionAr: 'الضرس السفلي السادس المصاب بتسوس عميق تحت العزل المطاطي.',
            sortOrder: 1,
          ),
          CaseMediaItem(
            id: 'r01-m2',
            mediaAssetId: 'ma-rest01-ids',
            pathOrUrl: 'assets/clinical/rest01_ids_rc.jpg',
            mediaType: ClinicalMediaType.clinicalPhoto,
            stageLabelEn: 'IDS & Resin Coating',
            stageLabelAr: 'العزل الفوري للعاج وتبطين الراتنج',
            captionEn: 'Cavity design completed with immediate dentin sealing and resin coating.',
            captionAr: 'تجهيز التجويف وتطبيق العزل الفوري للعاج وتبطين الراتنج.',
            sortOrder: 2,
          ),
          CaseMediaItem(
            id: 'r01-m3',
            mediaAssetId: 'ma-rest01-final',
            pathOrUrl: 'assets/clinical/rest01_final.jpg',
            mediaType: ClinicalMediaType.clinicalPhoto,
            stageLabelEn: 'Final Composite Build-Up',
            stageLabelAr: 'الترميم النهائي بالكومبوزيت',
            captionEn: 'After marginal elevation and anatomical composite build-up.',
            captionAr: 'الشكل النهائي بعد رفع الحواف وبناء الكومبوزيت.',
            sortOrder: 3,
          ),
        ],
      ),

      // 2. Restorative 02 (PDF pp. 7-10)
      ClinicalCase(
        id: 'case-rest-02',
        slug: 'rct-and-direct-restoration-upper-6',
        categoryId: catRestorativeId,
        status: CaseStatus.published,
        titleEn: 'Root Canal Treatment & Direct Restoration — Upper 6',
        titleAr: 'علاج العصب والترميم المباشر — ضرس علوي سادس',
        patientSummaryEn:
            'Severe upper right molar pain was resolved through complete root canal therapy followed by marginal elevation and a polished direct composite restoration.',
        patientSummaryAr:
            'تم علاج ألم حاد في الضرس العلوي السادس الأيمن عبر علاج جذور متكامل ثم رفع الحواف وبناء الضرس بالكومبوزيت والتلميع النهائي.',
        clinicalDescriptionEn:
            'Patient presented with severe pain on the upper right side. Clinical exam and periapical radiograph confirmed irreversible pulpitis with asymptomatic apical periodontitis. Managed with access cavity, obturation, coronal seal and proximal contact reconstruction, marginal elevation, composite build-up, and finishing/polishing.',
        clinicalDescriptionAr:
            'حضر المريض بألم شديد بالناحية العلوية اليمنى. أظهر الفحص السريري والأشعة التهاب عصب غير ردود مع التهاب ذروي غير عرضي. تم إجراء فتح الحجرة اللبية وحشو القنوات ثم الإغلاق وإعادة نقطة التماس ورفع الحواف وبناء الكومبوزيت والتشطيب والتلميع.',
        presentingComplaintEn: 'Severe upper right pain; irreversible pulpitis with asymptomatic apical periodontitis.',
        presentingComplaintAr: 'ألم حاد بالناحية العلوية اليمنى؛ التهاب عصب غير ردود مع التهاب ذروي غير عرضي.',
        materialsEn: 'Rubber dam isolation, root canal obturation, marginal elevation, direct composite build-up, finishing & polishing.',
        materialsAr: 'عزل مطاطي، حشو القنوات الجذرية، رفع حواف، بناء مباشر بالكومبوزيت، تشطيب وتلميع.',
        tags: const ['Upper 6', 'RCT', 'Marginal Elevation', 'Composite'],
        coverImagePath: 'assets/clinical/rest02_final.jpg',
        isFeatured: true,
        displayOrder: 2,
        sourcePdfPages: const [7, 8, 9, 10],
        piiCleared: true,
        permissionConfirmed: true,
        publishedRevision: 1,
        updatedAt: now,
        stages: const [
          CaseStage(id: 'r02-s1', order: 1, titleEn: 'Diagnosis & Radiographic Evaluation', titleAr: 'التشخيص والتقييم الإشعاعي', notesEn: 'Irreversible pulpitis with asymptomatic apical periodontitis on upper right 6.', notesAr: 'التهاب عصب غير ردود مع التهاب ذروي غير عرضي في الضرس العلوي السادس.'),
          CaseStage(id: 'r02-s2', order: 2, titleEn: 'Access Cavity, Obturation & Seal', titleAr: 'فتح الحجرة اللبية وحشو القنوات والإغلاق', notesEn: 'Complete canal disinfection, obturation, orifice sealing, and proximal wall contact.', notesAr: 'تحضير وحشو القنوات وإغلاقها وإعادة بناء الجدار الجانبي ونقطة التماس.'),
          CaseStage(id: 'r02-s3', order: 3, titleEn: 'Marginal Elevation, Build-Up & Polishing', titleAr: 'رفع الحواف وبناء الكومبوزيت والتلميع', notesEn: 'Deep marginal elevation followed by direct composite build-up, finishing, and polishing.', notesAr: 'رفع الحواف العميقة يليه بناء الكومبوزيت والتشطيب والتلميع النهائي.'),
        ],
        media: const [
          CaseMediaItem(id: 'r02-m1', mediaAssetId: 'ma-rest02-preop', pathOrUrl: 'assets/clinical/rest02_preop.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Preoperative', stageLabelAr: 'قبل العلاج', captionEn: 'Preoperative clinical view under rubber dam.', captionAr: 'الصورة السريرية قبل بدء العلاج تحت العزل.', sortOrder: 1),
          CaseMediaItem(id: 'r02-m2', mediaAssetId: 'ma-rest02-xray', pathOrUrl: 'assets/clinical/rest02_xray.jpg', mediaType: ClinicalMediaType.radiograph, stageLabelEn: 'Preoperative Radiograph', stageLabelAr: 'أشعة قبل العلاج', captionEn: 'Periapical radiograph confirming diagnosis.', captionAr: 'أشعة ذروية لتأكيد التشخيص.', sortOrder: 2),
          CaseMediaItem(id: 'r02-m3', mediaAssetId: 'ma-rest02-access', pathOrUrl: 'assets/clinical/rest02_access.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Access Cavity', stageLabelAr: 'فتح الحجرة اللبية', captionEn: 'Clean access cavity visualization.', captionAr: 'فتح وتنظيف الحجرة اللبية.', sortOrder: 3),
          CaseMediaItem(id: 'r02-m4', mediaAssetId: 'ma-rest02-obt', pathOrUrl: 'assets/clinical/rest02_obturation.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Obturation', stageLabelAr: 'حشو القنوات', captionEn: 'Completed root canal obturation.', captionAr: 'اكتمال حشو القنوات الجذرية.', sortOrder: 4),
          CaseMediaItem(id: 'r02-m5', mediaAssetId: 'ma-rest02-seal', pathOrUrl: 'assets/clinical/rest02_seal_contact.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Seal & Contact', stageLabelAr: 'الإغلاق ونقطة التماس', captionEn: 'Coronal seal and proximal matrix contact.', captionAr: 'إغلاق القنوات وتشكيل نقطة التماس.', sortOrder: 5),
          CaseMediaItem(id: 'r02-m6', mediaAssetId: 'ma-rest02-dme', pathOrUrl: 'assets/clinical/rest02_dme.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Marginal Elevation', stageLabelAr: 'رفع الحواف', captionEn: 'Marginal elevation completed.', captionAr: 'إتمام رفع الحواف.', sortOrder: 6),
          CaseMediaItem(id: 'r02-m7', mediaAssetId: 'ma-rest02-buildup', pathOrUrl: 'assets/clinical/rest02_buildup.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Composite Build-Up', stageLabelAr: 'بناء الكومبوزيت', captionEn: 'Direct composite build-up prior to final polish.', captionAr: 'بناء الكومبوزيت قبل التلميع النهائي.', sortOrder: 7),
          CaseMediaItem(id: 'r02-m8', mediaAssetId: 'ma-rest02-final', pathOrUrl: 'assets/clinical/rest02_final.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Finishing & Polishing', stageLabelAr: 'التشطيب والتلميع', captionEn: 'Final finished and polished restoration.', captionAr: 'الترميم النهائي بعد التشطيب والتلميع.', sortOrder: 8),
        ],
      ),

      // 3. Restorative 03 (Deduplicated with Endo Case 01 on PDF p. 35!)
      ClinicalCase(
        id: 'case-rest-03',
        slug: 'endodontic-retreatment-porcelain-crown-lower-7',
        categoryId: catRestorativeId,
        status: CaseStatus.published,
        titleEn: 'Endodontic Retreatment & Porcelain Crown — Lower 7',
        titleAr: 'إعادة علاج العصب وتلبيس خزفي — ضرس سفلي سابع',
        patientSummaryEn:
            'A failing restoration causing food trapping and gum inflammation was fully rehabilitated with root canal retreatment, core build-up, and a protective porcelain crown.',
        patientSummaryAr:
            'تم علاج حشوة متضررة تسببت في انحشار الطعام والتهاب اللثة عبر إعادة علاج العصب وإعادة البناء وتركيب تاج خزفي لحماية الضرس واستعادة وظيفته.',
        clinicalDescriptionEn:
            'Defective restoration led to food stagnation and gingival inflammation. Clinical and radiographic examination revealed improper previous root canal treatment. Managed with caries removal, gutta-percha removal, retreatment obturation, deep marginal elevation (DME), core build-up, crown preparation, and porcelain crown cementation. (Cross-referenced with Endodontic Case 01, PDF p. 35.)',
        clinicalDescriptionAr:
            'حضر المريض بحشوة تالفة أدت لانحشار الطعام والتهاب اللثة، وأظهر الفحص والأشعة علاج عصب سابق غير مكتمل. تم إزالة التسوس والجاتابيركا القديمة وإعادة حشو القنوات، ثم رفع الحواف العميقة (DME) وإعادة البناء وتحضير وتثبيت تاج خزفي. (موثقة أيضاً ضمن حالات علاج الجذور صفحة 35).',
        presentingComplaintEn: 'Defective restoration causing food stagnation and gingival inflammation; improper previous RCT.',
        presentingComplaintAr: 'حشوة تالفة تسبب انحشار الطعام والتهاب اللثة؛ علاج عصب سابق غير مناسب.',
        materialsEn: 'Gutta-percha removal, endodontic retreatment, DME, core build-up, porcelain crown cementation.',
        materialsAr: 'إزالة الجاتابيركا القديمة، إعادة علاج الجذور، رفع حواف عميقة، إعادة بناء، تاج خزفي.',
        tags: const ['Lower 7', 'Retreatment', 'Porcelain Crown', 'DME'],
        coverImagePath: 'assets/clinical/rest03_cementation.jpg',
        isFeatured: true,
        displayOrder: 3,
        sourcePdfPages: const [11, 12, 13, 14, 35],
        piiCleared: true,
        permissionConfirmed: true,
        publishedRevision: 1,
        updatedAt: now,
        stages: const [
          CaseStage(id: 'r03-s1', order: 1, titleEn: 'Caries & Old Gutta-Percha Removal', titleAr: 'إزالة التسوس وحشو العصب القديم', notesEn: 'Removed defective material, secondary caries, and old root canal filling under rubber dam.', notesAr: 'إزالة الحشوة المتضررة والتسوس وحشو الجاتابيركا القديم تحت العزل.'),
          CaseStage(id: 'r03-s2', order: 2, titleEn: 'Retreatment Obturation & DME', titleAr: 'إعادة حشو القنوات ورفع الحواف العميقة', notesEn: 'Completed retreatment obturation verified radiographically, followed by DME and core build-up.', notesAr: 'إعادة حشو القنوات مع التحقق بالأشعة ثم رفع الحواف العميقة وبناء الدعامة.'),
          CaseStage(id: 'r03-s3', order: 3, titleEn: 'Crown Preparation & Porcelain Cementation', titleAr: 'تحضير السن وتثبيت التاج الخزفي', notesEn: 'Full coverage preparation and final cementation of the porcelain crown.', notesAr: 'تحضير الضرس وتثبيت التاج الخزفي النهائي.'),
        ],
        media: const [
          CaseMediaItem(id: 'r03-m1', mediaAssetId: 'ma-rest03-preop', pathOrUrl: 'assets/clinical/rest03_preop.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Preoperative', stageLabelAr: 'قبل العلاج', captionEn: 'Defective restoration and recurrent caries.', captionAr: 'الحشوة التالفة والتسوس الثانوي.', sortOrder: 1),
          CaseMediaItem(id: 'r03-m2', mediaAssetId: 'ma-rest03-xray', pathOrUrl: 'assets/clinical/rest03_preop_xray.jpg', mediaType: ClinicalMediaType.radiograph, stageLabelEn: 'Preoperative Radiograph', stageLabelAr: 'الأشعة قبل العلاج', captionEn: 'Radiograph demonstrating improper prior root canal filling.', captionAr: 'أشعة توضح علاج العصب السابق غير المكتمل.', sortOrder: 2),
          CaseMediaItem(id: 'r03-m3', mediaAssetId: 'ma-rest03-gp', pathOrUrl: 'assets/clinical/rest03_gp_removal.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Gutta-Percha Removal', stageLabelAr: 'إزالة الجاتابيركا', captionEn: 'Clean canal orifice after old gutta-percha removal.', captionAr: 'تنظيف القناة بعد إزالة الجاتابيركا القديمة.', sortOrder: 3),
          CaseMediaItem(id: 'r03-m4', mediaAssetId: 'ma-rest03-obt', pathOrUrl: 'assets/clinical/rest03_obturation.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Obturation', stageLabelAr: 'حشو القناة', captionEn: 'Completed retreatment obturation.', captionAr: 'اكتمال إعادة حشو القناة.', sortOrder: 4),
          CaseMediaItem(id: 'r03-m5', mediaAssetId: 'ma-rest03-red', pathOrUrl: 'assets/clinical/rest03_reduction.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Crown Reduction', stageLabelAr: 'تحضير التاج', captionEn: 'Core build-up and crown reduction.', captionAr: 'إعادة البناء وتحضير التاج.', sortOrder: 5),
          CaseMediaItem(id: 'r03-m6', mediaAssetId: 'ma-rest03-cem', pathOrUrl: 'assets/clinical/rest03_cementation.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Crown Cementation', stageLabelAr: 'تثبيت التاج الخزفي', captionEn: 'Final porcelain crown cemented.', captionAr: 'التاج الخزفي بعد التثبيت النهائي.', sortOrder: 6),
          CaseMediaItem(id: 'r03-m7', mediaAssetId: 'ma-rest03-buxray', pathOrUrl: 'assets/clinical/rest03_buildup_xray.jpg', mediaType: ClinicalMediaType.radiograph, stageLabelEn: 'Post-Op Build-Up X-Ray', stageLabelAr: 'أشعة بعد البناء', captionEn: 'Final radiographic check of obturation and coronal build-up.', captionAr: 'أشعة التحقق النهائي لحشو القناة والبناء التاجي.', sortOrder: 7),
        ],
      ),

      // 4. Restorative 04 (Deduplicated with Endo Case 03 on PDF p. 37!)
      ClinicalCase(
        id: 'case-rest-04',
        slug: 'rct-partially-necrotic-lower-6',
        categoryId: catEndodonticsId,
        status: CaseStatus.published,
        titleEn: 'Root Canal Treatment for Partially Necrotic Lower 6',
        titleAr: 'علاج الجذور لضرس سفلي سادس متآكل العصب جزئياً',
        patientSummaryEn:
            'Severe pain caused by deep decay and root-tip infection in a lower molar was resolved with thorough root canal treatment and a sealed coronal restoration.',
        patientSummaryAr:
            'تم التخلص من ألم شديد ناتج عن تسوس عميق والتهاب حول جذور الضرس السفلي السادس من خلال علاج جذور متكامل وترميم تاجي محكم.',
        clinicalDescriptionEn:
            'Patient presented with severe pain related to a badly decayed lower 6. Clinical exam and radiographs revealed periapical radiographic lesions related to mesial and distal roots. Treated with access cavity, master cone verification, obturation, and coronal restoration. (Cross-referenced with Endodontic Case 03, PDF p. 37.)',
        clinicalDescriptionAr:
            'حضر المريض بألم حاد في الضرس السفلي السادس المصاب بتسوس عميق، وأظهرت الأشعة آفات ذروية عند الجذرين الإنسي والوحشي. تم إجراء فتح الحجرة اللبية وتجربة القمع الرئيسي (Master Cone) وحشو القنوات والترميم التاجي النهائي.',
        presentingComplaintEn: 'Severe pain related to badly decayed lower 6 with radiographic lesions on mesial and distal roots.',
        presentingComplaintAr: 'ألم حاد بضرس سفلي سادس متسوس بشدة مع آفات إشعاعية عند الجذرين الإنسي والوحشي.',
        materialsEn: 'Rubber dam isolation, root canal instrumentation & obturation, coronal composite restoration.',
        materialsAr: 'عزل مطاطي، تحضير وحشو القنوات الجذرية، ترميم تاجي بالكومبوزيت.',
        tags: const ['Lower 6', 'Endodontics', 'Periapical Lesion', 'Coronal Restoration'],
        coverImagePath: 'assets/clinical/rest04_final.jpg',
        isFeatured: true,
        displayOrder: 4,
        sourcePdfPages: const [15, 16, 17, 18, 19, 37],
        piiCleared: true,
        permissionConfirmed: true,
        publishedRevision: 1,
        updatedAt: now,
        stages: const [
          CaseStage(id: 'r04-s1', order: 1, titleEn: 'Preoperative Assessment', titleAr: 'الفحص والأشعة قبل العلاج', notesEn: 'Radiographic lesions detected around mesial and distal roots.', notesAr: 'رصد آفات إشعاعية حول الجذرين الإنسي والوحشي.'),
          CaseStage(id: 'r04-s2', order: 2, titleEn: 'Access Cavity & Master Cone', titleAr: 'فتح الحجرة اللبية وتجربة Master Cone', notesEn: 'Conservative access and radiographic working-length master cone verification.', notesAr: 'فتح تحفظي للحجرة اللبية والتحقق الإشعاعي من طول العمل.'),
          CaseStage(id: 'r04-s3', order: 3, titleEn: 'Obturation & Coronal Restoration', titleAr: 'حشو القنوات والترميم التاجي', notesEn: 'Dense obturation confirmed radiographically followed by definitive coronal restoration.', notesAr: 'إتمام حشو القنوات والتحقق بالأشعة ثم الترميم التاجي النهائي.'),
        ],
        media: const [
          CaseMediaItem(id: 'r04-m1', mediaAssetId: 'ma-rest04-preop', pathOrUrl: 'assets/clinical/rest04_preop.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Preoperative', stageLabelAr: 'قبل العلاج', captionEn: 'Badly decayed lower 6 under rubber dam.', captionAr: 'الضرس السفلي السادس قبل العلاج تحت العزل.', sortOrder: 1),
          CaseMediaItem(id: 'r04-m2', mediaAssetId: 'ma-rest04-preop-xr', pathOrUrl: 'assets/clinical/rest04_preop_xray.jpg', mediaType: ClinicalMediaType.radiograph, stageLabelEn: 'Preoperative Radiograph', stageLabelAr: 'أشعة قبل العلاج', captionEn: 'Radiographic lesions around mesial and distal roots.', captionAr: 'الآفات الإشعاعية حول الجذرين الإنسي والوحشي.', sortOrder: 2),
          CaseMediaItem(id: 'r04-m3', mediaAssetId: 'ma-rest04-acc', pathOrUrl: 'assets/clinical/rest04_access.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Access Cavity', stageLabelAr: 'فتح الحجرة اللبية', captionEn: 'Canal orifices located clearly under magnification.', captionAr: 'تحديد مداخل القنوات بوضوح.', sortOrder: 3),
          CaseMediaItem(id: 'r04-m4', mediaAssetId: 'ma-rest04-mc', pathOrUrl: 'assets/clinical/rest04_mastercone_xray.jpg', mediaType: ClinicalMediaType.radiograph, stageLabelEn: 'Master Cone X-Ray', stageLabelAr: 'أشعة Master Cone', captionEn: 'Master cone fit verification radiograph.', captionAr: 'التحقق الإشعاعي من تطابق القمع الرئيسي.', sortOrder: 4),
          CaseMediaItem(id: 'r04-m5', mediaAssetId: 'ma-rest04-obt-xr', pathOrUrl: 'assets/clinical/rest04_obturation_xray.jpg', mediaType: ClinicalMediaType.radiograph, stageLabelEn: 'Obturation X-Ray', stageLabelAr: 'أشعة الحشو النهائي', captionEn: 'Completed obturation radiographic control.', captionAr: 'الأشعة النهائية بعد حشو القنوات.', sortOrder: 5),
          CaseMediaItem(id: 'r04-m6', mediaAssetId: 'ma-rest04-final', pathOrUrl: 'assets/clinical/rest04_final.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Coronal Restoration', stageLabelAr: 'الترميم التاجي النهائي', captionEn: 'Final coronal restoration restoring occlusal contour.', captionAr: 'الترميم التاجي النهائي واستعادة الشكل الإطباقي.', sortOrder: 6),
        ],
      ),

      // 5. Restorative 07 (PDF p. 22) — Comparable Before/After amalgam replacement!
      ClinicalCase(
        id: 'case-rest-07',
        slug: 'amalgam-replacement-direct-overlay-upper-7',
        categoryId: catRestorativeId,
        status: CaseStatus.published,
        titleEn: 'Amalgam Replacement & Direct Overlay — Upper 7',
        titleAr: 'استبدال حشوة الأملغم وترميم مباشر — ضرس علوي سابع',
        patientSummaryEn:
            'An old metal amalgam filling was safely replaced under isolation using conservative caries removal and a tooth-colored direct overlay.',
        patientSummaryAr:
            'تم استبدال حشوة فضية قديمة (أملغم) بأمان تحت العزل المطاطي مع إزالة تحفظية للتسوس وإعادة بناء الضرس بترميم مباشر بلون السن الطبيعي.',
        clinicalDescriptionEn:
            'Upper 7 amalgam replacement managed with rubber dam isolation, partial caries removal, Immediate Dentin Sealing (IDS), Resin Coating (RC), and a direct composite overlay.',
        clinicalDescriptionAr:
            'استبدال حشوة أملغم في الضرس العلوي السابع مع إزالة جزئية تحفظية للتسوس، عزل فوري للعاج (IDS)، تبطين بالراتنج (RC)، وترميم مباشر (Direct Overlay).',
        materialsEn: 'Rubber dam isolation, Partial Caries Removal, IDS, Resin Coating, Direct Composite Overlay.',
        materialsAr: 'عزل مطاطي، إزالة جزئية للتسوس، عزل فوري للعاج (IDS)، تبطين بالراتنج، ترميم مباشر (Direct Overlay).',
        tags: const ['Upper 7', 'Amalgam Replacement', 'IDS', 'Direct Overlay'],
        coverImagePath: 'assets/clinical/rest07_final.jpg',
        beforeComparePath: 'assets/clinical/rest07_amalgam.jpg',
        afterComparePath: 'assets/clinical/rest07_final.jpg',
        isFeatured: true,
        displayOrder: 5,
        sourcePdfPages: const [22],
        piiCleared: true,
        permissionConfirmed: true,
        publishedRevision: 1,
        updatedAt: now,
        stages: const [
          CaseStage(id: 'r07-s1', order: 1, titleEn: 'Existing Amalgam Under Isolation', titleAr: 'حشوة الأملغم القديمة تحت العزل', notesEn: 'Isolated upper 7 prior to amalgam removal.', notesAr: 'عزل الضرس العلوي السابع قبل إزالة حشوة الأملغم.'),
          CaseStage(id: 'r07-s2', order: 2, titleEn: 'Partial Caries Removal, IDS & RC', titleAr: 'إزالة التسوس التحفظية وIDS وRC', notesEn: 'Selective caries removal followed by IDS and resin coating.', notesAr: 'إزالة تحفظية للتسوس ثم تطبيق العزل الفوري للعاج وتبطين الراتنج.'),
          CaseStage(id: 'r07-s3', order: 3, titleEn: 'Direct Composite Overlay', titleAr: 'الترميم النهائي (Direct Overlay)', notesEn: 'Final cuspal-coverage direct overlay restoration.', notesAr: 'اكتمال الترميم المباشر النهائي للضرس.'),
        ],
        media: const [
          CaseMediaItem(id: 'r07-m1', mediaAssetId: 'ma-rest07-1', pathOrUrl: 'assets/clinical/rest07_amalgam.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Before — Amalgam', stageLabelAr: 'قبل — حشوة أملغم', captionEn: 'Existing amalgam restoration under rubber dam.', captionAr: 'حشوة الأملغم قبل الاستبدال تحت العزل.', sortOrder: 1),
          CaseMediaItem(id: 'r07-m2', mediaAssetId: 'ma-rest07-2', pathOrUrl: 'assets/clinical/rest07_prep.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Partial Caries Removal', stageLabelAr: 'بعد إزالة التسوس', captionEn: 'Cavity preparation with protective wedges.', captionAr: 'تحضير التجويف بعد إزالة الأملغم والتسوس.', sortOrder: 2),
          CaseMediaItem(id: 'r07-m3', mediaAssetId: 'ma-rest07-3', pathOrUrl: 'assets/clinical/rest07_ids_rc.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'IDS & Resin Coating', stageLabelAr: 'العزل الفوري للعاج', captionEn: 'Immediate dentin sealing and resin coating layer.', captionAr: 'طبقة العزل الفوري للعاج وتبطين الراتنج.', sortOrder: 3),
          CaseMediaItem(id: 'r07-m4', mediaAssetId: 'ma-rest07-4', pathOrUrl: 'assets/clinical/rest07_final.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Direct Overlay Final', stageLabelAr: 'الترميم النهائي', captionEn: 'Completed direct composite overlay.', captionAr: 'اكتمال الترميم النهائي.', sortOrder: 4),
        ],
      ),

      // 6. Surgical 01 (PDF pp. 28-30) — Impacted Lower Wisdom Extraction
      ClinicalCase(
        id: 'case-surg-01',
        slug: 'surgical-extraction-impacted-lower-wisdom',
        categoryId: catSurgeryId,
        status: CaseStatus.published,
        titleEn: 'Surgical Extraction of Impacted Lower Wisdom Tooth',
        titleAr: 'الخلع الجراحي لضرس عقل سفلي مطمور',
        patientSummaryEn:
            'An impacted lower wisdom tooth close to the mandibular nerve canal was carefully planned using 3D CBCT imaging and removed surgically with controlled flap design and suturing.',
        patientSummaryAr:
            'تم التخطيط الدقيق لخلع ضرس عقل سفلي مطمور قريب من قناة العصب باستخدام الأشعة البانورامية والمقطعية ثلاثية الأبعاد (CBCT)، وإتمام الخلع الجراحي والخياطة بأمان.',
        clinicalDescriptionEn:
            'Preoperative panoramic and CBCT cross-sectional imaging mapped the relationship between the impacted lower third molar roots and the inferior alveolar canal. Completed via mucoperiosteal flap elevation, controlled tooth sectioning/removal, socket inspection, and primary closure with sutures.',
        clinicalDescriptionAr:
            'تم تقييم علاقة جذور ضرس العقل السفلي المطمور بقناة العصب السفلي بالأشعة البانورامية والمقطعية (CBCT)، ثم تنفيذ الشريحة الجراحية وتقسيم واستخراج الضرس المطمور والخياطة الجراحية الدقيقة.',
        materialsEn: 'Preoperative panoramic & CBCT imaging, surgical flap design, sectioning, primary suturing.',
        materialsAr: 'أشعة بانوراما ومقطعية CBCT، تصميم شريحة جراحية، تقسيم واستخراج جراحي، خياطة.',
        tags: const ['Lower 8', 'Impacted Wisdom', 'CBCT', 'Oral Surgery'],
        coverImagePath: 'assets/clinical/surg01_panoramic.jpg',
        isFeatured: true,
        displayOrder: 6,
        sourcePdfPages: const [28, 29, 30],
        piiCleared: true,
        permissionConfirmed: true,
        publishedRevision: 1,
        updatedAt: now,
        stages: const [
          CaseStage(id: 's01-s1', order: 1, titleEn: 'Preoperative CBCT & Panoramic Planning', titleAr: 'التخطيط بالأشعة البانورامية والمقطعية CBCT', notesEn: 'Mapped root proximity to the inferior alveolar nerve canal prior to surgery.', notesAr: 'تحديد موقع الجذور وعلاقتها بقناة العصب قبل التدخل الجراحي.'),
          CaseStage(id: 's01-s2', order: 2, titleEn: 'Flap Design & Surgical Removal', titleAr: 'تصميم الشريحة والاستخراج الجراحي', notesEn: 'Controlled surgical access and complete removal of the impacted tooth.', notesAr: 'فتح جراحي منظم واستخراج كامل لضرس العقل المطمور.'),
          CaseStage(id: 's01-s3', order: 3, titleEn: 'Suturing & Post-Extraction Inspection', titleAr: 'الخياطة وفحص الضرس المستخرج', notesEn: 'Clean wound closure and verification of complete root removal.', notesAr: 'إغلاق الجرح بالخياطة والتأكد من استخراج جميع الجذور كاملة.'),
        ],
        media: const [
          CaseMediaItem(id: 's01-m1', mediaAssetId: 'ma-surg01-pan', pathOrUrl: 'assets/clinical/surg01_panoramic.jpg', mediaType: ClinicalMediaType.cbct, stageLabelEn: 'Preoperative Panoramic', stageLabelAr: 'أشعة بانوراما قبل الجراحة', captionEn: 'Panoramic view tracing the mandibular canal.', captionAr: 'صورة بانورامية توضح مسار قناة العصب السفلي.', sortOrder: 1),
          CaseMediaItem(id: 's01-m2', mediaAssetId: 'ma-surg01-cbct', pathOrUrl: 'assets/clinical/surg01_cbct1.jpg', mediaType: ClinicalMediaType.cbct, stageLabelEn: 'CBCT Cross-Section', stageLabelAr: 'مقطع أشعة CBCT', captionEn: 'CBCT slice confirming nerve-root spatial relation.', captionAr: 'مقطع ثلاثي الأبعاد يوضح العلاقة بين الجذر وقناة العصب.', sortOrder: 2),
          CaseMediaItem(id: 's01-m3', mediaAssetId: 'ma-surg01-pre', pathOrUrl: 'assets/clinical/surg01_preop.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Preoperative Site', stageLabelAr: 'الموضع قبل الجراحة', captionEn: 'Preoperative intraoral view of the surgical region.', captionAr: 'المنطقة الجراحية داخل الفم قبل البدء.', sortOrder: 3),
          CaseMediaItem(id: 's01-m4', mediaAssetId: 'ma-surg01-flap', pathOrUrl: 'assets/clinical/surg01_flap.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Flap Design', stageLabelAr: 'الشريحة الجراحية', captionEn: 'Clean surgical socket after tooth removal.', captionAr: 'التجويف الجراحي النظيف بعد استخراج الضرس.', sortOrder: 4),
          CaseMediaItem(id: 's01-m5', mediaAssetId: 'ma-surg01-sut', pathOrUrl: 'assets/clinical/surg01_sutures.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Sutures', stageLabelAr: 'الخياطة الجراحية', captionEn: 'Primary closure achieved with sutures.', captionAr: 'إغلاق الجرح بالخياطة.', sortOrder: 5),
          CaseMediaItem(id: 's01-m6', mediaAssetId: 'ma-surg01-ext', pathOrUrl: 'assets/clinical/surg01_extracted.jpg', mediaType: ClinicalMediaType.extractedTooth, stageLabelEn: 'Extracted Impacted Tooth', stageLabelAr: 'الضرس المطمور بعد الخلع', captionEn: 'Complete impacted lower third molar specimen.', captionAr: 'الضرس المطمور كاملاً بعد الاستخراج.', sortOrder: 6),
        ],
      ),

      // 7. Endodontic 06 (PDF p. 40) — Lower 7 RCT & Cavity Design
      ClinicalCase(
        id: 'case-endo-06',
        slug: 'root-canal-treatment-cavity-design-lower-7',
        categoryId: catEndodonticsId,
        status: CaseStatus.published,
        titleEn: 'Root Canal Treatment & Cavity Design — Lower 7',
        titleAr: 'علاج الجذور وتصميم التجويف — ضرس سفلي سابع',
        patientSummaryEn:
            'Complete root canal treatment of a lower second molar documented from initial X-ray through master cone verification, obturation, and restorative cavity design.',
        patientSummaryAr:
            'علاج جذور متكامل للضرس السفلي السابع موثق بالأشعة من التشخيص الأولي وحتى الحشو النهائي وتصميم التجويف للترميم.',
        clinicalDescriptionEn:
            'Documented endodontic sequence for lower 7 including preoperative radiograph, master cone verification, obturation, negative radiographic view, and isolated coronal cavity design.',
        clinicalDescriptionAr:
            'تسلسل موثق لعلاج الجذور في الضرس السفلي السابع يشمل أشعة ما قبل العلاج، القمع الرئيسي، الحشو النهائي، الصورة الإشعاعية السلبية، وتصميم التجويف التاجي تحت العزل.',
        tags: const ['Lower 7', 'RCT', 'Radiographic Series', 'Cavity Design'],
        coverImagePath: 'assets/clinical/endo06_lower7_rct.jpg',
        isFeatured: false,
        displayOrder: 7,
        sourcePdfPages: const [40],
        piiCleared: true,
        permissionConfirmed: true,
        publishedRevision: 1,
        updatedAt: now,
        stages: const [
          CaseStage(id: 'e06-s1', order: 1, titleEn: 'Radiographic RCT Sequence', titleAr: 'التسلسل الإشعاعي لعلاج العصب', notesEn: 'Preoperative, master cone, obturation, and negative radiograph verification.', notesAr: 'توثيق مراحل قبل العلاج، Master Cone، الحشو النهائي، والأشعة السلبية.'),
          CaseStage(id: 'e06-s2', order: 2, titleEn: 'Isolated Cavity Design', titleAr: 'تصميم التجويف تحت العزل', notesEn: 'Clean coronal cavity design prepared for definitive restoration.', notesAr: 'تجهيز وتصميم التجويف التاجي للترميم النهائي.'),
        ],
        media: const [
          CaseMediaItem(id: 'e06-m1', mediaAssetId: 'ma-endo06-xr', pathOrUrl: 'assets/clinical/endo06_lower7_rct.jpg', mediaType: ClinicalMediaType.radiograph, stageLabelEn: 'Radiographic Series', stageLabelAr: 'سلسلة الأشعة', captionEn: 'Preoperative, Master cone, Obturation, and Negative radiographs.', captionAr: 'أشعة ما قبل العلاج والقمع الرئيسي والحشو والأشعة السلبية.', sortOrder: 1),
          CaseMediaItem(id: 'e06-m2', mediaAssetId: 'ma-endo06-cav', pathOrUrl: 'assets/clinical/endo06_cavity_design.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Cavity Design', stageLabelAr: 'تصميم التجويف', captionEn: 'Coronal cavity design under rubber dam isolation.', captionAr: 'تصميم التجويف التاجي تحت العزل المطاطي.', sortOrder: 2),
        ],
      ),

      // 8. Endodontic 02 (PDF p. 36) — Upper 6 Retreatment
      ClinicalCase(
        id: 'case-endo-02',
        slug: 'endodontic-retreatment-upper-6',
        categoryId: catEndodonticsId,
        status: CaseStatus.published,
        titleEn: 'Endodontic Retreatment — Upper 6',
        titleAr: 'إعادة علاج الجذور — ضرس علوي سادس',
        patientSummaryEn:
            'Radiographically documented root canal retreatment of an upper first molar from initial presentation to final obturation.',
        patientSummaryAr:
            'إعادة علاج جذور للضرس العلوي السادس موثقة بالأشعة منذ التقييم الأولي وحتى اكتمال حشو القنوات.',
        clinicalDescriptionEn:
            'Upper 6 endodontic retreatment documented across preoperative, master cone (under clamp isolation), and final obturation radiographs.',
        clinicalDescriptionAr:
            'إعادة علاج جذور للضرس العلوي السادس موثقة بأشعة ما قبل العلاج والقمع الرئيسي تحت العزل والحشو النهائي.',
        tags: const ['Upper 6', 'Retreatment', 'Endodontics'],
        coverImagePath: 'assets/clinical/endo02_upper6_retreat.jpg',
        isFeatured: false,
        displayOrder: 8,
        sourcePdfPages: const [36],
        piiCleared: true,
        permissionConfirmed: true,
        publishedRevision: 1,
        updatedAt: now,
        stages: const [
          CaseStage(id: 'e02-s1', order: 1, titleEn: 'Preoperative, Master Cone & Obturation', titleAr: 'قبل العلاج والقمع الرئيسي والحشو', notesEn: 'Complete retreatment sequence verified radiographically.', notesAr: 'توثيق كامل لمراحل إعادة العلاج بالأشعة.'),
        ],
        media: const [
          CaseMediaItem(id: 'e02-m1', mediaAssetId: 'ma-endo02-xr', pathOrUrl: 'assets/clinical/endo02_upper6_retreat.jpg', mediaType: ClinicalMediaType.radiograph, stageLabelEn: 'Retreatment Radiographs', stageLabelAr: 'أشعة إعادة العلاج', captionEn: 'Preoperative, master cone, and obturation radiographs for Upper 6.', captionAr: 'أشعة قبل العلاج والقمع الرئيسي والحشو النهائي للضرس العلوي السادس.', sortOrder: 1),
        ],
      ),

      // 9. DRAFT CASE (awaiting doctor review & consent confirmation in CMS!)
      ClinicalCase(
        id: 'case-rest-06-draft',
        slug: 'endo-retreatment-dme-ids-direct-overlay',
        categoryId: catRestorativeId,
        status: CaseStatus.draft,
        titleEn: 'Endo Retreatment, DME, IDS, RC & Direct Overlay',
        titleAr: 'إعادة علاج عصب ورفع حواف عميقة وترميم مباشر',
        patientSummaryEn:
            'Draft imported from PDF page 21 — pending final clinical summary review and patient consent confirmation before publishing.',
        patientSummaryAr:
            'مسودة مستوردة من صفحة 21 في البورتفوليو — بانتظار مراجعة الطبيب وتأكيد إذن النشر قبل الظهور للجمهور.',
        clinicalDescriptionEn:
            'Endodontic retreatment combined with deep marginal elevation (DME), immediate dentin sealing (IDS), resin coating (RC), and direct composite overlay.',
        clinicalDescriptionAr:
            'إعادة علاج جذور مع رفع الحواف العميقة (DME) والعزل الفوري للعاج (IDS) وتبطين الراتنج (RC) وترميم مباشر.',
        tags: const ['Draft', 'DME', 'IDS', 'Direct Overlay'],
        coverImagePath: 'assets/clinical/rest06_final.jpg',
        isFeatured: false,
        displayOrder: 9,
        sourcePdfPages: const [21],
        internalNotes: 'Confirm exact tooth number and verify patient publication consent prior to publishing.',
        piiCleared: true,
        permissionConfirmed: false,
        publishedRevision: 0,
        updatedAt: now,
        stages: const [
          CaseStage(id: 'r06-s1', order: 1, titleEn: 'Preoperative Assessment', titleAr: 'التقييم قبل العلاج'),
          CaseStage(id: 'r06-s2', order: 2, titleEn: 'Access & DME', titleAr: 'فتح الحجرة ورفع الحواف'),
          CaseStage(id: 'r06-s3', order: 3, titleEn: 'IDS, RC & Direct Overlay', titleAr: 'العزل الفوري والترميم المباشر'),
        ],
        media: const [
          CaseMediaItem(id: 'r06-m1', mediaAssetId: 'ma-rest06-1', pathOrUrl: 'assets/clinical/rest06_preop.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Preoperative', stageLabelAr: 'قبل العلاج', sortOrder: 1),
          CaseMediaItem(id: 'r06-m2', mediaAssetId: 'ma-rest06-2', pathOrUrl: 'assets/clinical/rest06_access.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Access', stageLabelAr: 'فتح الحجرة', sortOrder: 2),
          CaseMediaItem(id: 'r06-m3', mediaAssetId: 'ma-rest06-3', pathOrUrl: 'assets/clinical/rest06_ids_rc.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'IDS & RC', stageLabelAr: 'العزل الفوري للعاج', sortOrder: 3),
          CaseMediaItem(id: 'r06-m4', mediaAssetId: 'ma-rest06-4', pathOrUrl: 'assets/clinical/rest06_final.jpg', mediaType: ClinicalMediaType.clinicalPhoto, stageLabelEn: 'Final Overlay', stageLabelAr: 'الترميم النهائي', sortOrder: 4),
        ],
      ),

      // 10. DRAFT CASE (PDF p. 31 Surgical Lower 8)
      ClinicalCase(
        id: 'case-surg-02-draft',
        slug: 'partially-impacted-and-curved-lower-8',
        categoryId: catSurgeryId,
        status: CaseStatus.draft,
        titleEn: 'Partially Impacted & Severely Curved Lower 8 Extractions',
        titleAr: '',
        patientSummaryEn:
            'Draft surgical cases from PDF page 31 awaiting Arabic translation and publication permission check.',
        patientSummaryAr: '',
        clinicalDescriptionEn:
            'Two complex lower third molar extractions: a partially impacted lower 8 and a severely curved root lower 8 documented with radiographs and extracted specimens.',
        clinicalDescriptionAr: '',
        tags: const ['Lower 8', 'Curved Roots', 'Draft'],
        coverImagePath: 'assets/clinical/surg02_curved_lower8.jpg',
        isFeatured: false,
        displayOrder: 10,
        sourcePdfPages: const [31],
        internalNotes: 'Needs Arabic translation and doctor confirmation whether to split into 2 separate cases.',
        piiCleared: true,
        permissionConfirmed: false,
        publishedRevision: 0,
        updatedAt: now,
        stages: const [
          CaseStage(id: 's02-s1', order: 1, titleEn: 'Radiographic Assessment & Extraction', titleAr: 'التقييم الإشعاعي والخلع'),
        ],
        media: const [
          CaseMediaItem(id: 's02-m1', mediaAssetId: 'ma-surg02-1', pathOrUrl: 'assets/clinical/surg02_partial_lower8.jpg', mediaType: ClinicalMediaType.radiograph, stageLabelEn: 'Partially Impacted Lower 8', stageLabelAr: 'ضرس عقل سفلي مطمور جزئياً', sortOrder: 1),
          CaseMediaItem(id: 's02-m2', mediaAssetId: 'ma-surg02-2', pathOrUrl: 'assets/clinical/surg02_curved_lower8.jpg', mediaType: ClinicalMediaType.radiograph, stageLabelEn: 'Severely Curved Lower 8', stageLabelAr: 'ضرس عقل سفلي شديد الانحناء', sortOrder: 2),
        ],
      ),
    ];
  }

  static List<MediaAssetItem> initialMediaLibrary(List<ClinicalCase> cases) {
    final now = DateTime(2026, 11, 30, 12, 0);
    final items = <MediaAssetItem>[
      MediaAssetItem(
        id: 'ma-doc-portrait',
        fileName: 'doctor_portrait.jpg',
        pathOrUrl: 'assets/clinical/doctor_portrait.jpg',
        altEn: 'Portrait of Dr. Muhammad Magdy Sakr',
        altAr: 'صورة شخصية للدكتور محمد مجدي صقر',
        isPublic: true,
        uploadedAt: now,
      ),
      MediaAssetItem(
        id: 'ma-doc-grad',
        fileName: 'doctor_graduation.jpg',
        pathOrUrl: 'assets/clinical/doctor_graduation.jpg',
        altEn: 'Dr. Muhammad Magdy Sakr graduation at ACU',
        altAr: 'تخرج د. محمد مجدي صقر من جامعة الأهرام الكندية',
        isPublic: true,
        uploadedAt: now,
      ),
      MediaAssetItem(
        id: 'ma-doc-action',
        fileName: 'doctor_clinical_bw.jpg',
        pathOrUrl: 'assets/clinical/doctor_clinical_bw.jpg',
        altEn: 'Dr. Muhammad Magdy Sakr performing a dental procedure',
        altAr: 'د. محمد مجدي صقر أثناء إجراء سريري',
        isPublic: true,
        uploadedAt: now,
      ),
    ];

    final seen = <String>{for (final m in items) m.id};
    for (final c in cases) {
      for (final m in c.media) {
        if (seen.add(m.mediaAssetId)) {
          items.add(
            MediaAssetItem(
              id: m.mediaAssetId,
              fileName: m.pathOrUrl.split('/').last,
              pathOrUrl: m.pathOrUrl,
              altEn: m.captionEn.isNotEmpty ? m.captionEn : m.stageLabelEn,
              altAr: m.captionAr.isNotEmpty ? m.captionAr : m.stageLabelAr,
              piiCleared: c.piiCleared,
              permissionConfirmed: c.permissionConfirmed,
              isPublic: c.status == CaseStatus.published,
              uploadedAt: now,
            ),
          );
        }
      }
    }
    return items;
  }
}

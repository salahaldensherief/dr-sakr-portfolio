import 'package:flutter/material.dart';
import '../models/dental_case.dart';
import '../models/service_item.dart';
import 'image_assets.dart';

class SiteConfig {
  static const String doctorName = 'Dr. Muhammad Magdy Sakr';
  static const String doctorFirstName = 'DR. MUHAMMAD MAGDY';
  static const String doctorLastName = 'SAKR DENTAL';
  static const String doctorTitle = 'General Dental Practitioner | Restorative & Aesthetic Dentistry';
  
  static const String heroBadge = 'ESTHETIC & RESTORATIVE DENTISTRY';
  static const String heroTitlePart1 = 'Clinical Mastery.';
  static const String heroTitlePart2 = 'Exceptional Smiles.';
  static const String heroDescription = 'Dr. Muhammad Magdy Sakr specializes in minimally invasive protocols and bio-emulation, ensuring every restoration mimics the natural beauty of your teeth with high-magnification precision.';
  static const String heroPrimaryCta = 'View Clinical Cases';
  static const String heroSecondaryCta = 'Contact Expert';

  static const String workflowHeader = 'Modern Protocols';
  static const String workflowTitle = 'Clinical Workflow & Technology';

  static const String casesHeader = 'Clinical Excellence';
  static const String casesTitle = 'Documented Success Cases';

  static const String contactEmail = 'contact@drsakr.com';
  static const String whatsappNumber = '+20123456789';
  static const String instagramHandle = '@dr.sakr';
  static const String linkedinProfile = 'dr-sakr';
}

class MockData {
  static const String doctorImagePath = ImageAssets.doctorProfile;

  static const List<DentalCaseModel> cases = [
    DentalCaseModel(
      id: '1',
      title: 'Anterior Aesthetic Restoration',
      description: 'Class IV fracture restored with multi-layered composite resin using bio-emulation protocols.',
      images: CaseImagePair(
        before: ImageAssets.case1Before,
        after: ImageAssets.case1After,
      ),
      category: CaseCategory.anterior,
      clinicalSteps: [
        'Shade mapping and mock-up',
        'Rubber dam isolation (W8A clamp)',
        'Selective etching protocol',
        'Palatal shell construction (Incisal Medium)',
        'Dentin layering and mamelon characterization',
        'Final polishing with Sof-Lex discs'
      ],
      materialsUsed: '3M Filtek Z350 XT, Tokuyama Estelite Asteria',
    ),
    DentalCaseModel(
      id: '2',
      title: 'Posterior Bio-Mimetic Composite',
      description: 'Replacement of failing amalgam with high-precision direct composite under rubber dam.',
      images: CaseImagePair(
        before: ImageAssets.case2Before,
        after: ImageAssets.case2After,
      ),
      category: CaseCategory.posterior,
      clinicalSteps: [
        'Amalgam removal and cavity disinfection',
        'Garrison Matrix System placement',
        'Bonding with Clearfil SE Bond 2',
        'Injection molding technique'
      ],
      materialsUsed: 'Clearfil AP-X, Garrison Matrices',
    ),
    DentalCaseModel(
      id: '3',
      title: 'Veneer Smile Makeover',
      description: 'Minimally invasive preparation for E-max veneers to correct alignment and shade.',
      images: CaseImagePair(
        before: ImageAssets.case3Before,
        after: ImageAssets.case3After,
      ),
      category: CaseCategory.veneers,
      clinicalSteps: [
        'Digital Smile Design (DSD)',
        'Mock-up try-in',
        'Minimal preparation (0.3mm)',
        'Adhesive cementation'
      ],
      materialsUsed: 'Ivoclar E-max, Variolink Esthetic',
    ),
    DentalCaseModel(
      id: '4',
      title: 'Composite Edge Bonding',
      description: 'Conservative restoration of incisal wear and chipping.',
      images: CaseImagePair(
        before: ImageAssets.case4Before,
        after: ImageAssets.case4After,
      ),
      category: CaseCategory.anterior,
      clinicalSteps: [
        'Analysis of functional guidance',
        'Minimal beveling',
        'Polychromatic layering',
        'High-gloss polishing'
      ],
      materialsUsed: 'Empress Direct',
    ),
    DentalCaseModel(
      id: '5',
      title: 'Endodontic Re-treatment',
      description: 'Complex re-treatment of a failing root canal using rotary systems.',
      images: CaseImagePair(
        before: ImageAssets.case5Before,
        after: ImageAssets.case5After,
      ),
      category: CaseCategory.endo,
      clinicalSteps: [
        'Removal of old gutta-percha',
        'Canal disinfection with NaOCl 5.25%',
        'Warm vertical compaction',
      ],
      materialsUsed: 'Protaper Gold, AH Plus Sealer',
    ),
  ];

  static const List<ServiceItem> workflows = [
    ServiceItem(
      title: 'Rubber Dam Isolation',
      description: 'Absolute moisture control for predictable bonding and clinical excellence.',
      icon: Icons.security,
    ),
    ServiceItem(
      title: 'Digital Smile Design',
      description: 'Planning aesthetic outcomes with precision before the first drill.',
      icon: Icons.computer,
    ),
    ServiceItem(
      title: 'Rotary Endodontics',
      description: 'Advanced canal cleaning protocols for long-term success.',
      icon: Icons.precision_manufacturing,
    ),
    ServiceItem(
      title: 'Bio-Emulation',
      description: 'Mimicking natural tooth structure with advanced layering techniques.',
      icon: Icons.auto_awesome,
    ),
  ];
}

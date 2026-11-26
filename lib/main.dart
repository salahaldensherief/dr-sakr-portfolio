import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'theme/app_theme.dart';
import 'widgets/nav_bar.dart';
import 'sections/hero_section.dart';
import 'sections/cases_gallery.dart';
import 'sections/workflow_section.dart';
import 'sections/footer.dart';
import 'l10n/app_localizations.dart';

// Language Controller
final ValueNotifier<Locale> languageNotifier = ValueNotifier(const Locale('en'));

void main() {
  runApp(const DentistPortfolioApp());
}

class DentistPortfolioApp extends StatelessWidget {
  const DentistPortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: languageNotifier,
      builder: (context, locale, child) {
        return MaterialApp(
          title: 'Dr. Muhammad Magdy Sakr | Dental Portfolio',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.darkTheme,
          locale: locale,
          supportedLocales: const [
            Locale('en', ''),
            Locale('ar', ''),
          ],
          localizationsDelegates: const [
            AppLocalizationsDelegate(),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const HomePage(),
        );
      },
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();

  final GlobalKey _heroKey = GlobalKey();
  final GlobalKey _casesKey = GlobalKey();
  final GlobalKey _workflowKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();

  void _scrollToSection(GlobalKey key) {
    final context = key.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      endDrawer: Drawer(
        backgroundColor: AppColors.background,
        child: ListView(
          padding: const EdgeInsets.all(32),
          children: [
            DrawerHeader(
              child: Center(
                child: Text(
                  l10n.translate('doctor_last_name'),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            _buildDrawerItem(l10n.translate('nav_home'), Icons.home, () => _scrollToSection(_heroKey)),
            _buildDrawerItem(l10n.translate('nav_cases'), Icons.folder_shared, () => _scrollToSection(_casesKey)),
            _buildDrawerItem(l10n.translate('nav_workflow'), Icons.auto_graph, () => _scrollToSection(_workflowKey)),
            _buildDrawerItem(l10n.translate('nav_contact'), Icons.contact_mail, () => _scrollToSection(_contactKey)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        child: Column(
          children: [
            NavBar(
              onHomeTap: () => _scrollToSection(_heroKey),
              onCasesTap: () => _scrollToSection(_casesKey),
              onWorkflowTap: () => _scrollToSection(_workflowKey),
              onContactTap: () => _scrollToSection(_contactKey),
            ),
            HeroSection(key: _heroKey),
            CasesGallery(key: _casesKey),
            WorkflowSection(key: _workflowKey),
            Footer(key: _contactKey),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: const TextStyle(color: AppColors.textPrimary)),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }
}

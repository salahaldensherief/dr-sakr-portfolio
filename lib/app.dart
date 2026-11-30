import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/l10n/app_localizations.dart';
import 'core/l10n/locale_cubit.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/bloc_provider_scope.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/portfolio_repository.dart';
import 'features/admin_dashboard/presentation/admin_cubit.dart';
import 'features/admin_dashboard/presentation/auth_cubit.dart';
import 'features/public_portfolio/presentation/public_portfolio_cubit.dart';

class DentalPortfolioApp extends StatefulWidget {
  final PortfolioRepository portfolioRepository;
  final AuthRepository authRepository;

  const DentalPortfolioApp({
    super.key,
    required this.portfolioRepository,
    required this.authRepository,
  });

  @override
  State<DentalPortfolioApp> createState() => _DentalPortfolioAppState();
}

class _DentalPortfolioAppState extends State<DentalPortfolioApp> {
  late final AuthCubit _authCubit;
  late final PublicPortfolioCubit _publicCubit;
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _authCubit = AuthCubit(widget.authRepository);
    _publicCubit = PublicPortfolioCubit(widget.portfolioRepository);
    _appRouter = AppRouter(authCubit: _authCubit);
    // Trigger initial public load outside BlocProvider.create
    _publicCubit.load();
  }

  @override
  void dispose() {
    _appRouter.router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProviderScope(
      providers: [
        (child) => BlocProvider<LocaleCubit>(create: (_) => LocaleCubit(), child: child),
        (child) => BlocProvider<AuthCubit>(create: (_) => _authCubit, child: child),
        (child) => BlocProvider<PublicPortfolioCubit>(create: (_) => _publicCubit, child: child),
        (child) => BlocProvider<AdminCubit>(
              create: (_) => AdminCubit(widget.portfolioRepository),
              child: child,
            ),
      ],
      child: BlocBuilder<LocaleCubit, Locale>(
        buildWhen: (p, c) => p.languageCode != c.languageCode,
        builder: (context, locale) {
          return MaterialApp.router(
            title: 'Dr. Muhammad Magdy Sakr | Dental Portfolio',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme(locale),
            locale: locale,
            supportedLocales: const [
              Locale('en'),
              Locale('ar'),
            ],
            localizationsDelegates: const [
              AppLocalizationsDelegate(),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: _appRouter.router,
          );
        },
      ),
    );
  }
}

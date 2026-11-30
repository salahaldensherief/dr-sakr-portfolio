import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';
import 'core/config/app_env.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/local_portfolio_repository.dart';
import 'data/repositories/supabase_portfolio_repository.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/portfolio_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final PortfolioRepository portfolioRepository;
  final AuthRepository authRepository;

  if (AppEnv.isSupabaseConfigured) {
    await Supabase.initialize(
      url: AppEnv.supabaseUrl,
      publishableKey: AppEnv.supabaseAnonKey,
    );
    final client = Supabase.instance.client;
    portfolioRepository = SupabasePortfolioRepository(client);
    authRepository = SupabaseAuthRepository(client);
    await authRepository.restoreSession();
  } else {
    portfolioRepository = LocalPortfolioRepository();
    authRepository = LocalPreviewAuthRepository();
  }

  runApp(
    DentalPortfolioApp(
      portfolioRepository: portfolioRepository,
      authRepository: authRepository,
    ),
  );
}

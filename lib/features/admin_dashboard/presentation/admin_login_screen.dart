import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/l10n/locale_cubit.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../data/repositories/auth_repository_impl.dart';
import '../../public_portfolio/presentation/public_portfolio_state.dart';
import 'auth_cubit.dart';
import 'auth_state.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    final isCloud = context.read<AuthCubit>().isCloudAuth;
    if (!isCloud) {
      _emailCtrl.text = LocalPreviewAuthRepository.previewEmail;
      _passwordCtrl.text = LocalPreviewAuthRepository.previewPassword;
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await context.read<AuthCubit>().signIn(
          email: _emailCtrl.text,
          password: _passwordCtrl.text,
        );
    if (ok && mounted) {
      context.go('/admin');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isCloud = context.read<AuthCubit>().isCloudAuth;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
                  child: BlocBuilder<AuthCubit, AuthState>(
                    buildWhen: (p, c) =>
                        p.status != c.status || p.errorMessage != c.errorMessage,
                    builder: (context, state) {
                      return Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.navy,
                                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                                  ),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.admin_panel_settings_outlined,
                                    color: AppColors.sandLight,
                                  ),
                                ),
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(52, 44),
                                  ),
                                  onPressed: () => context.read<LocaleCubit>().toggleLocale(),
                                  child: Text(l10n.t('switch_lang')),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              l10n.t('admin_login_title'),
                              style: const TextStyle(
                                color: AppColors.navy,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l10n.t('admin_login_subtitle'),
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13.5,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Container(
                              padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
                              decoration: BoxDecoration(
                                color: isCloud ? AppColors.successSoft : AppColors.infoSoft,
                                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isCloud
                                        ? l10n.t('admin_supabase_badge')
                                        : l10n.t('admin_local_badge'),
                                    style: TextStyle(
                                      color: isCloud ? AppColors.success : AppColors.navy,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 12,
                                    ),
                                  ),
                                  if (!isCloud) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      l10n.t('admin_local_hint'),
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (state.errorMessage != null) ...[
                              const SizedBox(height: AppSpacing.md),
                              Container(
                                padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
                                decoration: BoxDecoration(
                                  color: AppColors.dangerSoft,
                                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                                ),
                                child: Text(
                                  state.errorMessage!,
                                  style: const TextStyle(
                                    color: AppColors.danger,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.md),
                            TextFormField(
                              controller: _emailCtrl,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                labelText: l10n.t('admin_email'),
                                prefixIcon: const Icon(Icons.email_outlined),
                              ),
                              validator: (v) => (v == null || !v.contains('@'))
                                  ? l10n.t('validation_required')
                                  : null,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            TextFormField(
                              controller: _passwordCtrl,
                              obscureText: _obscure,
                              decoration: InputDecoration(
                                labelText: l10n.t('admin_password'),
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                                  ),
                                  onPressed: () => setState(() => _obscure = !_obscure),
                                ),
                              ),
                              onFieldSubmitted: (_) => _submit(),
                              validator: (v) => (v == null || v.isEmpty)
                                  ? l10n.t('validation_required')
                                  : null,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            AppButton(
                              label: l10n.t('admin_sign_in'),
                              icon: Icons.login,
                              isLoading: state.status == RequestStatus.loading,
                              expand: true,
                              onPressed: _submit,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            AppButton(
                              label: l10n.t('admin_view_public'),
                              variant: AppButtonVariant.text,
                              icon: Icons.public,
                              expand: true,
                              onPressed: () => context.go('/'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

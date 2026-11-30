import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../domain/entities/site_settings.dart';
import 'admin_cubit.dart';
import 'admin_state.dart';

class AdminInquiriesView extends StatelessWidget {
  const AdminInquiriesView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = DateFormat.yMd().add_Hm();

    return BlocBuilder<AdminCubit, AdminState>(
      builder: (context, state) {
        final ws = state.workspace;
        if (ws == null) return const Center(child: CircularProgressIndicator());

        return SingleChildScrollView(
          padding: EdgeInsetsDirectional.all(ResponsiveLayout.horizontalPadding(context)),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l10n.t('admin_nav_inquiries')} (${ws.inquiries.length})',
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.t('inquiry_disclaimer'),
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (ws.inquiries.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
                        child: Center(
                          child: Text(
                            l10n.t('no_inquiries'),
                            style: const TextStyle(color: AppColors.textSecondary),
                          ),
                        ),
                      ),
                    )
                  else
                    ...ws.inquiries.map(
                      (inq) => Padding(
                        padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.all(AppSpacing.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: AppSpacing.md,
                                  runSpacing: AppSpacing.xs,
                                  children: [
                                    Text(
                                      '${inq.senderName} • ${inq.contactChannel.toUpperCase()}: ${inq.contactValue}',
                                      style: const TextStyle(
                                        color: AppColors.navy,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    DropdownButton<InquiryStatus>(
                                      value: inq.status,
                                      items: [
                                        DropdownMenuItem(
                                          value: InquiryStatus.newInquiry,
                                          child: Text(l10n.t('inquiry_status_new')),
                                        ),
                                        DropdownMenuItem(
                                          value: InquiryStatus.contacted,
                                          child: Text(l10n.t('inquiry_status_contacted')),
                                        ),
                                        DropdownMenuItem(
                                          value: InquiryStatus.closed,
                                          child: Text(l10n.t('inquiry_status_closed')),
                                        ),
                                      ],
                                      onChanged: (next) {
                                        if (next != null) {
                                          context.read<AdminCubit>().updateInquiry(
                                                inq.id,
                                                next,
                                                inq.internalNote,
                                                l10n.t('saved_successfully'),
                                              );
                                        }
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(inq.message, style: const TextStyle(height: 1.5)),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  fmt.format(inq.createdAt),
                                  style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

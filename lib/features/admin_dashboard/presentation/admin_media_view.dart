import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_confirm_dialog.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../core/widgets/smart_media_image.dart';
import 'admin_cubit.dart';
import 'admin_state.dart';

class AdminMediaView extends StatelessWidget {
  const AdminMediaView({super.key});

  Future<void> _upload(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final res = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (res == null || res.files.isEmpty || !context.mounted) return;
    final f = res.files.first;
    final bytes = f.bytes;
    if (bytes == null || bytes.isEmpty) return;
    await context.read<AdminCubit>().uploadMedia(
          fileName: f.name,
          bytes: bytes,
          mimeType: 'image/${f.extension ?? 'jpeg'}',
          altEn: f.name,
          altAr: f.name,
          successMsg: l10n.t('saved_successfully'),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<AdminCubit, AdminState>(
      buildWhen: (p, c) => p.workspace != c.workspace,
      builder: (context, state) {
        final ws = state.workspace;
        if (ws == null) return const Center(child: CircularProgressIndicator());

        int usageCount(String id, String path) {
          return ws.draftCases
              .where(
                (c) =>
                    c.coverImagePath == path ||
                    c.media.any((m) => m.mediaAssetId == id || m.pathOrUrl == path),
              )
              .length;
        }

        return SingleChildScrollView(
          padding: EdgeInsetsDirectional.all(ResponsiveLayout.horizontalPadding(context)),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.sm,
                    children: [
                      Text(
                        '${l10n.t('admin_nav_media')} (${ws.mediaLibrary.length})',
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      AppButton(
                        label: l10n.t('upload_media'),
                        icon: Icons.upload_file_outlined,
                        onPressed: () => _upload(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 960
                          ? 4
                          : constraints.maxWidth >= 600
                              ? 2
                              : 1;
                      const gap = AppSpacing.md;
                      final cardW = (constraints.maxWidth - gap * (cols - 1)) / cols;
                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: ws.mediaLibrary.map((asset) {
                          final used = usageCount(asset.id, asset.pathOrUrl);
                          return SizedBox(
                            width: cardW,
                            child: Card(
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AspectRatio(
                                    aspectRatio: 4 / 3,
                                    child: Container(
                                      color: AppColors.radiographSurface,
                                      child: SmartMediaImage(
                                        pathOrUrl: asset.pathOrUrl,
                                        memoryBytes: asset.memoryBytes,
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          asset.fileName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: AppColors.navy,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Container(
                                              padding: const EdgeInsetsDirectional.symmetric(
                                                horizontal: 8,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: used > 0
                                                    ? AppColors.infoSoft
                                                    : AppColors.surfaceSubtle,
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                used > 0
                                                    ? '${l10n.t('media_used_in')}: $used'
                                                    : l10n.t('media_unused'),
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                            IconButton(
                                              tooltip: l10n.t('delete'),
                                              icon: Icon(
                                                Icons.delete_outline,
                                                size: 18,
                                                color: used > 0
                                                    ? AppColors.textMuted
                                                    : AppColors.danger,
                                              ),
                                              onPressed: used > 0
                                                  ? null
                                                  : () async {
                                                      final ok = await AppConfirmDialog.show(
                                                        context,
                                                        title: l10n.t('delete'),
                                                        message: asset.fileName,
                                                        isDestructive: true,
                                                      );
                                                      if (ok && context.mounted) {
                                                        await context
                                                            .read<AdminCubit>()
                                                            .deleteMedia(
                                                              asset.id,
                                                              l10n.t('saved_successfully'),
                                                            );
                                                      }
                                                    },
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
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

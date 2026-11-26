import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_layout.dart';
import '../l10n/app_localizations.dart';

class WorkflowSection extends StatelessWidget {
  const WorkflowSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      color: AppColors.surface.withOpacity(0.3),
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.sectionPadding, horizontal: AppDimensions.spaceM),
      child: Column(
        children: [
          Text(
            l10n.translate('workflow_header'),
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ).animate().fadeIn().slideY(begin: 0.3),
          const SizedBox(height: AppDimensions.spaceXS),
          Text(
            l10n.translate('workflow_title'),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.3),
          const SizedBox(height: 60),
          _buildGrid(context),
        ],
      ),
    );
  }

  Widget _buildGrid(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);
    final isTablet = ResponsiveLayout.isTablet(context);

    int crossAxisCount = 1;
    if (isDesktop) {
      crossAxisCount = 4;
    } else if (isTablet) {
      crossAxisCount = 2;
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppDimensions.maxContentWidth),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: MockData.workflows.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            childAspectRatio: isDesktop ? 1.3 : 1.5,
          ),
          itemBuilder: (context, index) {
            final item = MockData.workflows[index];
            return _WorkflowCard(item: item, index: index);
          },
        ),
      ),
    );
  }
}

class _WorkflowCard extends StatefulWidget {
  final dynamic item;
  final int index;
  const _WorkflowCard({required this.item, required this.index});

  @override
  State<_WorkflowCard> createState() => _WorkflowCardState();
}

class _WorkflowCardState extends State<_WorkflowCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: 300.ms,
        padding: const EdgeInsets.all(AppDimensions.spaceM),
        decoration: BoxDecoration(
          color: _isHovered ? AppColors.surface : AppColors.surface.withOpacity(0.5),
          borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          border: Border.all(color: _isHovered ? AppColors.primary : AppColors.border),
          boxShadow: _isHovered 
            ? [BoxShadow(color: AppColors.primary.withOpacity(0.1), blurRadius: 20, spreadRadius: 5)]
            : null,
        ),
        transform: Matrix4.identity()..translate(0, _isHovered ? -10 : 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: 300.ms,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _isHovered ? AppColors.primary : AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                widget.item.icon, 
                color: _isHovered ? Colors.white : AppColors.primary, 
                size: 24
              ),
            ),
            const SizedBox(height: AppDimensions.spaceM),
            Text(
              widget.item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppDimensions.spaceXS),
            Expanded(
              child: Text(
                widget.item.description,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  height: 1.4,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (widget.index * 100).ms).slideY(begin: 0.1);
  }
}

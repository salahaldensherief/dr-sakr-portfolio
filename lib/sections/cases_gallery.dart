import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/dental_case.dart';
import '../data/mock_data.dart';
import '../theme/app_theme.dart';
import '../widgets/before_after_slider.dart';
import '../widgets/responsive_layout.dart';
import '../l10n/app_localizations.dart';

class CasesGallery extends StatefulWidget {
  const CasesGallery({super.key});

  @override
  State<CasesGallery> createState() => _CasesGalleryState();
}

class _CasesGalleryState extends State<CasesGallery> {
  CaseCategory _selectedCategory = CaseCategory.all;

  @override
  Widget build(BuildContext context) {
    final filteredCases = _selectedCategory == CaseCategory.all
        ? MockData.cases
        : MockData.cases.where((c) => c.category == _selectedCategory).toList();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.sectionPadding, horizontal: AppDimensions.spaceM),
      child: Column(
        children: [
          _buildHeader(context),
          const SizedBox(height: 40),
          _buildFilters(context),
          const SizedBox(height: 60),
          _buildGrid(filteredCases),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Text(
          l10n.translate('cases_header'),
          style: const TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: AppDimensions.spaceXS),
        Text(
          l10n.translate('cases_title'),
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ).animate().fadeIn();
  }

  Widget _buildFilters(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: AppDimensions.spaceXS,
      runSpacing: AppDimensions.spaceXS,
      children: CaseCategory.values.map((cat) {
        final isSelected = _selectedCategory == cat;
        return ChoiceChip(
          label: Text(l10n.translate(cat.name).toUpperCase()),
          selected: isSelected,
          onSelected: (val) => setState(() => _selectedCategory = cat),
          selectedColor: AppColors.primary,
          backgroundColor: AppColors.surface,
          labelStyle: TextStyle(
            color: isSelected ? Colors.white : AppColors.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusS),
            side: BorderSide(
              color: isSelected ? AppColors.primary : AppColors.border,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildGrid(List<DentalCaseModel> cases) {
    return LayoutBuilder(builder: (context, constraints) {
      final crossAxisCount = ResponsiveLayout.isDesktop(context) ? 2 : 1;

      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: AppDimensions.spaceL,
          mainAxisSpacing: AppDimensions.spaceL,
          childAspectRatio: 1.2,
        ),
        itemCount: cases.length,
        itemBuilder: (context, index) {
          final dentalCase = cases[index];
          return _buildCaseCard(dentalCase);
        },
      );
    });
  }

  Widget _buildCaseCard(DentalCaseModel dentalCase) {
    final l10n = AppLocalizations.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusL),
        border: Border.all(color: AppColors.border),
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: BeforeAfterSlider(
                  beforeImage: dentalCase.images.before,
                  afterImage: dentalCase.images.after,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppDimensions.spaceM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dentalCase.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spaceXS),
                    Text(
                      dentalCase.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spaceS),
                    TextButton(
                      onPressed: () => _showCaseDetails(dentalCase),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l10n.translate('view_details')),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward, size: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Positioned(
            top: 12,
            right: 12,
            child: IconButton(
              onPressed: () => _showFullScreenGallery(dentalCase),
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.fullscreen, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms * MockData.cases.indexOf(dentalCase));
  }

  void _showFullScreenGallery(DentalCaseModel dentalCase) {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 32),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            Expanded(
              child: PageView(
                children: [
                  _buildFullScreenItem(dentalCase.images.before, 'BEFORE - ${dentalCase.title}'),
                  _buildFullScreenItem(dentalCase.images.after, 'AFTER - ${dentalCase.title}'),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                l10n.translate('swipe_hint'),
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFullScreenItem(String imageUrl, String label) {
    return Column(
      children: [
        Expanded(
          child: InteractiveViewer(
            panEnabled: true,
            minScale: 0.5,
            maxScale: 4.0,
            child: Image.asset(
              imageUrl,
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  void _showCaseDetails(DentalCaseModel dentalCase) {
    final l10n = AppLocalizations.of(context);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppDimensions.radiusXL)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(AppDimensions.spaceL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildModalHandle(),
                const SizedBox(height: AppDimensions.spaceL),
                Text(
                  dentalCase.title,
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: AppDimensions.spaceM),
                BeforeAfterSlider(
                  beforeImage: dentalCase.images.before,
                  afterImage: dentalCase.images.after,
                  height: 500,
                ),
                const SizedBox(height: AppDimensions.spaceL),
                Text(
                  l10n.translate('clinical_steps'),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: AppDimensions.spaceS),
                ...dentalCase.clinicalSteps.map((step) => _buildClinicalStep(step)),
                const SizedBox(height: AppDimensions.spaceM),
                Text(
                  l10n.translate('materials_used'),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: AppDimensions.spaceXS),
                Text(dentalCase.materialsUsed, style: const TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildModalHandle() {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildClinicalStep(String step) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spaceXS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check, color: AppColors.primary, size: 18),
          const SizedBox(width: AppDimensions.spaceS),
          Expanded(child: Text(step)),
        ],
      ),
    );
  }
}

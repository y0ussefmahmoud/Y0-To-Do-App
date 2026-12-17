// Developed by:
// - English: Eng / Youssef Mahmoud Abdelgawad
// - Business Website: https://y0ussef.com/
// - Whatsapp: https://wa.me/Y0ussefmahmoud
// - Company Website: https://y0techsolutions.y0ussef.com
// - Contact Email: info@Y0ussef.com

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../l10n/l10n_extension.dart';
import '../../../theme/y0_design_system.dart';
import '../../../widgets/neo_morphic_card.dart';
import '../../../providers/search_provider.dart';
import '../../../providers/task_provider.dart';

/// Search input bar and quick filter tag strip.
/// 
/// Allows users to perform full-text queries against tasks and
/// trigger one-tap quick filter tags (high priority, today, overdue, work, study).
class SearchSection extends ConsumerStatefulWidget {
  const SearchSection({super.key});

  @override
  ConsumerState<SearchSection> createState() => _SearchSectionState();
}

class _SearchSectionState extends ConsumerState<SearchSection> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quickTags = [
      context.l10n.quickTagHighPriority,
      context.l10n.quickTagTodayTasks,
      context.l10n.quickTagOverdue,
      context.l10n.quickTagWork,
      context.l10n.quickTagStudy,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search Bar Input
        NeoMorphicCard(
          isInset: true,
          padding: const EdgeInsets.symmetric(
            horizontal: Y0DesignSystem.spacing3,
            vertical: Y0DesignSystem.spacing3,
          ),
          child: Row(
            children: [
              Icon(
                Icons.search,
                color: context.colorScheme.onSurfaceVariant,
                size: 20,
              ),
              const SizedBox(width: Y0DesignSystem.spacing2),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  style: TextStyle(
                    color: context.colorScheme.onSurface,
                  ),
                  decoration: InputDecoration(
                    hintText: context.l10n.searchHint,
                    hintStyle: TextStyle(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                  onChanged: (value) {
                    ref.read(searchProvider.notifier).updateQuery(
                      value,
                      ref.read(tasksProvider),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Y0DesignSystem.spacing2),
        // Horizontal quick filter suggestions
        SizedBox(
          height: 32,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: quickTags.map((tag) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: GestureDetector(
                onTap: () {
                  _searchController.text = tag;
                  ref.read(searchProvider.notifier).updateQuery(
                    tag,
                    ref.read(tasksProvider),
                  );
                },
                child: NeoMorphicCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Y0DesignSystem.spacing2,
                    vertical: 4,
                  ),
                  child: Text(
                    tag,
                    style: context.textTheme.labelSmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            )).toList(),
          ),
        ),
      ],
    );
  }
}

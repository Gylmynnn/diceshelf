import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/constants/colors.dart';
import '../../../core/services/localization_service.dart';
import '../../../data/models/highlight.dart';
import '../../library/widgets/empty_state.dart';
import '../controllers/highlights_controller.dart';

class HighlightsView extends GetView<HighlightsController> {
  const HighlightsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = Get.find<LocalizationService>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Text(l10n.tr('highlights'))),
        actions: [
          IconButton(
            icon: const Icon(Iconsax.search_normal),
            onPressed: controller.toggleSearch,
            tooltip: l10n.tr('search'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Obx(() => _buildSearchBar(l10n, theme)),
          Expanded(
            child: Obx(() {
              // Access search query to make Obx react
              final _ = controller.searchQuery.value;
              final groups = controller.filteredGroups;

              if (controller.groups.isEmpty) {
                return EmptyState(
                  icon: Icons.highlight_rounded,
                  title: l10n.tr('noHighlights'),
                  description: l10n.tr('noHighlightsDescription'),
                );
              }

              if (groups.isEmpty) {
                return EmptyState(
                  icon: Iconsax.search_normal,
                  title: l10n
                      .tr('noSearchResults')
                      .replaceAll('{query}', controller.searchQuery.value),
                  description: '',
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: groups.length,
                itemBuilder: (context, index) {
                  final group = groups[index];
                  return _buildDocumentGroup(group, l10n, theme);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(LocalizationService l10n, ThemeData theme) {
    if (!controller.isSearchVisible.value) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: TextField(
        autofocus: true,
        onChanged: controller.updateSearchQuery,
        decoration: InputDecoration(
          hintText: l10n.tr('searchHighlights'),
          prefixIcon: const Icon(Iconsax.search_normal, size: 20),
          suffixIcon: IconButton(
            icon: const Icon(Icons.close_rounded, size: 20),
            onPressed: controller.toggleSearch,
          ),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.3),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.3),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: theme.colorScheme.primary),
          ),
          filled: true,
          fillColor: theme.colorScheme.surfaceContainerHighest,
        ),
      ),
    );
  }

  Widget _buildDocumentGroup(
    DocumentHighlightGroup group,
    LocalizationService l10n,
    ThemeData theme,
  ) {
    return Obx(() {
      final isExpanded =
          controller.expandedDocumentId.value == group.documentId;

      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            // Document header - tap to expand/collapse
            InkWell(
              onTap: () => controller.toggleExpanded(group.documentId),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.picture_as_pdf_rounded,
                        color: theme.colorScheme.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            group.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n
                                .tr('highlightCount')
                                .replaceAll('{count}', '${group.count}'),
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0.0,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.expand_more_rounded,
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Expandable highlights list
            AnimatedCrossFade(
              firstChild: const SizedBox(width: double.infinity),
              secondChild: Column(
                children: [
                  Divider(
                    height: 1,
                    color: theme.dividerColor.withValues(alpha: 0.3),
                  ),
                  ...group.highlights.map(
                    (h) => _buildHighlightItem(h, l10n, theme),
                  ),
                ],
              ),
              crossFadeState: isExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 200),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildHighlightItem(
    Highlight highlight,
    LocalizationService l10n,
    ThemeData theme,
  ) {
    return InkWell(
      onTap: () => controller.openDocument(highlight),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Color indicator
            Container(
              width: 4,
              height: 40,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                color: highlight.color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            // Highlight content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l10n.tr('page')} ${highlight.pageIndex + 1}',
                    style: TextStyle(
                      fontSize: 11,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: highlight.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      highlight.text,
                      style: TextStyle(
                        fontSize: 13,
                        color: theme.colorScheme.onSurface,
                        height: 1.4,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (highlight.note != null && highlight.note!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.note_rounded,
                          size: 13,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.4,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            highlight.note!,
                            style: TextStyle(
                              fontSize: 11,
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.4,
                              ),
                              fontStyle: FontStyle.italic,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            // Delete button
            IconButton(
              icon: Icon(
                Icons.delete_outline_rounded,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                size: 18,
              ),
              onPressed: () => _showDeleteDialog(highlight, l10n, theme),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(
    Highlight highlight,
    LocalizationService l10n,
    ThemeData theme,
  ) {
    Get.dialog(
      AlertDialog(
        backgroundColor: theme.colorScheme.surface,
        title: Text(
          l10n.tr('deleteHighlight'),
          style: TextStyle(color: theme.colorScheme.onSurface),
        ),
        content: Text(
          highlight.text.length > 50
              ? '${highlight.text.substring(0, 50)}...'
              : highlight.text,
          style: TextStyle(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              l10n.tr('cancel'),
              style: TextStyle(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              controller.deleteHighlight(highlight);
              Get.back();
            },
            child: Text(
              l10n.tr('delete'),
              style: const TextStyle(color: EverblushColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

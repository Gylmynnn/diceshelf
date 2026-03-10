import 'package:get/get.dart';

import '../../../core/services/storage_service.dart';
import '../../../data/models/highlight.dart';
import '../../../data/models/pdf_document.dart';

/// Represents a group of highlights belonging to one PDF document.
class DocumentHighlightGroup {
  final String documentId;
  final PdfDocument? document;
  final List<Highlight> highlights;

  DocumentHighlightGroup({
    required this.documentId,
    required this.document,
    required this.highlights,
  });

  String get title => document?.title ?? 'Unknown Document';
  int get count => highlights.length;
}

class HighlightsController extends GetxController {
  final _storageService = Get.find<StorageService>();

  final RxList<DocumentHighlightGroup> groups = <DocumentHighlightGroup>[].obs;

  /// Track which document group is currently expanded (null = none).
  final RxnString expandedDocumentId = RxnString(null);

  /// Search
  final RxString searchQuery = ''.obs;
  final RxBool isSearchVisible = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadHighlights();
  }

  void loadHighlights() {
    final allHighlights = _storageService.highlightsBox.values.toList();
    allHighlights.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    // Group highlights by documentId
    final Map<String, List<Highlight>> grouped = {};
    for (final highlight in allHighlights) {
      grouped.putIfAbsent(highlight.documentId, () => []);
      grouped[highlight.documentId]!.add(highlight);
    }

    // Build groups with document info
    final result = <DocumentHighlightGroup>[];
    for (final entry in grouped.entries) {
      final doc = _storageService.documentsBox.get(entry.key);
      result.add(
        DocumentHighlightGroup(
          documentId: entry.key,
          document: doc,
          highlights: entry.value,
        ),
      );
    }

    // Sort groups by most recent highlight
    result.sort((a, b) {
      final aDate = a.highlights.first.createdAt;
      final bDate = b.highlights.first.createdAt;
      return bDate.compareTo(aDate);
    });

    groups.assignAll(result);
  }

  void toggleExpanded(String documentId) {
    if (expandedDocumentId.value == documentId) {
      expandedDocumentId.value = null;
    } else {
      expandedDocumentId.value = documentId;
    }
  }

  /// Toggle search bar visibility
  void toggleSearch() {
    isSearchVisible.value = !isSearchVisible.value;
    if (!isSearchVisible.value) {
      searchQuery.value = '';
    }
  }

  /// Update search query
  void updateSearchQuery(String query) {
    searchQuery.value = query;
  }

  /// Get filtered groups based on search query.
  /// Matches against document title and highlight text.
  List<DocumentHighlightGroup> get filteredGroups {
    final query = searchQuery.value.toLowerCase().trim();
    if (query.isEmpty) return groups.toList();

    return groups.where((group) {
      // Match document title
      if (group.title.toLowerCase().contains(query)) return true;
      // Match any highlight text or note
      return group.highlights.any(
        (h) =>
            h.text.toLowerCase().contains(query) ||
            (h.note?.toLowerCase().contains(query) ?? false),
      );
    }).toList();
  }

  Future<void> deleteHighlight(Highlight highlight) async {
    await _storageService.highlightsBox.delete(highlight.id);

    // Update the group
    final groupIndex = groups.indexWhere(
      (g) => g.documentId == highlight.documentId,
    );
    if (groupIndex != -1) {
      final group = groups[groupIndex];
      group.highlights.remove(highlight);
      if (group.highlights.isEmpty) {
        groups.removeAt(groupIndex);
        if (expandedDocumentId.value == highlight.documentId) {
          expandedDocumentId.value = null;
        }
      } else {
        groups.refresh();
      }
    }
  }

  void openDocument(Highlight highlight) {
    // Get fresh document from storage to ensure we have latest data
    final doc = _storageService.documentsBox.get(highlight.documentId);
    if (doc != null) {
      // Pass both document and highlight info to jump to the highlight
      Get.toNamed(
        '/pdf-viewer',
        arguments: {'document': doc, 'jumpToHighlight': highlight},
      );
    }
  }
}

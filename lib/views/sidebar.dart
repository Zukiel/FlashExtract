import 'package:flutter/material.dart';

import 'folders_and_flashcards.dart';
import '../models/flashcard.dart';
import '../models/study_folder.dart';
import 'theme.dart';

class FoldersAndUnsortedSidebarList extends StatelessWidget {
  final List<StudyFolder> folders;
  final String? activeFolderId;
  final List<Flashcard> Function(String folderId) cardsInFolder;
  final Map<String, List<Flashcard>> unsortedBySourceFile;
  final Set<String> expandedSourceFiles;
  final ValueChanged<StudyFolder> onFolderTap;
  final VoidCallback onAddFolderTap;
  final ValueChanged<String> onToggleSourceFile;
  final void Function(String sourceFileName, String targetFolderId)
  onMoveSourceGroupToFolder;

  const FoldersAndUnsortedSidebarList({
    required this.folders,
    required this.activeFolderId,
    required this.cardsInFolder,
    required this.unsortedBySourceFile,
    required this.expandedSourceFiles,
    required this.onFolderTap,
    required this.onAddFolderTap,
    required this.onToggleSourceFile,
    required this.onMoveSourceGroupToFolder,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: folders.length + 1,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.98,
          ),
          itemBuilder: (context, index) {
            if (index == folders.length) {
              return InkWell(
                onTap: onAddFolderTap,
                borderRadius: BorderRadius.circular(12),
                child: Center(
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderStrong),
                    ),
                    child: const Icon(
                      Icons.add,
                      size: 22,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            }

            final folder = folders[index];
            final isSelected = folder.id == activeFolderId;
            final count = cardsInFolder(folder.id).length;

            return InkWell(
              onTap: () => onFolderTap(folder),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppColors.border : Colors.transparent,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FolderIcon(width: 104, isSelected: isSelected),
                    const SizedBox(height: 6),
                    Text(
                      folder.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                    Text(
                      '$count ${count == 1 ? 'card' : 'cards'}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        if (unsortedBySourceFile.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 10),
          const Text(
            'FROM UPLOADED FILES',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.textTertiary,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 6),
          ...unsortedBySourceFile.entries.map((entry) {
            final fileName = entry.key;
            final groupCards = entry.value;
            final isExpanded = expandedSourceFiles.contains(fileName);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => onToggleSourceFile(fileName),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          child: Row(
                            children: [
                              Icon(
                                isExpanded
                                    ? Icons.expand_more
                                    : Icons.chevron_right,
                                size: 16,
                              ),
                              const Icon(Icons.description_outlined, size: 14),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  fileName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Text(
                                '(${groupCards.length})',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (folders.isNotEmpty)
                      PopupMenuButton<String>(
                        tooltip: 'Move to folder',
                        icon: const Icon(
                          Icons.drive_file_move_outlined,
                          size: 15,
                        ),
                        onSelected: (targetFolderId) =>
                            onMoveSourceGroupToFolder(fileName, targetFolderId),
                        itemBuilder: (context) => folders
                            .map(
                              (f) => PopupMenuItem<String>(
                                value: f.id,
                                child: Text('Move to ${f.name}'),
                              ),
                            )
                            .toList(),
                      ),
                  ],
                ),
                if (isExpanded)
                  Padding(
                    padding: const EdgeInsets.only(left: 22, bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: groupCards
                          .map(
                            (c) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 3),
                              child: Text(
                                '• ${c.question}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 11),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
              ],
            );
          }),
        ],
      ],
    );
  }
}

class FolderFlashcardsSidebarList extends StatelessWidget {
  final StudyFolder folder;
  final List<Flashcard> cards;
  final String? selectedCardId;
  final ValueChanged<Flashcard> onSelectCard;

  const FolderFlashcardsSidebarList({
    required this.folder,
    required this.cards,
    required this.selectedCardId,
    required this.onSelectCard,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const FolderIcon(width: 30, isSelected: true),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                folder.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: cards.isEmpty
              ? const Text(
                  'No flashcards in this folder yet.',
                  style: TextStyle(fontSize: 11, color: AppColors.textTertiary),
                )
              : ListView.separated(
                  itemCount: cards.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final card = cards[index];
                    final isSelected = card.id == selectedCardId;
                    return InkWell(
                      onTap: () => onSelectCard(card),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.ink
                                : AppColors.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            DifficultyDot(difficulty: card.difficulty),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                card.question,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                            if (card.isMastered)
                              const Icon(
                                Icons.check_circle,
                                size: 14,
                                color: AppColors.success,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class FolderIcon extends StatelessWidget {
  final double width;
  final bool isSelected;

  const FolderIcon({super.key, required this.width, this.isSelected = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: width * 0.78,
      child: CustomPaint(painter: _FolderPainter(isSelected: isSelected)),
    );
  }
}

class _FolderPainter extends CustomPainter {
  final bool isSelected;

  const _FolderPainter({required this.isSelected});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = w * 0.07;

    final backColor = isSelected
        ? const Color(0xFF5B86C9)
        : const Color(0xFFE3B954);
    final frontColor = isSelected
        ? const Color(0xFF82A6DD)
        : const Color(0xFFF3D27C);

    // Back panel with its tab
    final tab = Path()
      ..addRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(w * 0.04, h * 0.03, w * 0.38, h * 0.25),
          topLeft: Radius.circular(r),
          topRight: Radius.circular(r * 1.4),
        ),
      );
    final body = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.04, h * 0.14, w * 0.92, h * 0.80),
          Radius.circular(r),
        ),
      );
    canvas.drawPath(
      Path.combine(PathOperation.union, tab, body),
      Paint()..color = backColor,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.12, h * 0.22, w * 0.76, h * 0.55),
        Radius.circular(r * 0.35),
      ),
      Paint()..color = Colors.white,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.04, h * 0.38, w * 0.92, h * 0.58),
        Radius.circular(r),
      ),
      Paint()..color = frontColor,
    );
  }

  @override
  bool shouldRepaint(covariant _FolderPainter oldDelegate) =>
      oldDelegate.isSelected != isSelected;
}

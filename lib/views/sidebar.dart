import 'package:material_ui/material_ui.dart';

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
  final bool isEditingNames;
  final void Function(String folderId, String newName)? onRenameFolder;

  const FoldersAndUnsortedSidebarList({
    super.key,
    required this.folders,
    required this.activeFolderId,
    required this.cardsInFolder,
    required this.unsortedBySourceFile,
    required this.expandedSourceFiles,
    required this.onFolderTap,
    required this.onAddFolderTap,
    required this.onToggleSourceFile,
    required this.onMoveSourceGroupToFolder,
    this.isEditingNames = false,
    this.onRenameFolder,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: folders.length + 1,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: isEditingNames ? 0.88 : 0.98,
          ),
          itemBuilder: (context, index) {
            if (index == folders.length) {
              return MatteHoverCard(
                onTap: onAddFolderTap,
                borderRadius: 12,
                baseColor: AppColors.surfaceElevated.withValues(alpha: 0.75),
                baseBorderColor: AppColors.borderStrong,
                builder: (context, isHovered) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: isHovered
                                ? AppColors.accent
                                : AppColors.accentMuted,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.accentBorder,
                            ),
                          ),
                          child: const Icon(
                            Icons.add,
                            size: 22,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'New Deck',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isHovered
                                ? AppColors.ink
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            }

            final folder = folders[index];
            final isSelected = folder.id == activeFolderId;
            final count = cardsInFolder(folder.id).length;

            return MatteHoverCard(
              onTap: isEditingNames ? null : () => onFolderTap(folder),
              isSelected: isSelected,
              borderRadius: 12,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              baseColor: Colors.transparent,
              baseBorderColor: Colors.transparent,
              builder: (context, isHovered) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    DeckIcon(
                      width: isEditingNames ? 88 : 104,
                      isSelected: isSelected,
                      isHovered: isHovered,
                    ),
                    const SizedBox(height: 6),
                    if (isEditingNames)
                      _EditableDeckNameField(
                        key: ValueKey('edit_${folder.id}'),
                        initialName: folder.name,
                        onRename: (newName) {
                          onRenameFolder?.call(folder.id, newName);
                        },
                      )
                    else
                      Text(
                        folder.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: (isSelected || isHovered)
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: isSelected
                              ? AppColors.accentInk
                              : AppColors.ink,
                        ),
                      ),
                    const SizedBox(height: 2),
                    Text(
                      '$count ${count == 1 ? 'card' : 'cards'}',
                      style: TextStyle(
                        fontSize: 11,
                        color: (isSelected || isHovered)
                            ? AppColors.textSecondary
                            : AppColors.textTertiary,
                      ),
                    ),
                  ],
                );
              },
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
                                color: AppColors.accentInk,
                              ),
                              const Icon(
                                Icons.description_outlined,
                                size: 14,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  fileName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.ink,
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
                        tooltip: 'Move to deck',
                        icon: const Icon(
                          Icons.drive_file_move_outlined,
                          size: 15,
                          color: AppColors.accentInk,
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
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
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

class _EditableDeckNameField extends StatefulWidget {
  final String initialName;
  final ValueChanged<String> onRename;

  const _EditableDeckNameField({
    super.key,
    required this.initialName,
    required this.onRename,
  });

  @override
  State<_EditableDeckNameField> createState() => _EditableDeckNameFieldState();
}

class _EditableDeckNameFieldState extends State<_EditableDeckNameField> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(covariant _EditableDeckNameField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_focusNode.hasFocus && oldWidget.initialName != widget.initialName) {
      _controller.text = widget.initialName;
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus) {
      _commitName();
    }
  }

  void _commitName() {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) {
      _controller.text = widget.initialName;
      return;
    }
    if (trimmed != widget.initialName) {
      widget.onRename(trimmed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      textAlign: TextAlign.center,
      textInputAction: TextInputAction.done,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
      ),
      onSubmitted: (_) {
        _commitName();
        _focusNode.unfocus();
      },
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: AppColors.surfaceElevated,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: AppColors.accentBorder,
            width: 1.3,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: AppColors.ink,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}

class FolderFlashcardsSidebarList extends StatelessWidget {
  final StudyFolder folder;
  final List<Flashcard> cards;
  final String? selectedCardId;
  final ValueChanged<Flashcard> onSelectCard;

  const FolderFlashcardsSidebarList({
    super.key,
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
            const DeckIcon(width: 34, isSelected: true),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                folder.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                  color: AppColors.ink,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: cards.isEmpty
              ? const Text(
                  'No flashcards in this deck yet.',
                  style: TextStyle(fontSize: 11, color: AppColors.textTertiary),
                )
              : ListView.separated(
                  itemCount: cards.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final card = cards[index];
                    final isSelected = card.id == selectedCardId;
                    return MatteHoverCard(
                      onTap: () => onSelectCard(card),
                      isSelected: isSelected,
                      borderRadius: 12,
                      padding: const EdgeInsets.all(14),
                      liftOnHover: false,
                      builder: (context, isHovered) {
                        return Row(
                          children: [
                            Expanded(
                              child: Text(
                                card.question,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                            if (card.isMastered) ...[
                              const SizedBox(width: 10),
                              const Icon(
                                Icons.check_circle,
                                size: 15,
                                color: AppColors.accentInk,
                              ),
                            ],
                          ],
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class DeckIcon extends StatelessWidget {
  final double width;
  final bool isSelected;
  final bool isHovered;

  const DeckIcon({
    super.key,
    required this.width,
    this.isSelected = false,
    this.isHovered = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: width * 0.78,
      child: CustomPaint(
        painter: _DeckPainter(
          isSelected: isSelected,
          isHovered: isHovered,
        ),
      ),
    );
  }
}

class _DeckPainter extends CustomPainter {
  final bool isSelected;
  final bool isHovered;

  const _DeckPainter({
    required this.isSelected,
    required this.isHovered,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cardW = w * 0.62;
    final cardH = h * 0.78;
    final radius = Radius.circular(w * 0.08);
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: cardW,
      height: cardH,
    );

    final active = isSelected || isHovered;
    final backFill = isSelected
        ? const Color(0xFFF2DC91)
        : isHovered
            ? const Color(0xFFF5E4A6)
            : const Color(0xFFEDE4C7);
    final midFill = isSelected
        ? const Color(0xFFF9ECC0)
        : const Color(0xFFF6F0DC);
    final frontFill = isSelected
        ? const Color(0xFFFFFBF0)
        : AppColors.surfaceElevated;
    final borderColor = isSelected
        ? AppColors.accentInk
        : isHovered
            ? AppColors.accentBorder
            : AppColors.borderStrong;
    final accentColor = isSelected
        ? AppColors.accent
        : isHovered
            ? AppColors.accentHover
            : AppColors.accent.withValues(alpha: 0.9);

    void drawCard({
      required double dx,
      required double dy,
      required double angle,
      required Color fill,
      required Color stroke,
      double strokeWidth = 1.2,
    }) {
      canvas.save();
      canvas.translate(w * 0.5 + dx, h * 0.54 + dy);
      canvas.rotate(angle);
      final rrect = RRect.fromRectAndRadius(rect, radius);
      canvas.drawRRect(rrect, Paint()..color = fill);
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth,
      );
      canvas.restore();
    }

    // Bottom card tilted left
    drawCard(
      dx: -w * 0.11,
      dy: -h * 0.03,
      angle: active ? -0.19 : -0.13,
      fill: backFill,
      stroke: borderColor,
    );

    // Middle card tilted right
    drawCard(
      dx: w * 0.11,
      dy: -h * 0.02,
      angle: active ? 0.19 : 0.13,
      fill: midFill,
      stroke: borderColor,
    );

    // Front upright flashcard
    drawCard(
      dx: 0,
      dy: h * 0.03,
      angle: 0,
      fill: frontFill,
      stroke: borderColor,
      strokeWidth: active ? 1.5 : 1.2,
    );

    // Pastel yellow header bar and prompt line on the front card
    final frontTop = h * 0.54 + h * 0.03 - cardH * 0.5;
    final frontLeft = w * 0.5 - cardW * 0.5;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          frontLeft + cardW * 0.22,
          frontTop + cardH * 0.28,
          cardW * 0.56,
          h * 0.068,
        ),
        Radius.circular(h * 0.03),
      ),
      Paint()..color = accentColor,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          frontLeft + cardW * 0.30,
          frontTop + cardH * 0.48,
          cardW * 0.40,
          h * 0.055,
        ),
        Radius.circular(h * 0.03),
      ),
      Paint()..color = AppColors.borderStrong,
    );
  }

  @override
  bool shouldRepaint(covariant _DeckPainter oldDelegate) =>
      oldDelegate.isSelected != isSelected ||
      oldDelegate.isHovered != isHovered;
}
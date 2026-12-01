import 'package:material_ui/material_ui.dart';

import '../models/flashcard.dart';
import '../models/study_folder.dart';
import 'sidebar.dart';
import 'theme.dart';

typedef AssignToExistingFolderCallback = Future<void> Function(
  String sourceFileName,
  List<Flashcard> cards,
  String targetFolderId,
);

typedef CreateFolderAndAssignCallback = Future<StudyFolder?> Function(
  String folderName,
  String sourceFileName,
  List<Flashcard> cards,
);

Future<void> showUploadFolderAssignmentDialog(
  BuildContext context, {
  required Map<String, List<Flashcard>> pendingFilesBySource,
  required List<StudyFolder> initialFolders,
  required int Function(String folderId) getFolderCardCount,
  required AssignToExistingFolderCallback onAssignToExistingFolder,
  required CreateFolderAndAssignCallback onCreateFolderAndAssign,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.28),
    builder: (context) => UploadFolderAssignmentDialog(
      pendingFilesBySource: pendingFilesBySource,
      initialFolders: initialFolders,
      getFolderCardCount: getFolderCardCount,
      onAssignToExistingFolder: onAssignToExistingFolder,
      onCreateFolderAndAssign: onCreateFolderAndAssign,
    ),
  );
}

class UploadFolderAssignmentDialog extends StatefulWidget {
  final Map<String, List<Flashcard>> pendingFilesBySource;
  final List<StudyFolder> initialFolders;
  final int Function(String folderId) getFolderCardCount;
  final AssignToExistingFolderCallback onAssignToExistingFolder;
  final CreateFolderAndAssignCallback onCreateFolderAndAssign;

  const UploadFolderAssignmentDialog({
    super.key,
    required this.pendingFilesBySource,
    required this.initialFolders,
    required this.getFolderCardCount,
    required this.onAssignToExistingFolder,
    required this.onCreateFolderAndAssign,
  });

  @override
  State<UploadFolderAssignmentDialog> createState() =>
      _UploadFolderAssignmentDialogState();
}

class _UploadFolderAssignmentDialogState
    extends State<UploadFolderAssignmentDialog> {
  late final Map<String, List<Flashcard>> _remainingFiles = {
    for (final entry in widget.pendingFilesBySource.entries)
      entry.key: List<Flashcard>.from(entry.value),
  };

  late final List<StudyFolder> _folders = List<StudyFolder>.from(
    widget.initialFolders,
  );

  final TextEditingController _newFolderController = TextEditingController();
  bool _creatingNewFolder = false;
  bool _saving = false;
  String? _statusHint;

  @override
  void dispose() {
    _newFolderController.dispose();
    super.dispose();
  }

  Future<void> _handleDropOnFolder(
    String sourceFileName,
    StudyFolder targetFolder,
  ) async {
    if (_saving) return;
    final cards = _remainingFiles[sourceFileName];
    if (cards == null) return;

    setState(() {
      _saving = true;
      _statusHint = 'Placing "$sourceFileName" into ${targetFolder.name}...';
    });

    await widget.onAssignToExistingFolder(
      sourceFileName,
      cards,
      targetFolder.id,
    );
    if (!mounted) return;

    setState(() {
      _remainingFiles.remove(sourceFileName);
      _saving = false;
      _statusHint = 'Placed in ${targetFolder.name}.';
    });

    if (_remainingFiles.isEmpty && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _handleCreateNewFolderAndPlace() async {
    if (_saving || _remainingFiles.isEmpty) return;
    final folderName = _newFolderController.text.trim();
    if (folderName.isEmpty) {
      setState(() => _statusHint = 'Enter a deck name first.');
      return;
    }

    final firstEntry = _remainingFiles.entries.first;
    final sourceFileName = firstEntry.key;
    final cards = firstEntry.value;

    setState(() {
      _saving = true;
      _statusHint = 'Creating "$folderName" and placing file...';
    });

    final createdFolder = await widget.onCreateFolderAndAssign(
      folderName,
      sourceFileName,
      cards,
    );
    if (!mounted) return;

    if (createdFolder != null) {
      setState(() {
        _folders.insert(0, createdFolder);
        _remainingFiles.remove(sourceFileName);
        _newFolderController.clear();
        _creatingNewFolder = false;
        _saving = false;
        _statusHint = 'Placed in ${createdFolder.name}.';
      });

      if (_remainingFiles.isEmpty && mounted) {
        Navigator.of(context).pop();
      }
    } else {
      setState(() {
        _saving = false;
        _statusHint = 'Could not create deck.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final fileEntries = _remainingFiles.entries.toList();

    return Dialog(
      backgroundColor: AppColors.surfaceElevated,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.borderStrong),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780, maxHeight: 460),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fileEntries.length > 1
                              ? 'Organize Uploaded Files (${fileEntries.length})'
                              : 'Organize Uploaded File',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.3,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _statusHint ??
                              'Drag the file on the left and drop it onto a deck on the right.',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  MatteIconAction(
                    icon: Icons.close,
                    tooltip: 'Cancel',
                    size: 20,
                    onTap: _saving ? null : () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 18),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Left side: uploaded file(s)
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'UPLOADED FILE',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textTertiary,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: ListView.separated(
                              itemCount: fileEntries.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final entry = fileEntries[index];
                                return _DraggableUploadedFileCard(
                                  fileName: entry.key,
                                  cardCount: entry.value.length,
                                  enabled: !_saving,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Vertical separating line
                    const SizedBox(width: 20),
                    Container(width: 1, color: AppColors.border),
                    const SizedBox(width: 20),
                    // Right side: available decks + New Deck toggle button
                    Expanded(
                      flex: 7,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'DECKS',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textTertiary,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              const Spacer(),
                              MatteToggleButton(
                                label: _creatingNewFolder
                                    ? 'Cancel'
                                    : 'New Deck',
                                icon: _creatingNewFolder
                                    ? Icons.close
                                    : Icons.style_outlined,
                                isToggled: _creatingNewFolder,
                                onTap: _saving
                                    ? null
                                    : () {
                                        setState(() {
                                          _creatingNewFolder =
                                              !_creatingNewFolder;
                                          _statusHint = null;
                                        });
                                      },
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 7,
                                ),
                                borderRadius: 10,
                                fontSize: 12,
                                letterSpacing: 0.2,
                              ),
                            ],
                          ),
                          if (_creatingNewFolder) ...[
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _newFolderController,
                                    autofocus: true,
                                    enabled: !_saving,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.ink,
                                    ),
                                    onSubmitted: (_) =>
                                        _handleCreateNewFolderAndPlace(),
                                    decoration: InputDecoration(
                                      hintText: 'New deck name...',
                                      hintStyle: const TextStyle(
                                        color: AppColors.textTertiary,
                                        fontSize: 13,
                                      ),
                                      isDense: true,
                                      filled: true,
                                      fillColor: AppColors.surface,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 11,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: const BorderSide(
                                          color: AppColors.borderStrong,
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: const BorderSide(
                                          color: AppColors.borderStrong,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: const BorderSide(
                                          color: AppColors.accentBorder,
                                          width: 1.6,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                FilledButton(
                                  onPressed: _saving
                                      ? null
                                      : _handleCreateNewFolderAndPlace,
                                  style: FilledButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 11,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: const Text(
                                    'Create & Place',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 12),
                          Expanded(
                            child: _folders.isEmpty
                                ? const Center(
                                    child: Text(
                                      'No decks yet. Click "New Deck" above to create one and place your file.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  )
                                : GridView.builder(
                                    itemCount: _folders.length,
                                    gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      crossAxisSpacing: 12,
                                      mainAxisSpacing: 12,
                                      childAspectRatio: 1.55,
                                    ),
                                    itemBuilder: (context, index) {
                                      final folder = _folders[index];
                                      return _FolderDropTargetCard(
                                        folder: folder,
                                        cardCount: widget.getFolderCardCount(
                                          folder.id,
                                        ),
                                        enabled: !_saving,
                                        onFileDropped: (fileName) =>
                                            _handleDropOnFolder(
                                          fileName,
                                          folder,
                                        ),
                                        onTapWithoutDrag: () {
                                          setState(() {
                                            _statusHint =
                                                'Drag the file card on the left and drop it onto "${folder.name}".';
                                          });
                                        },
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DraggableUploadedFileCard extends StatefulWidget {
  final String fileName;
  final int cardCount;
  final bool enabled;

  const _DraggableUploadedFileCard({
    required this.fileName,
    required this.cardCount,
    required this.enabled,
  });

  @override
  State<_DraggableUploadedFileCard> createState() =>
      _DraggableUploadedFileCardState();
}

class _DraggableUploadedFileCardState
    extends State<_DraggableUploadedFileCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    Widget cardBody({bool dimmed = false}) {
      return Opacity(
        opacity: dimmed ? 0.45 : 1.0,
        child: MouseRegion(
          cursor: widget.enabled
              ? SystemMouseCursors.grab
              : SystemMouseCursors.basic,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            transform: Matrix4.translationValues(
              0,
              (_hovered && !dimmed) ? -2.0 : 0.0,
              0,
            ),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: _hovered ? AppColors.accentMuted : AppColors.paper,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: _hovered ? AppColors.accentBorder : AppColors.paperBorder,
                width: _hovered ? 1.4 : 1.0,
              ),
              boxShadow: _hovered
                  ? [
                      BoxShadow(
                        color: AppColors.accentBorder.withValues(alpha: 0.16),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : const [],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.paperBorder),
                  ),
                  child: const Icon(
                    Icons.picture_as_pdf_outlined,
                    size: 26,
                    color: AppColors.accentInk,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.fileName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${widget.cardCount} ${widget.cardCount == 1 ? 'flashcard' : 'flashcards'}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: _hovered
                        ? AppColors.accent
                        : AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.paperBorder),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.drag_indicator,
                        size: 14,
                        color: AppColors.ink,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Drag to deck',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Draggable<String>(
      data: widget.fileName,
      maxSimultaneousDrags: widget.enabled ? 1 : 0,
      feedback: Material(
        type: MaterialType.transparency,
        child: Transform.rotate(
          angle: -0.04,
          child: Container(
            width: 190,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.accentMuted,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.accentBorder, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.14),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.picture_as_pdf_outlined,
                  size: 28,
                  color: AppColors.accentInk,
                ),
                const SizedBox(height: 6),
                Text(
                  widget.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      childWhenDragging: cardBody(dimmed: true),
      child: cardBody(),
    );
  }
}

class _FolderDropTargetCard extends StatefulWidget {
  final StudyFolder folder;
  final int cardCount;
  final bool enabled;
  final ValueChanged<String> onFileDropped;
  final VoidCallback onTapWithoutDrag;

  const _FolderDropTargetCard({
    required this.folder,
    required this.cardCount,
    required this.enabled,
    required this.onFileDropped,
    required this.onTapWithoutDrag,
  });

  @override
  State<_FolderDropTargetCard> createState() => _FolderDropTargetCardState();
}

class _FolderDropTargetCardState extends State<_FolderDropTargetCard> {
  bool _pointerHovered = false;

  @override
  Widget build(BuildContext context) {
    return DragTarget<String>(
      onWillAcceptWithDetails: (_) => widget.enabled,
      onAcceptWithDetails: (details) => widget.onFileDropped(details.data),
      builder: (context, candidateData, rejectedData) {
        final isDragOver = candidateData.isNotEmpty;
        final highlighted = isDragOver || _pointerHovered;

        return MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _pointerHovered = true),
          onExit: (_) => setState(() => _pointerHovered = false),
          child: GestureDetector(
            onTap: widget.onTapWithoutDrag,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDragOver
                    ? AppColors.accentMuted
                    : _pointerHovered
                        ? AppColors.surfaceHighlight
                        : AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDragOver
                      ? AppColors.accentInk
                      : _pointerHovered
                          ? AppColors.accentBorder
                          : AppColors.borderStrong,
                  width: highlighted ? 1.5 : 1.0,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  DeckIcon(
                    width: 52,
                    isSelected: isDragOver,
                    isHovered: _pointerHovered,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.folder.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isDragOver
                        ? 'Drop here'
                        : '${widget.cardCount} ${widget.cardCount == 1 ? 'card' : 'cards'}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight:
                          isDragOver ? FontWeight.w700 : FontWeight.w400,
                      color: isDragOver
                          ? AppColors.accentInk
                          : AppColors.textTertiary,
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
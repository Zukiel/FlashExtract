import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../models/flashcard.dart';
import '../models/study_folder.dart';
import 'theme.dart';

enum FolderSortOption { mostRecent, cardCount, alphabetical }

class ExportFolderTab extends StatefulWidget {
  final List<StudyFolder> folders;
  final List<Flashcard> cards;

  const ExportFolderTab({super.key, required this.folders, required this.cards});

  @override
  State<ExportFolderTab> createState() => ExportFolderTabState();
}

class ExportFolderTabState extends State<ExportFolderTab> {
  late String _selectedFolderId = widget.folders.isNotEmpty
      ? widget.folders.first.id
      : '';
  bool _includeOwnerDifficult = true;

  @override
  Widget build(BuildContext context) {
    if (widget.folders.isEmpty) {
      return const Center(
        child: Text(
          'No folders to export',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      );
    }

    final folder = widget.folders.firstWhere(
      (f) => f.id == _selectedFolderId,
      orElse: () => widget.folders.first,
    );
    final deck = widget.cards.where((c) => c.folderId == folder.id).toList();
    final jsonText = const JsonEncoder.withIndent('  ').convert({
      'format': 'flashcard_folder_v1',
      'folderName': folder.name,
      'includesOwnerDifficult': _includeOwnerDifficult,
      'cards': deck
          .map(
            (c) =>
                c.toExportJson(includeOwnerDifficult: _includeOwnerDifficult),
          )
          .toList(),
    });

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButton<String>(
                  value: folder.id,
                  isExpanded: true,
                  items: widget.folders
                      .map(
                        (f) =>
                            DropdownMenuItem(value: f.id, child: Text(f.name)),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedFolderId = v);
                  },
                ),
              ),
            ],
          ),
          CheckboxListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Include owner difficulty flags in export',
              style: TextStyle(fontSize: 12),
            ),
            value: _includeOwnerDifficult,
            onChanged: (v) =>
                setState(() => _includeOwnerDifficult = v ?? false),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: SingleChildScrollView(
                child: SelectableText(
                  jsonText,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ImportFolderTab extends StatefulWidget {
  final Future<String?> Function(String rawJson) onImportJson;

  const ImportFolderTab({super.key, required this.onImportJson});

  @override
  State<ImportFolderTab> createState() => ImportFolderTabState();
}

class ImportFolderTabState extends State<ImportFolderTab> {
  final _controller = TextEditingController(
    text: '''{
  "format": "flashcard_folder_v1",
  "folderName": "Shared Review",
  "includesOwnerDifficult": true,
  "cards": [
    {
      "id": "ext_1",
      "question": "What is time complexity of binary search?",
      "answer": "O(log n) on a sorted array.",
      "sourceFileName": "algorithms.pdf",
      "exportedOwnerDifficult": true
    }
  ]
}''',
  );
  String? _statusMessage;
  bool _importing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              maxLines: null,
              expands: true,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Paste exported folder JSON here...',
              ),
            ),
          ),
          if (_statusMessage != null) ...[
            const SizedBox(height: 6),
            Text(
              _statusMessage!,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _importing
                  ? null
                  : () async {
                      setState(() => _importing = true);
                      final err = await widget.onImportJson(_controller.text);
                      if (!mounted) return;
                      setState(() {
                        _importing = false;
                        _statusMessage = err ?? 'Folder imported successfully!';
                      });
                    },
              child: Text(_importing ? 'Importing...' : 'Import Folder'),
            ),
          ),
        ],
      ),
    );
  }
}

class DifficultyDot extends StatelessWidget {
  final CardDifficulty difficulty;

  const DifficultyDot({super.key, required this.difficulty});

  @override
  Widget build(BuildContext context) {
    Color? color;
    if (difficulty == CardDifficulty.blue) {
      color = AppColors.easy;
    } else if (difficulty == CardDifficulty.pink) {
      color = AppColors.hard;
    }
    if (color == null) return const SizedBox.shrink();

    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

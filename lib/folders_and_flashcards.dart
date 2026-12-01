import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'theme.dart';

enum FolderSortOption {
  mostRecent,
  cardCount,
  alphabetical,
}

enum CardDifficulty {
  none,
  blue,
  pink,
}

class FlashcardItem {
  final String id;
  String question;
  String answer;
  String? folderId;
  String sourceFileName;
  CardDifficulty difficulty;
  bool isMastered;
  int repetitions;
  double easeFactor;
  int intervalDays;
  DateTime nextReviewDate;

  final bool? exportedOwnerDifficult;

  DateTime updatedAt;

  FlashcardItem({
    required this.id,
    required this.question,
    required this.answer,
    required this.sourceFileName,
    this.folderId,
    this.difficulty = CardDifficulty.none,
    this.isMastered = false,
    this.repetitions = 0,
    this.easeFactor = 2.5,
    this.intervalDays = 0,
    DateTime? nextReviewDate,
    this.exportedOwnerDifficult,
    DateTime? updatedAt,
  }) : nextReviewDate = nextReviewDate ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toFirestore() {
    return {
      'question': question,
      'answer': answer,
      'folderId': folderId,
      'sourceFileName': sourceFileName,
      'difficulty': difficulty.name,
      'isMastered': isMastered,
      ...reviewScheduleToFirestore(),
      'exportedOwnerDifficult': exportedOwnerDifficult,
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Map<String, dynamic> reviewScheduleToFirestore() {
    return {
      'repetitions': repetitions,
      'easeFactor': easeFactor,
      'intervalDays': intervalDays,
      'nextReviewDate': Timestamp.fromDate(nextReviewDate),
    };
  }

  void resetReviewSchedule() {
    repetitions = 0;
    easeFactor = 2.5;
    intervalDays = 0;
    nextReviewDate = DateTime.now();
  }

  factory FlashcardItem.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    final diffName = (data['difficulty'] ?? 'none').toString();
    final parsedDifficulty = CardDifficulty.values.firstWhere(
      (e) => e.name == diffName,
      orElse: () => CardDifficulty.none,
    );
    final rawUpdated = data['updatedAt'];
    final updatedAt = rawUpdated is Timestamp
      ? rawUpdated.toDate()
      : DateTime.now();
    final rawNextReviewDate = data['nextReviewDate'];
    final nextReviewDate = rawNextReviewDate is Timestamp
        ? rawNextReviewDate.toDate()
        : DateTime.now();

    return FlashcardItem(
      id: doc.id,
      question: (data['question'] ?? '').toString(),
      answer: (data['answer'] ?? '').toString(),
      folderId: data['folderId'] as String?,
      sourceFileName: (data['sourceFileName'] ?? 'Imported Deck').toString(),
      difficulty: parsedDifficulty,
      isMastered: (data['isMastered'] as bool?) ?? false,
      repetitions: (data['repetitions'] as num?)?.toInt() ?? 0,
      easeFactor: (data['easeFactor'] as num?)?.toDouble() ?? 2.5,
      intervalDays: (data['intervalDays'] as num?)?.toInt() ?? 0,
      nextReviewDate: nextReviewDate,
      exportedOwnerDifficult: data['exportedOwnerDifficult'] as bool?,
      updatedAt: updatedAt,
    );
  }

  Map<String, dynamic> toExportJson({required bool includeOwnerDifficult}) {
    return {
      'id': id,
      'question': question,
      'answer': answer,
      'sourceFileName': sourceFileName,
      'difficulty': difficulty.name,
      if (includeOwnerDifficult)
        'exportedOwnerDifficult': difficulty == CardDifficulty.pink,
    };
  }

  factory FlashcardItem.fromImportJson(
    Map<String, dynamic> json, {
    required String targetFolderId,
  }) {
    return FlashcardItem(
      id: '${DateTime.now().microsecondsSinceEpoch}_${json['id'] ?? ''}',
      question: (json['question'] ?? '').toString(),
      answer: (json['answer'] ?? '').toString(),
      sourceFileName: (json['sourceFileName'] ?? 'Imported Deck').toString(),
      folderId: targetFolderId,
      difficulty: CardDifficulty.none,
      isMastered: false,
      exportedOwnerDifficult: json['exportedOwnerDifficult'] as bool?,
    );
  }
}

class StudyFolder {
  final String id;
  String name;
  DateTime lastOpenedAt;

  StudyFolder({
    required this.id,
    required this.name,
    DateTime? lastOpenedAt,
  }) : lastOpenedAt = lastOpenedAt ?? DateTime.now();

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'lastOpenedAt': Timestamp.fromDate(lastOpenedAt),
    };
  }

  factory StudyFolder.fromFirestore(DocumentSnapshot doc) {
    final data = (doc.data() as Map<String, dynamic>?) ?? {};
    final rawOpened = data['lastOpenedAt'];
    final lastOpened = rawOpened is Timestamp
        ? rawOpened.toDate()
        : DateTime.now();

    return StudyFolder(
      id: doc.id,
      name: (data['name'] ?? 'Untitled Folder').toString(),
      lastOpenedAt: lastOpened,
    );
  }
}

class ExportFolderTab extends StatefulWidget {
  final List<StudyFolder> folders;
  final List<FlashcardItem> cards;

  const ExportFolderTab({
    required this.folders,
    required this.cards,
  });

  @override
  State<ExportFolderTab> createState() => ExportFolderTabState();
}

class ExportFolderTabState extends State<ExportFolderTab> {
  late String _selectedFolderId =
      widget.folders.isNotEmpty ? widget.folders.first.id : '';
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
          .map((c) =>
              c.toExportJson(includeOwnerDifficult: _includeOwnerDifficult))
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
                      .map((f) =>
                          DropdownMenuItem(value: f.id, child: Text(f.name)))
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

  const ImportFolderTab({required this.onImportJson});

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
                        _statusMessage =
                            err ?? 'Folder imported successfully!';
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

  const DifficultyDot({required this.difficulty});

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

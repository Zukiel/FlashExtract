import 'package:cloud_firestore/cloud_firestore.dart';

enum CardDifficulty { none, blue, pink }

class Flashcard {
  final String id;
  String question;
  String answer;
  String? folderId;
  String sourceFileName;
  CardDifficulty difficulty;
  bool isMastered;
  bool? exportedOwnerDifficult;
  DateTime updatedAt;

  // Spaced Repetition Parameters (SM-2 Algorithm)
  int repetitions;
  double easeFactor;
  int intervalDays; // Interval in days until next review
  DateTime nextReviewDate;

  Flashcard({
    required this.id,
    required this.question,
    required this.answer,
    this.folderId,
    this.sourceFileName = 'Imported Deck',
    this.difficulty = CardDifficulty.none,
    this.isMastered = false,
    this.exportedOwnerDifficult,
    this.repetitions = 0,
    this.easeFactor = 2.5, // Standard SM-2 starting ease factor
    this.intervalDays = 0,
    DateTime? nextReviewDate,
    DateTime? updatedAt,
  }) : nextReviewDate = nextReviewDate ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  bool get isDueForReview => DateTime.now().isAfter(nextReviewDate);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'question': question,
      'answer': answer,
      'folderId': folderId,
      'sourceFileName': sourceFileName,
      'difficulty': difficulty.name,
      'isMastered': isMastered,
      'exportedOwnerDifficult': exportedOwnerDifficult,
      'updatedAt': updatedAt.toIso8601String(),
      'repetitions': repetitions,
      'easeFactor': easeFactor,
      'intervalDays': intervalDays,
      'nextReviewDate': nextReviewDate.toIso8601String(),
    };
  }

  factory Flashcard.fromMap(Map<String, dynamic> map) {
    return Flashcard(
      id: map['id'] ?? '',
      question: map['question'] ?? '',
      answer: map['answer'] ?? '',
      folderId: map['folderId'] as String?,
      sourceFileName: (map['sourceFileName'] ?? 'Imported Deck').toString(),
      difficulty: CardDifficulty.values.firstWhere(
        (value) => value.name == map['difficulty'],
        orElse: () => CardDifficulty.none,
      ),
      isMastered: (map['isMastered'] as bool?) ?? false,
      exportedOwnerDifficult: map['exportedOwnerDifficult'] as bool?,
      repetitions: map['repetitions'] ?? 0,
      easeFactor: (map['easeFactor'] as num?)?.toDouble() ?? 2.5,
      intervalDays: map['intervalDays'] ?? 0,
      nextReviewDate: map['nextReviewDate'] != null
          ? DateTime.parse(map['nextReviewDate'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt'].toString())
          : DateTime.now(),
    );
  }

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

  factory Flashcard.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawUpdated = data['updatedAt'];
    final rawNextReview = data['nextReviewDate'];

    return Flashcard(
      id: doc.id,
      question: (data['question'] ?? '').toString(),
      answer: (data['answer'] ?? '').toString(),
      folderId: data['folderId'] as String?,
      sourceFileName: (data['sourceFileName'] ?? 'Imported Deck').toString(),
      difficulty: CardDifficulty.values.firstWhere(
        (value) => value.name == data['difficulty'],
        orElse: () => CardDifficulty.none,
      ),
      isMastered: (data['isMastered'] as bool?) ?? false,
      repetitions: (data['repetitions'] as num?)?.toInt() ?? 0,
      easeFactor: (data['easeFactor'] as num?)?.toDouble() ?? 2.5,
      intervalDays: (data['intervalDays'] as num?)?.toInt() ?? 0,
      nextReviewDate: rawNextReview is Timestamp
          ? rawNextReview.toDate()
          : DateTime.now(),
      exportedOwnerDifficult: data['exportedOwnerDifficult'] as bool?,
      updatedAt: rawUpdated is Timestamp ? rawUpdated.toDate() : DateTime.now(),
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

  factory Flashcard.fromImportJson(
    Map<String, dynamic> json, {
    required String targetFolderId,
  }) {
    final difficulty = CardDifficulty.values.firstWhere(
      (value) => value.name == json['difficulty'],
      orElse: () => CardDifficulty.none,
    );
    return Flashcard(
      id: '${DateTime.now().microsecondsSinceEpoch}_${json['id'] ?? ''}',
      question: (json['question'] ?? '').toString(),
      answer: (json['answer'] ?? '').toString(),
      sourceFileName: (json['sourceFileName'] ?? 'Imported Deck').toString(),
      folderId: targetFolderId,
      difficulty: difficulty,
      exportedOwnerDifficult: json['exportedOwnerDifficult'] as bool?,
    );
  }
}

import 'package:flutter/foundation.dart';

import '../models/flashcard.dart';
import '../models/study_folder.dart';
import '../models/parsed_document.dart';
import '../services/ai_service.dart';
import '../services/document_parser/pdf_extraction_service.dart';
import '../services/spaced_repetition_service.dart';

enum ExtractionState { idle, extracting, success, error }

class FlashcardController extends ChangeNotifier {
  final List<StudyFolder> _folders = [];
  final List<Flashcard> _cards = [];

  ExtractionState _state = ExtractionState.idle;
  String? _errorMessage;

  List<StudyFolder> get folders => List.unmodifiable(_folders);
  List<Flashcard> get cards => List.unmodifiable(_cards);
  ExtractionState get state => _state;
  String? get errorMessage => _errorMessage;

  void replaceWorkspace({
    required List<StudyFolder> folders,
    required List<Flashcard> cards,
  }) {
    _folders
      ..clear()
      ..addAll(folders);
    _cards
      ..clear()
      ..addAll(cards);
    notifyListeners();
  }

  Future<List<Flashcard>> generateFlashcardsFromPdfs(
    List<Uint8ListWithName> files, {
    required String apiKey,
    int targetTotalCards = 15,
  }) async {
    if (files.isEmpty) return [];

    _state = ExtractionState.extracting;
    _errorMessage = null;
    notifyListeners();

    try {
      final parser = PdfExtractionService();
      final documents = <ParsedDocument>[];

      for (final file in files) {
        documents.add(await parser.extractFromBytes(file.bytes, file.name));
      }

      final pairs = await AiService(apiKey: apiKey).generateFlashcardsFromBatch(
        documents,
        targetTotalCards: targetTotalCards,
      );

      final generated = pairs
          .map(
            (pair) => Flashcard(
              id: pair.id,
              question: pair.question,
              answer: pair.answer,
              sourceFileName: pair.sourceFileName ?? files.first.name,
            ),
          )
          .toList();

      _cards.addAll(generated);
      _state = ExtractionState.success;
      notifyListeners();
      return generated;
    } catch (error) {
      _state = ExtractionState.error;
      _errorMessage = error.toString();
      notifyListeners();
      rethrow;
    }
  }

  void addFolder(StudyFolder folder) {
    _folders.add(folder);
    notifyListeners();
  }

  void addImportedFolder(StudyFolder folder, List<Flashcard> cards) {
    _folders.add(folder);
    _cards.addAll(cards);
    notifyListeners();
  }

  void moveCardsToFolder(String sourceFileName, String folderId) {
    for (final card in _cards) {
      if (card.folderId == null && card.sourceFileName == sourceFileName) {
        card.folderId = folderId;
        card.updatedAt = DateTime.now();
      }
    }
    notifyListeners();
  }

  void resetFolderProgress(String folderId) {
    for (final card in _cards) {
      if (card.folderId == folderId) {
        card.isMastered = false;
        card.resetReviewSchedule();
        card.updatedAt = DateTime.now();
      }
    }
    notifyListeners();
  }

  void toggleCardMastered(String cardId) {
    final card = _cards.firstWhere((item) => item.id == cardId);
    card.isMastered = !card.isMastered;
    card.updatedAt = DateTime.now();

    if (card.isMastered) {
      SpacedRepetitionService.processReview(card, 5);
    }
    notifyListeners();
  }

  void editCard(String cardId, String question, String answer) {
    final card = _cards.firstWhere((item) => item.id == cardId);
    card.question = question;
    card.answer = answer;
    card.updatedAt = DateTime.now();
    notifyListeners();
  }

  void deleteCard(String cardId) {
    _cards.removeWhere((card) => card.id == cardId);
    notifyListeners();
  }
}

class Uint8ListWithName {
  final Uint8List bytes;
  final String name;

  const Uint8ListWithName({required this.bytes, required this.name});
}

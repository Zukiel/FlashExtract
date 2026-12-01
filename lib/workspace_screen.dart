import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'auth_dialog.dart';
import 'file_import.dart';
import 'folders_and_flashcards.dart';
import 'main_body.dart';
import 'models/flashcard.dart';
import 'models/question_answer.dart';
import 'services/ai_service.dart';
import 'services/document_parser/parsed_document.dart';
import 'services/document_parser/pdf_extraction_service.dart';
import 'services/spaced_repetition_service.dart';
import 'sidebar.dart';
import 'theme.dart';

enum AppViewMode { mainHome, folderContent, folderTileView }

class WorkspaceScreen extends StatefulWidget {
  const WorkspaceScreen({super.key});

  @override
  State<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends State<WorkspaceScreen> {
  static const double _sidebarWidth = 340;
  static const double _sidebarWidthInFolder = 420;

  AppViewMode _viewMode = AppViewMode.mainHome;
  FolderSortOption _sortOption = FolderSortOption.mostRecent;
  String? _activeFolderId;
  String? _activeCardId;
  CardDifficulty _activeDifficultyFilter = CardDifficulty.none;

  bool _showAllAnswersNumbered = false;
  bool _showExportedOwnerDifficulties = true;
  final Set<String> _revealedCardIds = {};
  final Set<String> _expandedSourceFiles = {'lecture_notes_week4.pdf'};

  String _selectedLang = 'EN';

  StreamSubscription<User?>? _authSub;
  User? _firebaseUser;
  String? _signedInUser;

  late List<StudyFolder> _folders = _buildDemoFolders();
  late List<FlashcardItem> _cards = _buildDemoCards();

  @override
  void initState() {
    super.initState();
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) async {
      if (!mounted) return;
      if (user == null) {
        setState(() {
          _firebaseUser = null;
          _signedInUser = null;
          _folders = _buildDemoFolders();
          _cards = _buildDemoCards();
          _activeFolderId = null;
          _activeCardId = null;
          _viewMode = AppViewMode.mainHome;
        });
      } else {
        setState(() {
          _firebaseUser = user;
          _signedInUser = _displayNameForUser(user);
        });
        await _loadUserWorkspace(user.uid);
      }
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  String _displayNameForUser(User user) {
    if (user.displayName != null && user.displayName!.trim().isNotEmpty) {
      return user.displayName!.trim();
    }
    final email = user.email ?? 'User';
    return email.contains('@') ? email.split('@').first : email;
  }

  String _toAuthEmail(String usernameInput) {
    final trimmed = usernameInput.trim();
    if (trimmed.contains('@')) return trimmed;
    final sanitized = trimmed.toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9._-]'),
      '',
    );
    return '$sanitized@flashextract.app';
  }

  DocumentReference _userDoc(String uid) {
    return FirebaseFirestore.instance.collection('users').doc(uid);
  }

  Future<void> _loadUserWorkspace(String uid) async {
    try {
      final foldersSnap = await _userDoc(uid).collection('folders').get();
      final cardsSnap = await _userDoc(uid).collection('flashcards').get();
      if (!mounted) return;

      setState(() {
        _folders = foldersSnap.docs
            .map((doc) => StudyFolder.fromFirestore(doc))
            .toList();
        _cards = cardsSnap.docs
            .map((doc) => FlashcardItem.fromFirestore(doc))
            .toList();
        _activeFolderId = null;
        _activeCardId = null;
        _viewMode = AppViewMode.mainHome;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to load cloud data: $e')));
    }
  }

  List<StudyFolder> _buildDemoFolders() {
    return [
      StudyFolder(
        id: 'f_nummath',
        name: 'Nummath',
        lastOpenedAt: DateTime(2026, 11, 26, 10, 0),
      ),
      StudyFolder(
        id: 'f_appdev',
        name: 'App Dev',
        lastOpenedAt: DateTime(2026, 11, 25, 15, 30),
      ),
      StudyFolder(
        id: 'f_proglang',
        name: 'Prog Lang',
        lastOpenedAt: DateTime(2026, 11, 24, 9, 15),
      ),
      StudyFolder(
        id: 'f_is',
        name: 'IS',
        lastOpenedAt: DateTime(2026, 11, 23, 18, 0),
      ),
      StudyFolder(
        id: 'f_ethics',
        name: 'Ethics',
        lastOpenedAt: DateTime(2026, 11, 22, 14, 0),
      ),
      StudyFolder(
        id: 'f_spanish',
        name: 'Spanish',
        lastOpenedAt: DateTime(2026, 11, 21, 11, 20),
      ),
    ];
  }

  List<FlashcardItem> _buildDemoCards() {
    return [
      FlashcardItem(
        id: 'c1',
        question: 'Newton-Raphson iteration formula?',
        answer: 'x_{n+1} = x_n - f(x_n) / f\'(x_n)',
        folderId: 'f_nummath',
        sourceFileName: 'root_finding_methods.pdf',
        difficulty: CardDifficulty.blue,
        isMastered: true,
      ),
      FlashcardItem(
        id: 'c2',
        question: 'When does fixed-point iteration converge?',
        answer: 'When |g\'(x)| < 1 near the root.',
        folderId: 'f_nummath',
        sourceFileName: 'root_finding_methods.pdf',
        difficulty: CardDifficulty.pink,
      ),
      FlashcardItem(
        id: 'c3',
        question: 'Trapezoidal rule error bound dependency?',
        answer: 'Proportional to h^2 and max |f\'\'(x)| on [a, b].',
        folderId: 'f_nummath',
        sourceFileName: 'numerical_integration.pdf',
        difficulty: CardDifficulty.none,
      ),
      FlashcardItem(
        id: 'c4',
        question: 'Difference between StatelessWidget and StatefulWidget?',
        answer: 'StatelessWidget is immutable across rebuilds; StatefulWidget holds mutable State.',
        folderId: 'f_appdev',
        sourceFileName: 'flutter_state.md',
        difficulty: CardDifficulty.blue,
      ),
      FlashcardItem(
        id: 'c5',
        question: 'What is a closure in lexical scoping?',
        answer: 'A function bundled together with references to its surrounding lexical environment.',
        folderId: null,
        sourceFileName: 'lecture_notes_week4.pdf',
        difficulty: CardDifficulty.pink,
      ),
      FlashcardItem(
        id: 'c6',
        question: 'Tail call optimization prerequisite?',
        answer: 'The recursive call must be the final operation returning directly without extra work.',
        folderId: null,
        sourceFileName: 'lecture_notes_week4.pdf',
        difficulty: CardDifficulty.none,
      ),
    ];
  }

  List<StudyFolder> get _sortedFolders {
    final copy = List<StudyFolder>.from(_folders);
    switch (_sortOption) {
      case FolderSortOption.cardCount:
        copy.sort(
          (a, b) =>
              _cardsInFolder(b.id).length
                  .compareTo(_cardsInFolder(a.id).length),
        );
        break;
      case FolderSortOption.mostRecent:
        copy.sort((a, b) => b.lastOpenedAt.compareTo(a.lastOpenedAt));
        break;
      case FolderSortOption.alphabetical:
        copy.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
        break;
    }
    return copy;
  }

  StudyFolder? get _activeFolder {
    if (_activeFolderId == null) return null;
    for (final f in _folders) {
      if (f.id == _activeFolderId) return f;
    }
    return null;
  }

  List<FlashcardItem> _cardsInFolder(String folderId) {
    return _cards.where((c) => c.folderId == folderId).toList();
  }

  List<FlashcardItem> get _activeFolderCards {
    final folder = _activeFolder;
    if (folder == null) return [];
    final all = _cardsInFolder(folder.id);
    if (_activeDifficultyFilter == CardDifficulty.none) return all;
    return all.where((c) => c.difficulty == _activeDifficultyFilter).toList();
  }

  Map<String, List<FlashcardItem>> get _unsortedBySourceFile {
    final map = <String, List<FlashcardItem>>{};
    for (final card in _cards.where((c) => c.folderId == null)) {
      map.putIfAbsent(card.sourceFileName, () => []).add(card);
    }
    return map;
  }

  double _folderProgressPercent(String folderId) {
    final deck = _cardsInFolder(folderId);
    if (deck.isEmpty) return 0;
    final mastered = deck.where((c) => c.isMastered).length;
    return (mastered / deck.length) * 100;
  }

  void _openFolder(String folderId) {
    final folder = _folders.firstWhere((f) => f.id == folderId);
    final now = DateTime.now();

    setState(() {
      _activeFolderId = folderId;
      _activeDifficultyFilter = CardDifficulty.none;
      _showAllAnswersNumbered = false;
      _revealedCardIds.clear();
      folder.lastOpenedAt = now;
      final deck = _cardsInFolder(folderId);
      _activeCardId = deck.isNotEmpty ? deck.first.id : null;
      _viewMode = AppViewMode.folderContent;
    });

    final uid = _firebaseUser?.uid;
    if (uid != null) {
      _userDoc(uid)
          .collection('folders')
          .doc(folderId)
          .update({'lastOpenedAt': Timestamp.fromDate(now)});
    }
  }

  void _returnToHome() {
    setState(() {
      _activeFolderId = null;
      _activeCardId = null;
      _activeDifficultyFilter = CardDifficulty.none;
      _showAllAnswersNumbered = false;
      _revealedCardIds.clear();
      _viewMode = AppViewMode.mainHome;
    });
  }

  Future<void> _createFolderDialog() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Folder'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'e.g., Operating Systems',
          ),
          onSubmitted: (value) => Navigator.pop(context, value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (name != null && name.isNotEmpty) {
      final newFolder = StudyFolder(
        id: 'f_${DateTime.now().microsecondsSinceEpoch}',
        name: name,
      );

      setState(() {
        _folders.add(newFolder);
      });

      final uid = _firebaseUser?.uid;
      if (uid != null) {
        await _userDoc(uid)
            .collection('folders')
            .doc(newFolder.id)
            .set(newFolder.toFirestore());
      }
    }
  }

  Future<void> _showSortSheet() async {
    final selected = await showModalBottomSheet<FolderSortOption>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text(
                'Sort Folders By',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            RadioListTile<FolderSortOption>(
              title: const Text('Most Recent'),
              value: FolderSortOption.mostRecent,
              groupValue: _sortOption,
              onChanged: (v) => Navigator.pop(context, v),
            ),
            RadioListTile<FolderSortOption>(
              title: const Text('Number of Flashcards'),
              value: FolderSortOption.cardCount,
              groupValue: _sortOption,
              onChanged: (v) => Navigator.pop(context, v),
            ),
            RadioListTile<FolderSortOption>(
              title: const Text('Alphabetically (A–Z)'),
              value: FolderSortOption.alphabetical,
              groupValue: _sortOption,
              onChanged: (v) => Navigator.pop(context, v),
            ),
          ],
        ),
      ),
    );

    if (selected != null) {
      setState(() => _sortOption = selected);
    }
  }

  Future<void> _handleFileDropOrUpload() async {
    const configuredApiKey = String.fromEnvironment('GEMINI_API_KEY');
    final apiKey = configuredApiKey.trim();
    if (apiKey.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gemini API key is missing. Provide it with --dart-define=GEMINI_API_KEY=...',
          ),
        ),
      );
      return;
    }

    late final List<ImportedFile> files;
    try {
      files = await pickImportFiles();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not select PDFs: $error')));
      return;
    }

    if (files.isEmpty || !mounted) return;

    final knownSourceFiles = _cards.map((card) => card.sourceFileName).toSet();
    final filesToImport = <ImportedFile>[];
    var skippedDuplicates = 0;
    for (final file in files) {
      if (knownSourceFiles.add(file.name)) {
        filesToImport.add(file);
      } else {
        skippedDuplicates++;
      }
    }

    if (filesToImport.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All selected PDFs were already imported.'),
        ),
      );
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      SnackBar(content: Text('Processing ${filesToImport.length} PDF(s)...')),
    );

    late final List<QuestionAnswer> generatedCards;
    late final List<ParsedDocument> parsedDocuments;
    try {
      final parser = PdfExtractionService();
      parsedDocuments = [];
      for (final file in filesToImport) {
        final bytes = await file.readBytes();
        parsedDocuments.add(await parser.extractFromBytes(bytes, file.name));
      }

      generatedCards = await AiService(apiKey: apiKey)
          .generateFlashcardsFromBatch(parsedDocuments, targetTotalCards: 15);
    } catch (error) {
      if (!mounted) return;
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(content: Text('Could not generate flashcards: $error')),
      );
      return;
    }

    if (!mounted) return;
    if (generatedCards.isEmpty) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('The selected PDFs produced no flashcards.'),
        ),
      );
      return;
    }

    final newCards = generatedCards
        .map(
          (card) => FlashcardItem(
            id: card.id,
            question: card.question,
            answer: card.answer,
            folderId: null,
            sourceFileName: card.sourceFileName ?? filesToImport.first.name,
          ),
        )
        .toList();

    setState(() {
      _cards.addAll(newCards);
      _expandedSourceFiles.addAll(filesToImport.map((file) => file.name));
    });

    final uid = _firebaseUser?.uid;
    if (uid != null) {
      try {
        final batch = FirebaseFirestore.instance.batch();
        for (final card in newCards) {
          final ref = _userDoc(uid).collection('flashcards').doc(card.id);
          batch.set(ref, card.toFirestore());
        }
        await batch.commit();
      } catch (error) {
        if (!mounted) return;
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              'Cards were generated, but cloud sync failed: $error',
            ),
          ),
        );
        return;
      }
    }

    if (!mounted) return;
    messenger.hideCurrentSnackBar();
    final duplicateMessage = skippedDuplicates == 0
        ? ''
        : ' Skipped $skippedDuplicates duplicate PDF(s).';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Generated ${newCards.length} flashcards from ${filesToImport.length} PDF(s).$duplicateMessage',
        ),
      ),
    );
  }

  Future<void> _moveSourceGroupToFolder(
    String sourceFileName,
    String targetFolderId,
  ) async {
    final movedCards = <FlashcardItem>[];
    final now = DateTime.now();

    setState(() {
      for (final card in _cards) {
        if (card.folderId == null && card.sourceFileName == sourceFileName) {
          card.folderId = targetFolderId;
          card.updatedAt = now;
          movedCards.add(card);
        }
      }
    });

    final uid = _firebaseUser?.uid;
    if (uid != null && movedCards.isNotEmpty) {
      final batch = FirebaseFirestore.instance.batch();
      for (final card in movedCards) {
        final ref = _userDoc(uid).collection('flashcards').doc(card.id);
        batch.update(ref, {
          'folderId': targetFolderId,
          'updatedAt': Timestamp.fromDate(now),
        });
      }
      await batch.commit();
    }
  }

  Future<void> _resetFolderProgress(String folderId) async {
    final updatedCards = <FlashcardItem>[];

    setState(() {
      for (final card in _cards) {
        if (card.folderId == folderId) {
          card.isMastered = false;
          card.resetReviewSchedule();
          updatedCards.add(card);
        }
      }
    });

    final uid = _firebaseUser?.uid;
    if (uid != null && updatedCards.isNotEmpty) {
      final batch = FirebaseFirestore.instance.batch();
      for (final card in updatedCards) {
        final ref = _userDoc(uid).collection('flashcards').doc(card.id);
        batch.update(ref, {
          'isMastered': false,
          ...card.reviewScheduleToFirestore(),
        });
      }
      await batch.commit();
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Folder progress reset.')));
  }

  void _openAuthDialog() {
    showAuthDialog(context, onLogin: _handleLogin, onSignUp: _handleSignUp);
  }

  Future<String?> _handleSignUp(String username, String password) async {
    final name = username.trim();
    if (name.length < 3) return 'Username must be at least 3 characters.';
    if (password.length < 6) return 'Password must be at least 6 characters.';

    try {
      final email = _toAuthEmail(name);
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await cred.user?.updateDisplayName(name);

      if (cred.user != null) {
        await _userDoc(cred.user!.uid).set({
          'username': name,
          'email': email,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return null;
      setState(() => _signedInUser = name);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Account created. Welcome, $name.')),
      );
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        return 'That username is already taken.';
      }
      if (e.code == 'weak-password') {
        return 'Password must be at least 6 characters.';
      }
      if (e.code == 'invalid-email') {
        return 'Use letters, numbers, dots, or underscores in your username.';
      }
      return e.message ?? 'Could not create account.';
    } catch (e) {
      return 'Sign up failed: $e';
    }
  }

  Future<String?> _handleLogin(String username, String password) async {
    final name = username.trim();
    if (name.isEmpty || password.isEmpty) {
      return 'Enter a username and password.';
    }

    try {
      final email = _toAuthEmail(name);
      final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final display = cred.user != null
          ? _displayNameForUser(cred.user!)
          : name;
      if (!mounted) return null;
      setState(() => _signedInUser = display);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Welcome back, $display.')));
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        return 'Wrong username or password.';
      }
      return e.message ?? 'Login failed.';
    } catch (e) {
      return 'Login failed: $e';
    }
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Signed out.')));
  }

  Future<void> _saveProgress() async {
    final uid = _firebaseUser?.uid;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Sign in first so your folders and progress sync to Firebase.',
          ),
        ),
      );
      return;
    }

    final batch = FirebaseFirestore.instance.batch();
    for (final folder in _folders) {
      batch.set(
        _userDoc(uid).collection('folders').doc(folder.id),
        folder.toFirestore(),
      );
    }
    for (final card in _cards) {
      batch.set(
        _userDoc(uid).collection('flashcards').doc(card.id),
        card.toFirestore(),
      );
    }
    await batch.commit();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All folders and progress synced to Firebase.'),
      ),
    );
  }

  void _toggleDifficultyFilter(CardDifficulty diff) {
    setState(() {
      _activeDifficultyFilter = _activeDifficultyFilter == diff
          ? CardDifficulty.none
          : diff;
    });
  }

  Future<void> _setCardDifficulty(String cardId, CardDifficulty diff) async {
    final card = _cards.firstWhere((c) => c.id == cardId);
    final newDiff = card.difficulty == diff ? CardDifficulty.none : diff;
    final now = DateTime.now();

    setState(() {
      card.difficulty = newDiff;
      card.updatedAt = now;
    });

    final uid = _firebaseUser?.uid;
    if (uid != null) {
      await _userDoc(uid).collection('flashcards').doc(cardId).update({
        'difficulty': newDiff.name,
        'updatedAt': Timestamp.fromDate(now),
      });
    }
  }

  Future<void> _toggleCardMastered(String cardId) async {
    final card = _cards.firstWhere((c) => c.id == cardId);
    final nextMastered = !card.isMastered;
    final now = DateTime.now();

    setState(() {
      card.isMastered = nextMastered;
      card.updatedAt = now;
      if (nextMastered) {
        final reviewCard = Flashcard(
          id: card.id,
          question: card.question,
          answer: card.answer,
          repetitions: card.repetitions,
          easeFactor: card.easeFactor,
          intervalDays: card.intervalDays,
          nextReviewDate: card.nextReviewDate,
        );
        SpacedRepetitionService.processReview(reviewCard, 5);
        card.repetitions = reviewCard.repetitions;
        card.easeFactor = reviewCard.easeFactor;
        card.intervalDays = reviewCard.intervalDays;
        card.nextReviewDate = reviewCard.nextReviewDate;
      }
    });

    final uid = _firebaseUser?.uid;
    if (uid != null) {
      final updates = <String, dynamic>{
        'isMastered': nextMastered,
        'updatedAt': Timestamp.fromDate(now),
      };
      if (nextMastered) {
        updates.addAll(card.reviewScheduleToFirestore());
      }
      await _userDoc(uid).collection('flashcards').doc(cardId).update(updates);
    }
  }

  Future<void> _editCardDialog(FlashcardItem card) async {
    final qController = TextEditingController(text: card.question);
    final aController = TextEditingController(text: card.answer);

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Flashcard'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qController,
              decoration: const InputDecoration(labelText: 'Question'),
              maxLines: 2,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: aController,
              decoration: const InputDecoration(labelText: 'Answer'),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (saved == true) {
      final newQ = qController.text.trim();
      final newA = aController.text.trim();
      final now = DateTime.now();

      setState(() {
        card.question = newQ;
        card.answer = newA;
        card.updatedAt = now;
      });

      final uid = _firebaseUser?.uid;
      if (uid != null) {
        await _userDoc(uid).collection('flashcards').doc(card.id).update({
          'question': newQ,
          'answer': newA,
          'updatedAt': Timestamp.fromDate(now),
        });
      }
    }
  }

  Future<void> _deleteCard(String cardId) async {
    setState(() {
      _cards.removeWhere((c) => c.id == cardId);
      _revealedCardIds.remove(cardId);
      if (_activeCardId == cardId) {
        _activeCardId = _activeFolderCards.isNotEmpty
            ? _activeFolderCards.first.id
            : null;
      }
    });

    final uid = _firebaseUser?.uid;
    if (uid != null) {
      await _userDoc(uid).collection('flashcards').doc(cardId).delete();
    }
  }

  Future<void> _openImportShareDialog() async {
    await showDialog<void>(
      context: context,
      builder: (context) => DefaultTabController(
        length: 2,
        child: AlertDialog(
          title: const Text('Import / Share Folder'),
          content: SizedBox(
            width: 440,
            height: 310,
            child: Column(
              children: [
                const TabBar(
                  tabs: [
                    Tab(text: 'Export / Share'),
                    Tab(text: 'Import Deck'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      ExportFolderTab(folders: _folders, cards: _cards),
                      ImportFolderTab(onImportJson: _importFolderFromJsonText),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> _importFolderFromJsonText(String rawJson) async {
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) {
        return 'Invalid deck JSON format.';
      }

      String baseName = (decoded['folderName'] ?? 'Shared Folder').toString();
      if (baseName.trim().isEmpty) baseName = 'Shared Folder';

      final existingNames = _folders.map((f) => f.name.toLowerCase()).toSet();
      String uniqueName = baseName;
      int suffix = 1;
      while (existingNames.contains(uniqueName.toLowerCase())) {
        uniqueName = '$baseName ($suffix)';
        suffix++;
      }

      final newFolderId = 'f_${DateTime.now().microsecondsSinceEpoch}';
      final newFolder = StudyFolder(id: newFolderId, name: uniqueName);
      final rawCards = (decoded['cards'] as List<dynamic>? ?? []);
      final importedCards = rawCards
          .where((m) => m is Map)
          .map(
            (m) => FlashcardItem.fromImportJson(
              Map<String, dynamic>.from(m as Map),
              targetFolderId: newFolderId,
            ),
          )
          .toList();

      final uid = _firebaseUser?.uid;
      if (uid != null) {
        final batch = FirebaseFirestore.instance.batch();
        batch.set(
          _userDoc(uid).collection('folders').doc(newFolder.id),
          newFolder.toFirestore(),
        );
        for (final card in importedCards) {
          batch.set(
            _userDoc(uid).collection('flashcards').doc(card.id),
            card.toFirestore(),
          );
        }
        await batch.commit();
      }

      return null;
    } catch (e) {
      return 'Could not parse deck JSON: $e';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TopHeaderBar(
            selectedLang: _selectedLang,
            onLogoTap: _returnToHome,
            onLangChanged: (v) {
              if (v != null) setState(() => _selectedLang = v);
            },
            onSignUpTap: _openAuthDialog,
            signedInUser: _signedInUser,
            onSignOutTap: _signOut,
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width:
                      (_activeFolder != null &&
                          _viewMode != AppViewMode.mainHome)
                      ? _sidebarWidthInFolder
                      : _sidebarWidth,
                  child: _buildSidebar(),
                ),
                Expanded(child: _buildMainBody()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    final folder = _activeFolder;
    final isInsideFolder = folder != null && _viewMode != AppViewMode.mainHome;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ElevatedButton(
                onPressed: _showSortSheet,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.ink,
                  elevation: 0,
                  side: const BorderSide(color: AppColors.border),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'EDIT',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              if (isInsideFolder) ...[
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: _returnToHome,
                  icon: const Icon(Icons.arrow_back, size: 14),
                  label: const Text('Folders', style: TextStyle(fontSize: 11)),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: isInsideFolder
                ? FolderFlashcardsSidebarList(
                    folder: folder,
                    cards: _cardsInFolder(folder.id),
                    selectedCardId: _activeCardId,
                    onSelectCard: (card) {
                      setState(() {
                        _activeCardId = card.id;
                        _viewMode = AppViewMode.folderContent;
                      });
                    },
                  )
                : FoldersAndUnsortedSidebarList(
                    folders: _sortedFolders,
                    activeFolderId: _activeFolderId,
                    cardsInFolder: _cardsInFolder,
                    unsortedBySourceFile: _unsortedBySourceFile,
                    expandedSourceFiles: _expandedSourceFiles,
                    onFolderTap: (f) => _openFolder(f.id),
                    onAddFolderTap: _createFolderDialog,
                    onToggleSourceFile: (fileName) {
                      setState(() {
                        if (_expandedSourceFiles.contains(fileName)) {
                          _expandedSourceFiles.remove(fileName);
                        } else {
                          _expandedSourceFiles.add(fileName);
                        }
                      });
                    },
                    onMoveSourceGroupToFolder: _moveSourceGroupToFolder,
                  ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _openImportShareDialog,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.ink,
                elevation: 0,
                side: const BorderSide(color: AppColors.border),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Import / Share Folder',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainBody() {
    switch (_viewMode) {
      case AppViewMode.mainHome:
        return MainHomeBody(onDropOrUploadTap: _handleFileDropOrUpload);
      case AppViewMode.folderContent:
        final folder = _activeFolder;
        if (folder == null) return const SizedBox.shrink();
        final deck = _activeFolderCards;
        final currentCard = deck.isEmpty
            ? null
            : deck.firstWhere(
                (c) => c.id == _activeCardId,
                orElse: () => deck.first,
              );
        return FolderContentBody(
          folder: folder,
          totalCardCount: _cardsInFolder(folder.id).length,
          progressPercent: _folderProgressPercent(folder.id),
          activeFilter: _activeDifficultyFilter,
          cards: deck,
          activeCardId: currentCard?.id,
          showExportedOwnerDifficulties: _showExportedOwnerDifficulties,
          onToggleExportedOwnerDifficulties: () {
            setState(() {
              _showExportedOwnerDifficulties = !_showExportedOwnerDifficulties;
            });
          },
          onViewAllTap: () {
            setState(() {
              _showAllAnswersNumbered = false;
              _revealedCardIds.clear();
              _viewMode = AppViewMode.folderTileView;
            });
          },
          onSaveProgressTap: _saveProgress,
          onResetTap: () => _resetFolderProgress(folder.id),
          onBlueFilterTap: () => _toggleDifficultyFilter(CardDifficulty.blue),
          onPinkFilterTap: () => _toggleDifficultyFilter(CardDifficulty.pink),
          onSelectCard: (cardId) => setState(() => _activeCardId = cardId),
          onCardSetDifficulty: _setCardDifficulty,
          onCardToggleMastered: _toggleCardMastered,
        );
      case AppViewMode.folderTileView:
        final folder = _activeFolder;
        if (folder == null) return const SizedBox.shrink();
        return FolderTileViewBody(
          folder: folder,
          totalCardCount: _cardsInFolder(folder.id).length,
          cards: _activeFolderCards,
          progressPercent: _folderProgressPercent(folder.id),
          activeFilter: _activeDifficultyFilter,
          showAllAnswersNumbered: _showAllAnswersNumbered,
          revealedCardIds: _revealedCardIds,
          showExportedOwnerDifficulties: _showExportedOwnerDifficulties,
          onBackToSingleView: () {
            setState(() => _viewMode = AppViewMode.folderContent);
          },
          onSaveProgressTap: _saveProgress,
          onResetTap: () => _resetFolderProgress(folder.id),
          onBlueFilterTap: () => _toggleDifficultyFilter(CardDifficulty.blue),
          onPinkFilterTap: () => _toggleDifficultyFilter(CardDifficulty.pink),
          onToggleSeeAllAnswers: () {
            setState(() {
              _showAllAnswersNumbered = !_showAllAnswersNumbered;
            });
          },
          onToggleSingleCardAnswer: (cardId) {
            setState(() {
              if (_revealedCardIds.contains(cardId)) {
                _revealedCardIds.remove(cardId);
              } else {
                _revealedCardIds.add(cardId);
              }
            });
          },
          onEditCard: _editCardDialog,
          onDeleteCard: _deleteCard,
          onCardSetDifficulty: _setCardDifficulty,
        );
    }
  }
}

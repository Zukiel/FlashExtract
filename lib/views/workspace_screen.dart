import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:provider/provider.dart';

import '../controllers/flashcard_controller.dart';
import '../models/flashcard.dart';
import '../models/study_folder.dart';
import '../services/file_import_service.dart';
import 'folders_and_flashcards.dart';
import 'main_body.dart';
import 'sidebar.dart';
import 'theme.dart';
import 'upload_folder_dialog.dart';

enum AppViewMode { mainHome, folderContent, folderTileView }

class WorkspaceScreen extends StatefulWidget {
  const WorkspaceScreen({super.key});

  @override
  State<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends State<WorkspaceScreen> {
  static const double _sidebarWidth = 340;
  static const double _sidebarWidthInFolder = 420;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  AppViewMode _viewMode = AppViewMode.mainHome;
  FolderSortOption _sortOption = FolderSortOption.mostRecent;
  String? _activeFolderId;
  String? _activeCardId;
  bool _isEditingDeckNames = false;
  bool _isSidebarCollapsed = false;

  final Set<String> _revealedCardIds = {};

  bool _isUploading = false;
  double _uploadProgress = 0.0;
  String _uploadStatus = '';

  StreamSubscription<User?>? _authSub;
  User? _firebaseUser;
  String? _signedInUser;

  List<StudyFolder> _folders = [];
  List<Flashcard> _cards = [];

  @override
  void initState() {
    super.initState();
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      _firebaseUser = currentUser;
      _signedInUser = _displayNameForUser(currentUser);
    }

    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) async {
      if (!mounted) return;
      if (user == null) {
        context.read<FlashcardController>().replaceWorkspace(
          folders: const [],
          cards: const [],
        );
        setState(() {
          _firebaseUser = null;
          _signedInUser = null;
          _folders = [];
          _cards = [];
          _activeFolderId = null;
          _activeCardId = null;
          _isEditingDeckNames = false;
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
            .map((doc) => Flashcard.fromFirestore(doc))
            .toList();
        _activeFolderId = null;
        _activeCardId = null;
        _isEditingDeckNames = false;
        _viewMode = AppViewMode.mainHome;
      });
      context.read<FlashcardController>().replaceWorkspace(
        folders: _folders,
        cards: _cards,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to load cloud data: $e')));
    }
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

  List<Flashcard> _cardsInFolder(String folderId) {
    return _cards.where((c) => c.folderId == folderId).toList();
  }

  List<Flashcard> get _activeFolderCards {
    final folder = _activeFolder;
    if (folder == null) return [];
    return _cardsInFolder(folder.id);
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
      _revealedCardIds.clear();
      _isEditingDeckNames = false;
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
      _revealedCardIds.clear();
      _isEditingDeckNames = false;
      _viewMode = AppViewMode.mainHome;
    });
  }

  Future<void> _renameFolder(String folderId, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;

    final index = _folders.indexWhere((f) => f.id == folderId);
    if (index < 0) return;

    final existing = _folders[index];
    if (existing.name == trimmed) return;

    setState(() {
      _folders[index] = StudyFolder(
        id: existing.id,
        name: trimmed,
        lastOpenedAt: existing.lastOpenedAt,
      );
    });
    context.read<FlashcardController>().replaceWorkspace(
      folders: _folders,
      cards: _cards,
    );

    final uid = _firebaseUser?.uid;
    if (uid != null) {
      try {
        await _userDoc(uid)
            .collection('folders')
            .doc(folderId)
            .update({'name': trimmed});
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Renamed locally, cloud sync failed: $error')),
        );
      }
    }
  }

  Future<void> _createFolderDialog() async {
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Deck'),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: isMobile ? const TextStyle(fontSize: 16) : null,
          decoration: const InputDecoration(
            hintText: 'e.g., Operating Systems',
          ),
          onSubmitted: (value) {
            FocusManager.instance.primaryFocus?.unfocus();
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) Navigator.pop(context, value.trim());
            });
          },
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
      context.read<FlashcardController>().addFolder(newFolder);

      final uid = _firebaseUser?.uid;
      if (uid != null) {
        await _userDoc(uid)
            .collection('folders')
            .doc(newFolder.id)
            .set(newFolder.toFirestore());
      }
    }
  }

  Future<void> _showEditOptionsSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_outlined, size: 20),
              title: const Text(
                'Edit / Change Deck Name',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                'Click on a deck name to rename it',
                style: TextStyle(fontSize: 12),
              ),
              onTap: () {
                Navigator.pop(context);
                setState(() => _isEditingDeckNames = true);
              },
            ),
            const Divider(height: 1),
            const ListTile(
              title: Text(
                'Sort Decks By',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            RadioGroup<FolderSortOption>(
              groupValue: _sortOption,
              onChanged: (value) {
                if (value != null) {
                  Navigator.pop(context);
                  setState(() => _sortOption = value);
                }
              },
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioListTile<FolderSortOption>(
                    title: Text('Most Recent'),
                    value: FolderSortOption.mostRecent,
                  ),
                  RadioListTile<FolderSortOption>(
                    title: Text('Number of Flashcards'),
                    value: FolderSortOption.cardCount,
                  ),
                  RadioListTile<FolderSortOption>(
                    title: Text('Alphabetically (A–Z)'),
                    value: FolderSortOption.alphabetical,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<int?> _showCardCountDialog({
    required int fileCount,
    required String firstFileName,
  }) {
    final subtitle = fileCount == 1
        ? firstFileName
        : '$fileCount PDF files selected';

    return showDialog<int>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.28),
      builder: (_) => _CardCountDialog(subtitle: subtitle),
    );
  }

  Future<void> _handleFileUpload() async {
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

    setState(() {
      _isUploading = true;
      _uploadProgress = 0.12;
      _uploadStatus = 'Reading ${filesToImport.first.name}...';
    });

    final rawFiles = <Uint8ListWithName>[];
    try {
      for (int i = 0; i < filesToImport.length; i++) {
        final file = filesToImport[i];
        if (mounted) {
          setState(() {
            _uploadProgress =
                0.15 + (0.25 * ((i + 1) / filesToImport.length));
            _uploadStatus = 'Reading ${file.name}...';
          });
        }
        final bytes = await file.readBytes();
        rawFiles.add(Uint8ListWithName(bytes: bytes, name: file.name));
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isUploading = false;
        _uploadProgress = 0.0;
        _uploadStatus = '';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not read selected PDF(s): $error')),
      );
      return;
    }

    if (!mounted) return;

    setState(() {
      _uploadProgress = 0.45;
      _uploadStatus = 'Select number of flashcards...';
    });

    final targetCardCount = await _showCardCountDialog(
      fileCount: filesToImport.length,
      firstFileName: filesToImport.first.name,
    );

    if (!mounted) return;
    if (targetCardCount == null) {
      setState(() {
        _isUploading = false;
        _uploadProgress = 0.0;
        _uploadStatus = '';
      });
      return;
    }

    setState(() {
      _uploadProgress = 0.60;
      _uploadStatus = 'Generating $targetCardCount flashcards...';
    });

    late final List<Flashcard> generatedCards;
    try {
      generatedCards = await context
          .read<FlashcardController>()
          .generateFlashcardsFromPdfs(
            rawFiles,
            apiKey: apiKey,
            targetTotalCards: targetCardCount,
          );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isUploading = false;
        _uploadProgress = 0.0;
        _uploadStatus = '';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not generate flashcards: $error')),
      );
      return;
    }

    if (!mounted) return;
    if (generatedCards.isEmpty) {
      setState(() {
        _isUploading = false;
        _uploadProgress = 0.0;
        _uploadStatus = '';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('The selected PDFs produced no flashcards.'),
        ),
      );
      return;
    }

    setState(() {
      _uploadProgress = 1.0;
      _uploadStatus = 'Upload complete!';
    });

    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;

    setState(() {
      _isUploading = false;
      _uploadProgress = 0.0;
      _uploadStatus = '';
    });

    if (skippedDuplicates > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Skipped $skippedDuplicates duplicate PDF(s).'),
        ),
      );
    }

    final pendingByFile = <String, List<Flashcard>>{};
    for (final card in generatedCards) {
      final source = card.sourceFileName.isEmpty
          ? filesToImport.first.name
          : card.sourceFileName;
      pendingByFile.putIfAbsent(source, () => []).add(card);
    }

    await showUploadFolderAssignmentDialog(
      context,
      pendingFilesBySource: pendingByFile,
      initialFolders: _sortedFolders,
      getFolderCardCount: (folderId) => _cardsInFolder(folderId).length,
      onAssignToExistingFolder: _assignUploadedFileToFolder,
      onCreateFolderAndAssign: _createFolderAndAssignUploadedFile,
    );
  }

  Future<void> _assignUploadedFileToFolder(
    String sourceFileName,
    List<Flashcard> cards,
    String targetFolderId,
  ) async {
    final now = DateTime.now();
    for (final card in cards) {
      card.folderId = targetFolderId;
      card.updatedAt = now;
    }

    setState(() {
      _cards.addAll(cards);
    });
    context.read<FlashcardController>().replaceWorkspace(
      folders: _folders,
      cards: _cards,
    );

    final uid = _firebaseUser?.uid;
    if (uid != null && cards.isNotEmpty) {
      try {
        final batch = FirebaseFirestore.instance.batch();
        for (final card in cards) {
          final ref = _userDoc(uid).collection('flashcards').doc(card.id);
          batch.set(ref, card.toFirestore());
        }
        await batch.commit();
      } catch (error) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved locally, cloud sync failed: $error')),
        );
      }
    }
  }

  Future<StudyFolder?> _createFolderAndAssignUploadedFile(
    String folderName,
    String sourceFileName,
    List<Flashcard> cards,
  ) async {
    final trimmed = folderName.trim();
    if (trimmed.isEmpty) return null;

    final now = DateTime.now();
    final newFolder = StudyFolder(
      id: 'f_${now.microsecondsSinceEpoch}',
      name: trimmed,
      lastOpenedAt: now,
    );

    for (final card in cards) {
      card.folderId = newFolder.id;
      card.updatedAt = now;
    }

    setState(() {
      _folders.add(newFolder);
      _cards.addAll(cards);
    });
    context.read<FlashcardController>().replaceWorkspace(
      folders: _folders,
      cards: _cards,
    );

    final uid = _firebaseUser?.uid;
    if (uid != null) {
      try {
        final batch = FirebaseFirestore.instance.batch();
        batch.set(
          _userDoc(uid).collection('folders').doc(newFolder.id),
          newFolder.toFirestore(),
        );
        for (final card in cards) {
          batch.set(
            _userDoc(uid).collection('flashcards').doc(card.id),
            card.toFirestore(),
          );
        }
        await batch.commit();
      } catch (error) {
        if (!mounted) return newFolder;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved locally, cloud sync failed: $error')),
        );
      }
    }

    return newFolder;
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
      FocusManager.instance.primaryFocus?.unfocus();
      setState(() {
        _firebaseUser = cred.user;
        _signedInUser = name;
      });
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
      FocusManager.instance.primaryFocus?.unfocus();
      setState(() {
        _firebaseUser = cred.user;
        _signedInUser = display;
      });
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
    FocusManager.instance.primaryFocus?.unfocus();
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Signed out.')));
  }

  Future<void> _toggleCardMastered(String cardId) async {
    final card = _cards.firstWhere((c) => c.id == cardId);
    final now = DateTime.now();

    context.read<FlashcardController>().toggleCardMastered(cardId);
    card.updatedAt = now;
    setState(() {});

    if (card.isMastered &&
        _viewMode == AppViewMode.folderContent &&
        _activeCardId == cardId) {
      final deck = _activeFolderCards;
      final currentIndex = deck.indexWhere((c) => c.id == cardId);
      if (currentIndex >= 0 && currentIndex + 1 < deck.length) {
        final nextCardId = deck[currentIndex + 1].id;
        Future<void>.delayed(const Duration(milliseconds: 250), () {
          if (!mounted) return;
          if (_viewMode == AppViewMode.folderContent &&
              _activeCardId == cardId &&
              card.isMastered) {
            setState(() => _activeCardId = nextCardId);
          }
        });
      }
    }

    final uid = _firebaseUser?.uid;
    if (uid != null) {
      final updates = <String, dynamic>{
        'isMastered': card.isMastered,
        'updatedAt': Timestamp.fromDate(now),
      };
      if (card.isMastered) {
        updates.addAll(card.reviewScheduleToFirestore());
      }
      await _userDoc(uid).collection('flashcards').doc(cardId).update(updates);
    }
  }

  Future<void> _editCardDialog(Flashcard card) async {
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
      if (newQ.isEmpty || newA.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Question and answer cannot be empty.')),
        );
        return;
      }
      final now = DateTime.now();

      setState(() {
        card.question = newQ;
        card.answer = newA;
        card.updatedAt = now;
      });
      context.read<FlashcardController>().editCard(card.id, newQ, newA);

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
    context.read<FlashcardController>().deleteCard(cardId);

    final uid = _firebaseUser?.uid;
    if (uid != null) {
      await _userDoc(uid).collection('flashcards').doc(cardId).delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeUser = _signedInUser;
    final isAuthenticated = _firebaseUser != null || activeUser != null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 760;
        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: Colors.white,
          drawer: isAuthenticated && isMobile
              ? Drawer(
                  width: constraints.maxWidth < 420
                      ? constraints.maxWidth * 0.88
                      : 360,
                  child: SafeArea(
                    child: _buildSidebar(
                      onNavigate: () => Navigator.of(context).pop(),
                    ),
                  ),
                )
              : null,
          body: isAuthenticated
              ? Column(
                  children: [
                    TopHeaderBar(
                      onLogoTap: _returnToHome,
                      signedInUser: activeUser ?? 'User',
                      onSignOutTap: _signOut,
                      onMenuTap: isMobile
                          ? () => _scaffoldKey.currentState?.openDrawer()
                          : null,
                    ),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (!isMobile)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeInOut,
                              width: _isSidebarCollapsed
                                  ? 72
                                  : (_activeFolder != null &&
                                        _viewMode != AppViewMode.mainHome)
                                  ? _sidebarWidthInFolder
                                  : _sidebarWidth,
                              child: _isSidebarCollapsed
                                  ? _buildCollapsedSidebar()
                                  : _buildSidebar(
                                      onCollapse: () => setState(
                                        () => _isSidebarCollapsed = true,
                                      ),
                                    ),
                            ),
                          Expanded(child: _buildMainBody()),
                        ],
                      ),
                    ),
                  ],
                )
              : LoginPage(onLogin: _handleLogin, onSignUp: _handleSignUp),
        );
      },
    );
  }

  Widget _buildSidebar({VoidCallback? onNavigate, VoidCallback? onCollapse}) {
    final folder = _activeFolder;
    final isInsideFolder = folder != null && _viewMode != AppViewMode.mainHome;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 120) {
          return _buildNarrowSidebar(onNavigate: onNavigate);
        }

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
                  if (!isInsideFolder && !_isEditingDeckNames)
                    ElevatedButton(
                      onPressed: _showEditOptionsSheet,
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
                  if (!isInsideFolder && _isEditingDeckNames)
                    ElevatedButton(
                      onPressed: () {
                        FocusScope.of(context).unfocus();
                        setState(() => _isEditingDeckNames = false);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        foregroundColor: Colors.white,
                        elevation: 0,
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
                        'DONE',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  if (isInsideFolder)
                    TextButton.icon(
                      onPressed: _returnToHome,
                      icon: const Icon(Icons.arrow_back, size: 14),
                      label: const Text(
                        'Decks',
                        style: TextStyle(fontSize: 11),
                      ),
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
                  if (onCollapse != null) ...[
                    const Spacer(),
                    IconButton(
                      onPressed: onCollapse,
                      tooltip: 'Collapse sidebar',
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.chevron_left, size: 20),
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
                          onNavigate?.call();
                        },
                      )
                    : FoldersAndUnsortedSidebarList(
                        folders: _sortedFolders,
                        activeFolderId: _activeFolderId,
                        cardsInFolder: _cardsInFolder,
                        unsortedBySourceFile: const {},
                        expandedSourceFiles: const {},
                        isEditingNames: _isEditingDeckNames,
                        onRenameFolder: _renameFolder,
                        onFolderTap: (f) {
                          _openFolder(f.id);
                          onNavigate?.call();
                        },
                        onAddFolderTap: _createFolderDialog,
                        onToggleSourceFile: (_) {},
                        onMoveSourceGroupToFolder: (_, _) {},
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNarrowSidebar({VoidCallback? onNavigate}) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          IconButton(
            onPressed: () {
              _returnToHome();
              onNavigate?.call();
            },
            tooltip: 'Back to decks',
            constraints: const BoxConstraints.tightFor(width: 32, height: 32),
            padding: EdgeInsets.zero,
            icon: const Icon(Icons.arrow_back, size: 18),
          ),
          Expanded(
            child: ListView(
              children: [
                for (final item in _sortedFolders)
                  Tooltip(
                    message: item.name,
                    child: IconButton(
                      onPressed: () {
                        _openFolder(item.id);
                        onNavigate?.call();
                      },
                      constraints: const BoxConstraints.tightFor(
                        width: 32,
                        height: 32,
                      ),
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.folder_outlined, size: 18),
                    ),
                  ),
                IconButton(
                  onPressed: _createFolderDialog,
                  tooltip: 'Create deck',
                  constraints: const BoxConstraints.tightFor(
                    width: 32,
                    height: 32,
                  ),
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.add, size: 18),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollapsedSidebar() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          IconButton(
            onPressed: () => setState(() => _isSidebarCollapsed = false),
            tooltip: 'Expand sidebar',
            icon: const Icon(Icons.chevron_right),
          ),
          const Divider(height: 16, indent: 12, endIndent: 12),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 4),
              children: [
                for (final folder in _sortedFolders)
                  Tooltip(
                    message: folder.name,
                    child: InkWell(
                      onTap: () => _openFolder(folder.id),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 12,
                        ),
                        child: DeckIcon(
                          width: 44,
                          isSelected: folder.id == _activeFolderId,
                        ),
                      ),
                    ),
                  ),
                Tooltip(
                  message: 'Create deck',
                  child: IconButton(
                    onPressed: _createFolderDialog,
                    icon: const Icon(Icons.add),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainBody() {
    switch (_viewMode) {
      case AppViewMode.mainHome:
        return MainHomeBody(
          onUploadTap: _handleFileUpload,
          isUploading: _isUploading,
          uploadProgress: _uploadProgress,
          uploadStatus: _uploadStatus,
        );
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
          cards: deck,
          activeCardId: currentCard?.id,
          onViewAllTap: () {
            setState(() {
              _revealedCardIds.clear();
              _viewMode = AppViewMode.folderTileView;
            });
          },
          onSelectCard: (cardId) => setState(() => _activeCardId = cardId),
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
          revealedCardIds: _revealedCardIds,
          onBackToSingleView: () {
            setState(() => _viewMode = AppViewMode.folderContent);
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
          onCardToggleMastered: _toggleCardMastered,
        );
    }
  }
}

class _CardCountDialog extends StatefulWidget {
  final String subtitle;

  const _CardCountDialog({required this.subtitle});

  @override
  State<_CardCountDialog> createState() => _CardCountDialogState();
}

class _CardCountDialogState extends State<_CardCountDialog> {
  final TextEditingController _controller = TextEditingController(text: '15');
  final FocusNode _focusNode = FocusNode();
  String? _errorText;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_isSubmitting) return;
    final parsed = int.tryParse(_controller.text.trim());
    if (parsed == null || parsed < 1 || parsed > 50) {
      setState(() {
        _errorText = 'Enter a number between 1 and 50.';
      });
      return;
    }

    _isSubmitting = true;
    _focusNode.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.of(context).pop(parsed);
      }
    });
  }

  void _cancel() {
    if (_isSubmitting) return;
    _isSubmitting = true;
    _focusNode.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.of(context).pop(null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Icon(
                      Icons.style_outlined,
                      size: 18,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Flashcards to Generate',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _controller,
                focusNode: _focusNode,
                autofocus: true,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.ink,
                ),
                onChanged: (_) {
                  if (_errorText != null) {
                    setState(() => _errorText = null);
                  }
                },
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'Number of cards (1–50)',
                  hintText: 'e.g., 15',
                  suffixText: 'cards',
                  errorText: _errorText,
                  labelStyle: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                  hintStyle: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textTertiary,
                  ),
                  suffixStyle: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.border,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.border,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: AppColors.ink,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _cancel,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                    ),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _submit,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.ink,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Generate',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

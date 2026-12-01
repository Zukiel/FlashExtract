import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'theme.dart';
import 'workspace_screen.dart';

Future<void> runFlashExtract() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const FlashcardStudioApp());
}

class FlashcardStudioApp extends StatelessWidget {
  const FlashcardStudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FlashExtract',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const WorkspaceScreen(),
    );
  }
}

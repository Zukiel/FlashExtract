import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../controllers/flashcard_controller.dart';
import '../services/firebase_options.dart';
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
      home: ChangeNotifierProvider(
        create: (_) => FlashcardController(),
        child: const WorkspaceScreen(),
      ),
    );
  }
}

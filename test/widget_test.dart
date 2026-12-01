import 'package:flash_extract/models/flashcard.dart';
import 'package:flash_extract/models/study_folder.dart';
import 'package:flash_extract/views/upload_folder_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('uploaded-file organizer fits a mobile viewport', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final dialog = UploadFolderAssignmentDialog(
      pendingFilesBySource: {
        'a-long-uploaded-document-name.pdf': [
          Flashcard(id: 'card-1', question: 'Question', answer: 'Answer'),
        ],
      },
      initialFolders: [StudyFolder(id: 'deck-1', name: 'Biology')],
      getFolderCardCount: (_) => 0,
      onAssignToExistingFolder: (_, _, _) async {},
      onCreateFolderAndAssign: (_, _, _) async => null,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () =>
                  showDialog<void>(context: context, builder: (_) => dialog),
              child: const Text('Open organizer'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open organizer'));
    await tester.pumpAndSettle();

    expect(find.text('UPLOADED FILE'), findsOneWidget);
    expect(find.text('DECKS'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('New Deck'));
    await tester.pumpAndSettle();

    final nameField = tester.widget<TextField>(find.byType(TextField));
    expect(nameField.style?.fontSize, 16);
    expect(tester.takeException(), isNull);
  });
}

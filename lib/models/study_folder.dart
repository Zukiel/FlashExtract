import 'package:cloud_firestore/cloud_firestore.dart';

class StudyFolder {
  final String id;
  String name;
  DateTime lastOpenedAt;

  StudyFolder({required this.id, required this.name, DateTime? lastOpenedAt})
    : lastOpenedAt = lastOpenedAt ?? DateTime.now();

  Map<String, dynamic> toFirestore() {
    return {'name': name, 'lastOpenedAt': Timestamp.fromDate(lastOpenedAt)};
  }

  factory StudyFolder.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};
    final rawOpened = data['lastOpenedAt'];

    return StudyFolder(
      id: doc.id,
      name: (data['name'] ?? 'Untitled Folder').toString(),
      lastOpenedAt: rawOpened is Timestamp
          ? rawOpened.toDate()
          : DateTime.now(),
    );
  }
}

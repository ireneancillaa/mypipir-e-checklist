import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';

class KandangTypeService {
  KandangTypeService({FirebaseFirestore? firestore}) : _firestore = firestore;

  final FirebaseFirestore? _firestore;
  static const String _docId = 'VY01tpMED8CEv8y3FV4r';

  Future<void> _ensureFirebaseInitialized() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  }

  Future<List<String>> _fetchFromCollection(
      String collectionName, String fieldName) async {
    await _ensureFirebaseInitialized();
    final firestore = _firestore ?? FirebaseFirestore.instance;

    debugPrint(
        'DEBUG: Fetching from path: contact_verification/$_docId/$collectionName');

    final snapshot = await firestore
        .collection('contact_verification')
        .doc(_docId)
        .collection(collectionName)
        .get();

    debugPrint('DEBUG: Snapshot docs count: ${snapshot.docs.length}');

    final options = snapshot.docs
        .map((doc) {
          final data = doc.data();
          debugPrint('DEBUG: Document ${doc.id} data: $data');
          return data[fieldName]?.toString().trim() ?? '';
        })
        .where((value) => value.isNotEmpty)
        .toList()
      ..sort();

    debugPrint('DEBUG: Final options for $collectionName: $options');
    return options;
  }

  Future<List<String>> fetchKandangTypes() async {
    return _fetchFromCollection('tipe_kandang', 'tipe');
  }

  Future<List<String>> fetchStatusKandang() async {
    return _fetchFromCollection('status_kandang', 'status');
  }
}

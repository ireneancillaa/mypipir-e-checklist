import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../firebase_options.dart';

class ContactVerificationService {
  ContactVerificationService({FirebaseFirestore? firestore})
      : _firestore = firestore;

  final FirebaseFirestore? _firestore;

  Future<void> _ensureFirebaseInitialized() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  }

  Future<String?> fetchOtpByContact({
    required String contact,
    required bool isPhoneNumber,
  }) async {
    await _ensureFirebaseInitialized();
    final firestore = _firestore ?? FirebaseFirestore.instance;

    final contactTrimmed = contact.trim();

    final fieldName = isPhoneNumber ? 'phone' : 'email';

    // Debug logging
    debugPrint('🔍 Mencari di Firestore:');
    debugPrint('   Field: $fieldName');
    debugPrint('   Value: "$contactTrimmed"');
    debugPrint('   Length: ${contactTrimmed.length}');

    final byField = await firestore
        .collection('contact_verification')
        .where(fieldName, isEqualTo: contactTrimmed)
        .limit(1)
        .get();

    debugPrint('   Hasil: ${byField.docs.length} dokumen');

    if (byField.docs.isEmpty) {
      // Coba ambil semua data untuk debug
      final allDocs =
          await firestore.collection('contact_verification').limit(5).get();
      debugPrint('📋 Sample data di Firestore (5 pertama):');
      for (var doc in allDocs.docs) {
        debugPrint('   Doc ID: ${doc.id}');
        debugPrint('   Data: ${doc.data()}');
      }
    }

    if (byField.docs.isNotEmpty) {
      final data = byField.docs.first.data();
      return data['otp']?.toString();
    }

    return null;
  }
}

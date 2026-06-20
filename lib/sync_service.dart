import 'package:firebase_auth/firebase_auth.dart';

import 'sqlit.dart';
import 'firestore_service.dart';
import 'transaction.dart';

class SyncService {
  final FirestoreService firestore = FirestoreService();

  Future<void> sync() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final unsynced =
    await SQLiteService.getUnsyncedTransactions();

    for (TransactionModel transaction in unsynced) {
      try {
        // 1. رفع إلى Firebase
        final firebaseId = await firestore.addExpense(
          user.uid,
          transaction,
        );

        // 2. تحديث الحالة محلياً (مهم جداً)
        await SQLiteService.markAsSynced(
          transaction.id!,
          firebaseId,
        );
      } catch (e) {
        // لو فشل الرفع، نخليه كما هو (synced = 0)
        continue;
      }
    }
  }
}
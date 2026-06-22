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

        final firebaseId = await firestore.addExpense(
          user.uid,
          transaction,
        );

        await SQLiteService.markAsSynced(
          transaction.id!,
          firebaseId,
        );
      } catch (e) {

        continue;
      }
    }
  }
}
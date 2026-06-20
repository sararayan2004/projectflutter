import 'package:cloud_firestore/cloud_firestore.dart';
import 'transaction.dart';

class FirestoreService {
  final FirebaseFirestore db = FirebaseFirestore.instance;

  // ➕ ADD
  Future<String> addExpense(String uid, TransactionModel transaction) async {
    final doc = await db
        .collection('users')
        .doc(uid)
        .collection('expenses')
        .add({
          'title': transaction.title,
          'amount': transaction.amount,
          'type': transaction.type,
          'category': transaction.category,
          'date': transaction.date,
        });

    return doc.id;
  }

  // 📥 GET ALL
  Future<List<TransactionModel>> getExpenses(String uid) async {
    final snap = await db
        .collection('users')
        .doc(uid)
        .collection('expenses')
        .get();

    return snap.docs.map((doc) {
      return TransactionModel(
        firebaseId: doc.id,
        title: doc['title'],
        amount: (doc['amount'] as num).toDouble(),
        type: doc['type'],
        category: doc['category'],
        date: doc['date'],
        synced: 1,
      );
    }).toList();
  }

  // ✏️ UPDATE
  Future<void> updateExpense(String uid, TransactionModel transaction) async {
    if (transaction.firebaseId == null) return;

    await db
        .collection('users')
        .doc(uid)
        .collection('expenses')
        .doc(transaction.firebaseId)
        .update({
          'title': transaction.title,
          'amount': transaction.amount,
          'type': transaction.type,
          'category': transaction.category,
          'date': transaction.date,
        });
  }

  // 🗑 DELETE
  Future<void> deleteExpense(String uid, String firebaseId) async {
    await db
        .collection('users')
        .doc(uid)
        .collection('expenses')
        .doc(firebaseId)
        .delete();
  }

  // 🔍 CHECK DOCUMENT
  Future<bool> exists(String uid, String firebaseId) async {
    final doc = await db
        .collection('users')
        .doc(uid)
        .collection('expenses')
        .doc(firebaseId)
        .get();

    return doc.exists;
  }
}

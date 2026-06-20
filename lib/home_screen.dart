import 'package:flutter/material.dart';
import 'sqlit.dart';
import 'transaction.dart';
import 'add_transcation.dart';
import 'sync_service.dart';
import 'firestore_service.dart';

class HomeScreen extends StatefulWidget {
  final String uid;

  const HomeScreen(this.uid, {super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<TransactionModel> data = [];

  final SyncService syncService = SyncService();
  final FirestoreService firestoreService = FirestoreService();

  void load() async {
    data = await SQLiteService.getAll();
    setState(() {});
  }

  @override
  void initState() {
    super.initState();

    load();

    Future.delayed(Duration.zero, () async {
      await syncService.sync();
      load(); // 🔥 مهم لتحديث الحالة بعد Sync
    });
  }

  @override
  Widget build(BuildContext context) {
    double income = 0;
    double expense = 0;

    for (var t in data) {
      if (t.type == "income") {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Expense Tracker"),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: () async {
              await syncService.sync();
              load(); // 🔥 تحديث البيانات بعد Sync

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Data Synced Successfully"),
                  ),
                );
              }
            },
          ),
        ],
      ),

      body: Column(
        children: [
          const SizedBox(height: 10),

          Text(
            "Income: $income",
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          Text(
            "Expense: $expense",
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          Text(
            "Balance: ${income - expense}",
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: ListView.builder(
              itemCount: data.length,
              itemBuilder: (_, i) {
                final t = data[i];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),

// 🔥 لون الكارد حسب sync
                  color: t.synced == 1
                      ? Colors.green.shade50
                      : Colors.red.shade50,

                  child: ListTile(
                    title: Text(
                      t.title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: t.synced == 1
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),

                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.category),

                        Text(
                          t.synced == 1
                              ? "Synced"
                              : "Not Synced",
                          style: TextStyle(
                            color: t.synced == 1
                                ? Colors.green
                                : Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),

                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [Text(
                        "${t.amount}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                        // EDIT
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AddTransactionScreen(
                                  widget.uid,
                                  edit: t,
                                ),
                              ),
                            ).then((_) => load());
                          },
                        ),

                        // DELETE
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () async {
                            try {
                              if (t.firebaseId != null &&
                                  t.firebaseId!.isNotEmpty) {
                                await firestoreService.deleteExpense(
                                  widget.uid,
                                  t.firebaseId!,
                                );
                              }

                              await SQLiteService.delete(t.id!);

                              load();
                            } catch (e) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                SnackBar(
                                  content: Text("Delete Error: $e"),
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddTransactionScreen(widget.uid),
            ),
          ).then((_) => load());
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'transaction.dart';
import 'sqlit.dart';

class AddTransactionScreen extends StatefulWidget {
  final String uid;
  final TransactionModel? edit;

  const AddTransactionScreen(
      this.uid, {
        this.edit,
        super.key,
      });

  @override
  State<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState
    extends State<AddTransactionScreen> {
  final title = TextEditingController();
  final amount = TextEditingController();

  @override
  void initState() {
    super.initState();

    if (widget.edit != null) {
      title.text = widget.edit!.title;
      amount.text = widget.edit!.amount.toString();
    }
  }

  Future<void> saveTransaction() async {
    if (title.text.trim().isEmpty ||
        amount.text.trim().isEmpty) {
      return;
    }

    final value =
        double.tryParse(amount.text.trim()) ?? 0;

    if (widget.edit != null) {
      await SQLiteService.update(
        TransactionModel(
          id: widget.edit!.id,
          firebaseId: widget.edit!.firebaseId,
          title: title.text.trim(),
          amount: value,
          type: widget.edit!.type,
          category: widget.edit!.category,
          date: widget.edit!.date,

          // عند التعديل نرجعها غير متزامنة
          synced: 0,
        ),
      );
    } else {
      await SQLiteService.insert(
        TransactionModel(
          title: title.text.trim(),
          amount: value,
          type: "expense",
          category: "Food",
          date: DateTime.now().toString(),

          firebaseId: null,
          synced: 0,
        ),
      );
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.edit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEdit
              ? "Edit Transaction"
              : "Add Transaction",
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: title,
              decoration: const InputDecoration(
                labelText: "Title",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: amount,
              keyboardType:
              TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Amount",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveTransaction,
                child: Text(
                  isEdit ? "Update" : "Save",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
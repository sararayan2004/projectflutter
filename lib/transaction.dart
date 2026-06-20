class TransactionModel {
  int? id;
  String? firebaseId;

  String title;
  double amount;
  String type;
  String category;
  String date;

  int synced;

  TransactionModel({
    this.id,
    this.firebaseId,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.synced = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firebaseId': firebaseId,
      'title': title,
      'amount': amount,
      'type': type,
      'category': category,
      'date': date,
      'synced': synced,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'],
      firebaseId: map['firebaseId'],
      title: map['title'] ?? '',
      amount: (map['amount'] as num).toDouble(),
      type: map['type'] ?? '',
      category: map['category'] ?? '',
      date: map['date'] ?? '',
      synced: map['synced'] ?? 0,
    );
  }
}
class Expense {
  int? id;
  String title;
  double amount;
  String category;
  String date; // ISO-8601 formatında tutacağız (Örn: "2026-07-17")

  Expense({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  // 1. Çevirmen: Dart nesnesini veritabanının anlayacağı Map (sözlük) yapısına çevirir.
  // Veritabanına kayıt eklerken (INSERT) kullanacağız.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category,
      'date': date,
    };
  }

  // 2. Çevirmen: Veritabanından gelen Map yapısını Dart nesnesine (Expense) çevirir.
  // Veritabanından verileri okurken (SELECT) kullanacağız.
  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as int?,
      title: map['title'] as String,
      amount: map['amount'] as double,
      category: map['category'] as String,
      date: map['date'] as String,
    );
  }
}
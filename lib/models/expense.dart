const String currencyTry = 'TRY';
const String currencyUsd = 'USD';
const String currencyEur = 'EUR';

const List<String> supportedCurrencies = [
  currencyTry,
  currencyUsd,
  currencyEur,
];

String currencySymbol(String currency) {
  switch (currency) {
    case currencyUsd:
      return r'$';
    case currencyEur:
      return '€';
    case currencyTry:
    default:
      return '₺';
  }
}

String currencyLabel(String currency) {
  switch (currency) {
    case currencyUsd:
      return 'Dolar (USD)';
    case currencyEur:
      return 'Euro (EUR)';
    case currencyTry:
    default:
      return 'Türk Lirası (TRY)';
  }
}

class Expense {
  int? id;
  String title;
  double amount;
  String category;
  String currency;
  String date; // ISO-8601 formatında tutacağız (Örn: "2026-07-17")

  Expense({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    this.currency = currencyTry,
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
      'currency': currency,
      'date': date,
    };
  }

  // 2. Çevirmen: Veritabanından gelen Map yapısını Dart nesnesine (Expense) çevirir.
  // Veritabanından verileri okurken (SELECT) kullanacağız.
  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] as int?,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] as String,
      currency: (map['currency'] as String?) ?? currencyTry,
      date: map['date'] as String,
    );
  }
}

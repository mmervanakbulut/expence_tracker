// lib/screens/statistics_screen.dart
import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../services/storage_service.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  List<Expense> _allExpenses = [];
  bool _isLoading = true;

  Map<String, double> _currencyTotals = {
    currencyTry: 0,
    currencyUsd: 0,
    currencyEur: 0,
  };
  Map<String, Map<String, double>> _categoryTotalsByCurrency = {
    currencyTry: {},
    currencyUsd: {},
    currencyEur: {},
  };

  @override
  void initState() {
    super.initState();
    _loadAndCalculateStatistics();
  }

  Future<void> _loadAndCalculateStatistics() async {
    setState(() => _isLoading = true);

    final expenses = await StorageService.instance.getAllExpenses();

    final tempCurrencyTotals = <String, double>{
      currencyTry: 0,
      currencyUsd: 0,
      currencyEur: 0,
    };
    final tempCategoryTotalsByCurrency = <String, Map<String, double>>{
      currencyTry: {},
      currencyUsd: {},
      currencyEur: {},
    };

    for (final expense in expenses) {
      final code = supportedCurrencies.contains(expense.currency)
          ? expense.currency
          : currencyTry;

      tempCurrencyTotals[code] = tempCurrencyTotals[code]! + expense.amount;

      final categoryTotals = tempCategoryTotalsByCurrency[code]!;
      categoryTotals[expense.category] =
          (categoryTotals[expense.category] ?? 0) + expense.amount;
    }

    setState(() {
      _allExpenses = expenses;
      _currencyTotals = tempCurrencyTotals;
      _categoryTotalsByCurrency = tempCategoryTotalsByCurrency;
      _isLoading = false;
    });
  }

  Widget _buildCurrencyTotalCard(String currency) {
    final amount = _currencyTotals[currency] ?? 0;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade800,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            currencyLabel(currency),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            '${currencySymbol(currency)}${amount.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildCategoryCardsForCurrency(String currency) {
    final categoryTotals = _categoryTotalsByCurrency[currency] ?? {};
    if (categoryTotals.isEmpty) return [];

    final sortedCategories = categoryTotals.keys.toList()
      ..sort((a, b) => categoryTotals[b]!.compareTo(categoryTotals[a]!));
    final currencyTotal = _currencyTotals[currency] ?? 0;

    return [
      Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 8),
        child: Text(
          '${currencyLabel(currency)} Kategori Dagilimi',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Colors.blueGrey,
          ),
        ),
      ),
      ...sortedCategories.map((category) {
        final amount = categoryTotals[category]!;
        final percentage = currencyTotal > 0 ? amount / currencyTotal : 0.0;

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      category,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${currencySymbol(currency)}${amount.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 16, color: Colors.red),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: percentage,
                    minHeight: 10,
                    backgroundColor: Colors.grey.shade200,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '%${(percentage * 100).toStringAsFixed(1)}',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('İstatistikler')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _allExpenses.isEmpty
          ? const Center(child: Text('Hesaplanacak harcama bulunamadı.'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Toplam Harcamalar',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey,
                  ),
                ),
                const SizedBox(height: 10),
                ...supportedCurrencies
                    .where((currency) => (_currencyTotals[currency] ?? 0) > 0)
                    .map(_buildCurrencyTotalCard),
                ...supportedCurrencies.expand(
                  (currency) => _buildCategoryCardsForCurrency(currency),
                ),
              ],
            ),
    );
  }
}

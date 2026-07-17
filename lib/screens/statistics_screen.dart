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

  double _totalExpense = 0;
  Map<String, double> _categoryTotals = {};

  @override
  void initState() {
    super.initState();
    _loadAndCalculateStatistics();
  }

  Future<void> _loadAndCalculateStatistics() async {
    setState(() => _isLoading = true);
    
    final expenses = await StorageService.instance.getAllExpenses();
    
    double tempTotal = 0;
    Map<String, double> tempCategoryTotals = {};

    for (var expense in expenses) {
      tempTotal += expense.amount; // Genel toplamı hesapla
      
      // Kategori toplamlarını hesapla (Eğer kategori daha önce eklendiyse üstüne ekle, yoksa yeni oluştur)
      if (tempCategoryTotals.containsKey(expense.category)) {
        tempCategoryTotals[expense.category] = tempCategoryTotals[expense.category]! + expense.amount;
      } else {
        tempCategoryTotals[expense.category] = expense.amount;
      }
    }

    setState(() {
      _allExpenses = expenses;
      _totalExpense = tempTotal;
      _categoryTotals = tempCategoryTotals;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Kategorileri en çok harcama yapılandan en aza doğru sıralıyoruz
    final sortedCategories = _categoryTotals.keys.toList()
      ..sort((a, b) => _categoryTotals[b]!.compareTo(_categoryTotals[a]!));

    return Scaffold(
      appBar: AppBar(
        title: const Text('İstatistikler'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _allExpenses.isEmpty
              ? const Center(child: Text('Hesaplanacak harcama bulunamadı.'))
              : Column(
                  children: [
                    // ÜST KISIM: TOPLAM HARCAMA KARTI
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.all(16),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade800,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.shade400,
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          )
                        ],
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Genel Toplam Harcama',
                            style: TextStyle(color: Colors.white70, fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '₺${_totalExpense.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Kategori Dağılımı',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey),
                        ),
                      ),
                    ),

                    // ALT KISIM: KATEGORİ LİSTESİ VE İLERLEME ÇUBUKLARI
                    Expanded(
                      child: ListView.builder(
                        itemCount: sortedCategories.length,
                        itemBuilder: (context, index) {
                          final category = sortedCategories[index];
                          final amount = _categoryTotals[category]!;
                          
                          // Çubuğun ne kadar dolacağını belirleyen oran (0.0 ile 1.0 arası)
                          final percentage = _totalExpense > 0 ? (amount / _totalExpense) : 0.0;

                          return Card(
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        category,
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        '₺${amount.toStringAsFixed(2)}',
                                        style: const TextStyle(fontSize: 16, color: Colors.red),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  // Yüzdelik Oran Çubuğu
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
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
    );
  }
}
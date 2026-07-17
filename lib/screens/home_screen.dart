import 'package:expence_tracker/screens/statistics_screen.dart';
import 'package:flutter/material.dart';
import '../models/expense.dart';
import '../services/storage_service.dart';
import '../widgets/expense_card.dart';
import 'add_expense_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Veritabanından çekeceğimiz verileri tutacak liste
  // Bu liste ekrandaki tüm harcamaları tutar.
  List<Expense> _allExpenses = [];
  bool _isLoading = true;

  // Türkçe ay isimleri için basit bir çevirici
  final Map<int, String> _monthNames = {
    1: "Ocak", 2: "Şubat", 3: "Mart", 4: "Nisan",
    5: "Mayıs", 6: "Haziran", 7: "Temmuz", 8: "Ağustos",
    9: "Eylül", 10: "Ekim", 11: "Kasım", 12: "Aralık"
  };

  @override
  void initState() {
    super.initState();
    _loadExpenses(); // Sayfa açıldığında verileri yükle
    // Ekran açılır açılmaz kayıtlı harcamaları getirir.
  }

  // Veritabanından verileri okuyan fonksiyon
  // Sonucu state'e yazıp ekranı günceller.
  Future<void> _loadExpenses() async {
    setState(() => _isLoading = true);
    final expenses = await StorageService.instance.getAllExpenses();
    setState(() {
      _allExpenses = expenses;
      _isLoading = false;
    });
  }

  // Düz listeyi Yıl ve Ay'a göre gruplayan fonksiyon
  // Harcamaları yıl ve ay bazında ayırarak listeler.
  Map<int, Map<int, List<Expense>>> _groupExpenses() {
    // Sonuç yapısı: { 2026: { 7: [Harcama1, Harcama2], 6: [Harcama3] } }
    Map<int, Map<int, List<Expense>>> grouped = {};

    for (var expense in _allExpenses) {
      // Veritabanındaki '2026-07-17' stringini DateTime nesnesine çeviriyoruz
      DateTime date = DateTime.parse(expense.date);
      
      // Eğer o yıl Map'te yoksa, boş bir ay Map'i oluşturarak ekle
      grouped.putIfAbsent(date.year, () => {});
      
      // Eğer o yılın içinde bu ay yoksa, boş bir harcama listesi oluştur
      grouped[date.year]!.putIfAbsent(date.month, () => []);
      
      // Harcamayı ilgili yılın ilgili ay listesine ekle
      grouped[date.year]![date.month]!.add(expense);
    }
    
    return grouped;
  }

  // Bir listedeki harcamaların toplam tutarını hesaplayan yardımcı fonksiyon
  // Ay ya da yıl toplamını göstermek için kullanılır.
  double _calculateTotal(List<Expense> expenses) {
    double total = 0;
    for (var expense in expenses) {
      total += expense.amount;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    // Build anında verileri grupla
    // Her yeniden çizimde listeyi güncel veriye göre hazırlar.
    final groupedData = _groupExpenses();

    // Yılları büyükten küçüğe sıralamak için (Örn: 2026 en üstte)
    // Buradaki .. aynı liste üzerinde sıralama yapar ve listeyi geri verir. Veri tabanını değil sadece ekranda gösterilen listeyi sıralar.
    final sortedYears = groupedData.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Harcamalarım'),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () {
              // İstatistikler sayfasına geçiş
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const StatisticsScreen()),
              );
            },
          )
        ],
      ),
      // Veri yükleniyorsa dönen ikon göster, yoksa listeyi göster
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : sortedYears.isEmpty
              ? const Center(child: Text('Henüz hiç harcama eklenmedi.'))
              : ListView.builder(
                  itemCount: sortedYears.length,
                  itemBuilder: (context, yearIndex) {
                    final year = sortedYears[yearIndex];
                    final monthsMap = groupedData[year]!;
                    
                    // Ayları büyükten küçüğe sırala (Örn: Temmuz, Haziran...)
                    final sortedMonths = monthsMap.keys.toList()..sort((a, b) => b.compareTo(a));

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // YIL BAŞLIĞI
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(
                            year.toString(),
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue),
                          ),
                        ),
                        
                        // O YILIN AYLARI
                        // Buradaki ... listedeki ay widget'larını Column içine tek tek dağıtır.
                        ...sortedMonths.map((month) {
                          final monthExpenses = monthsMap[month]!;
                          final monthTotal = _calculateTotal(monthExpenses);
                          final monthName = _monthNames[month] ?? month.toString();

                          // ExpansionTile: Üzerine basınca açılan widget
                          return ExpansionTile(
                            title: Text(
                              monthName,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text("Toplam Harcama: ₺${monthTotal.toStringAsFixed(2)}"),
                            // Ayın içine girildiğinde gösterilecek günlük harcamalar
                            children: monthExpenses.map((expense) {
                              return ExpenseCard(expense: expense);
                            }).toList(),
                          );
                        }), // .toList() yerine ... (spread operatörü) kullanarak Column içine dağıttık
                        
                        const Divider(), // Yıllar arasına çizgi
                      ],
                    );
                  },
                ),
                
      // HARCAMA EKLE BUTONU (FAB)
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Yeni sayfaya git. Sayfa kapanırken true dönerse (veri eklendiyse) listeyi yenile
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddExpenseScreen()),
          );

          if (result == true) {
            _loadExpenses(); // Yeni veri eklendi, listeyi veritabanından tekrar çek
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
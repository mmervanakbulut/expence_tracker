// lib/screens/add_expense_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import '../services/storage_service.dart';
import '../utils/categories.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? expense;

  const AddExpenseScreen({super.key, this.expense});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  // Metin kutularından verileri okumak için kontrolcüler
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  // Varsayılan olarak listedeki ilk kategoriyi seçili yapıyoruz
  String _selectedCategory = expenseCategories.first;
  String _selectedCurrency = currencyTry;

  // Ekleme modunda bugünü, düzenleme modunda mevcut tarihi kullanır.
  late DateTime _selectedDate;

  bool get _isEditMode => widget.expense != null;

  @override
  void initState() {
    super.initState();

    if (_isEditMode) {
      final existingExpense = widget.expense!;
      _titleController.text = existingExpense.title;
      _amountController.text = existingExpense.amount.toStringAsFixed(2);
      _selectedCategory = existingExpense.category;
      _selectedCurrency = existingExpense.currency;
      _selectedDate = DateTime.parse(existingExpense.date);
    } else {
      _selectedDate = DateTime.now();
    }

    if (!supportedCurrencies.contains(_selectedCurrency)) {
      _selectedCurrency = currencyTry;
    }
  }

  // Kaydet butonuna basıldığında çalışacak fonksiyon
  void _saveExpense() async {
    // 1. Alanların boş olup olmadığını kontrol et (Validation)
    final title = _titleController.text.trim();
    final amountText = _amountController.text.trim();

    if (title.isEmpty || amountText.isEmpty) {
      // Hata mesajı göster
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen başlık ve tutar giriniz!')),
      );
      return;
    }

    // String olan tutarı ondalıklı sayıya (double) çevir.
    // Eğer kullanıcı geçersiz bir şey girdiyse tryParse null döner.
    final amount = double.tryParse(amountText);
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen geçerli bir tutar giriniz!')),
      );
      return;
    }

    // 2. Veritabanı için Expense modelini oluştur
    // Tarihi veritabanında standart bir metin olarak tutmak için (Örn: 2026-07-17) formatlıyoruz
    final formattedDateForDB = DateFormat('yyyy-MM-dd').format(_selectedDate);

    if (_isEditMode) {
      final updatedExpense = Expense(
        id: widget.expense!.id,
        title: title,
        amount: amount,
        category: _selectedCategory,
        currency: _selectedCurrency,
        date: formattedDateForDB,
      );
      await StorageService.instance.updateExpense(updatedExpense);
    } else {
      final newExpense = Expense(
        title: title,
        amount: amount,
        category: _selectedCategory,
        currency: _selectedCurrency,
        date: formattedDateForDB,
      );
      await StorageService.instance.insertExpense(newExpense);
    }

    // 4. İşlem bitince ana sayfaya dön (Navigator.pop)
    if (mounted) {
      Navigator.pop(
        context,
        true,
      ); // true döndürerek ana sayfaya "veri eklendi, listeni yenile" mesajı veriyoruz
    }
  }

  @override
  void dispose() {
    // Hafıza sızıntısını önlemek için sayfadan çıkıldığında kontrolcüleri siliyoruz
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Ekranda kullanıcıya göstereceğimiz şık tarih formatı (Örn: 17 Temmuz 2026)
    // Öğrencilere bu kısımda UI (Arayüz) ile DB (Veritabanı) formatlarının farklı olabileceğini anlatabilirsin.
    final displayDate = DateFormat('dd/MM/yyyy').format(_selectedDate);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Harcamayı Düzenle' : 'Yeni Harcama Ekle'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tarih Gösterimi (Otomatik)
            Text(
              'Tarih: $displayDate',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 16),

            // Başlık Girişi
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Harcama Başlığı (Örn: Öğle Yemeği)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Tutar Girişi
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number, // Klavyeyi sayısal açar
              decoration: const InputDecoration(
                labelText: 'Tutar',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              initialValue: _selectedCurrency,
              decoration: const InputDecoration(
                labelText: 'Para Birimi',
                border: OutlineInputBorder(),
              ),
              items: supportedCurrencies.map((currency) {
                return DropdownMenuItem<String>(
                  value: currency,
                  child: Text(currencyLabel(currency)),
                );
              }).toList(),
              onChanged: (String? newValue) {
                if (newValue == null) return;
                setState(() {
                  _selectedCurrency = newValue;
                });
              },
            ),
            const SizedBox(height: 16),

            // Kategori Seçimi (Dropdown)
            DropdownButtonFormField<String>(
              initialValue: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
              ),
              items: expenseCategories.map((String category) {
                return DropdownMenuItem<String>(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedCategory = newValue!;
                });
              },
            ),
            const Spacer(),

            // Kaydet Butonu
            ElevatedButton(
              onPressed: _saveExpense,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                _isEditMode ? 'GUNCELLE' : 'KAYDET',
                style: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

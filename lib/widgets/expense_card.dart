import 'package:flutter/material.dart';
import '../models/expense.dart';

class ExpenseCard extends StatelessWidget {
  final Expense expense;
  final VoidCallback onEdit;
  final VoidCallback onDelete; // Yeni eklediğimiz haberci

  const ExpenseCard({
    super.key,
    required this.expense,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    // Tarihi "YYYY-MM-DD" formatından alıp sadece günü göstermek isteyebiliriz,
    // ama basit tutmak için doğrudan veritabanındaki tarihi basıyoruz.
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade100,
          child: const Icon(Icons.receipt, color: Colors.blue),
        ),
        title: Text(
          expense.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text("${expense.category} • ${expense.date}"),
        trailing: Row(
          mainAxisSize: MainAxisSize
              .min, // Row'un sadece içindekiler kadar yer kaplamasını sağlar
          children: [
            Text(
              "${currencySymbol(expense.currency)}${expense.amount.toStringAsFixed(2)}",
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: Colors.blueGrey),
              onPressed: onEdit,
            ),
            // ÖĞRENCİLERİN EKLEYECEĞİ SİLME BUTONU
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.grey),
              onPressed: onDelete, // Birazdan tanımlayacağımız fonksiyon
            ),
          ],
        ),
      ),
    );
  }
}

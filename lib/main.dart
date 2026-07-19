import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';

void main() {
  // Veritabanı ve diğer native işlemlerin uygulamadan önce hazır olduğundan emin olur
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(const HarcamaTakipcisiApp());
}

class HarcamaTakipcisiApp extends StatelessWidget {
  const HarcamaTakipcisiApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MaterialApp'in başına const koymuyoruz, aksi takdirde alt widget'larda dinamik değişiklikler hata verebilir.
    return MaterialApp(
      title: 'Harcama Takibi', // Uygulamanın başlığı
      debugShowCheckedModeBanner: false, // Sağ üstteki "DEBUG" etiketini kaldırır
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey.shade100, // Arka plan rengini hafif gri yapıyoruz
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0, // AppBar'ın altındaki gölgeyi kaldırır (daha modern görünüm)
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white, // AppBar içindeki yazı ve ikonların rengi
        ),
      ),
      home: const SplashScreen(), // Uygulamanın başlayacağı ilk ekran
    );
  }
}
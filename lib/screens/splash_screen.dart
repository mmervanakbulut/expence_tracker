import 'package:flutter/material.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToHome(); // Sayfa yüklendiğinde sayacı başlat
  }

  Future<void> _navigateToHome() async {
    // 2 saniyelik bekleme süresi
    await Future.delayed(const Duration(seconds: 2));
    
    // Eğer o sırada kullanıcı uygulamayı kapatmadıysa (widget hala ekrandaysa) yönlendir
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.blue,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.account_balance_wallet, // Cüzdan ikonu
              size: 80,
              color: Colors.white,
            ),
            SizedBox(height: 20),
            Text(
              'Harcamalarını Takip Et',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 20),
            CircularProgressIndicator(
              color: Colors.white, // Yükleniyor animasyonu
            ),
          ],
        ),
      ),
    );
  }
}
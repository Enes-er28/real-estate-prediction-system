import 'package:flutter/material.dart';
import 'marka_sec.dart';
import 'araba_oneri_sayfasi.dart';
import 'ev_lokasyon_konum.dart';
import 'ev_oneri_sayfasi.dart';
import 'ev_istatik.dart'; // Sayfanın adını nasıl kaydettiysen ona göre ayarlarsın

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Tahmin ve Öneri Platformu',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
        colorScheme: const ColorScheme.light(
          primary: Colors.black,
          surface: Color(0xFFF8F9FA),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          centerTitle: true,
          titleTextStyle: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
        ),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          primary: Colors.cyanAccent,
          surface: Color(0xFF121212),
        ),
        scaffoldBackgroundColor: const Color(0xFF0F0C29),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          centerTitle: true,
          titleTextStyle: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.2),
        ),
      ),
      home: AnaSayfa(toggleTheme: _toggleTheme),
    );
  }
}

// ====================================
// 🌟 ÖZEL ANİMASYONLU GEÇİŞ (PORTAL TRANSITION)
// ====================================
Route _createAIPortalRoute(Widget page) {
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionDuration: const Duration(milliseconds: 700), // Akıcı ve teknolojik süre
    reverseTransitionDuration: const Duration(milliseconds: 500),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      // 1. Ölçeklendirme (Küçükten Büyüğe)
      var scaleTween = Tween<double>(begin: 0.85, end: 1.0).chain(
        CurveTween(curve: Curves.easeOutQuart),
      );

      // 2. Şeffaflık (Görünmezden Görünürlüğe)
      var fadeTween = Tween<double>(begin: 0.0, end: 1.0).chain(
        CurveTween(curve: Curves.easeIn),
      );

      return FadeTransition(
        opacity: animation.drive(fadeTween),
        child: ScaleTransition(
          scale: animation.drive(scaleTween),
          child: child,
        ),
      );
    },
  );
}

// ====================================
// PREMİUM BUTON TASARIMI
// ====================================
class FeatureButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final bool isDarkMode;

  const FeatureButton({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 160,
          margin: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: isDarkMode ? Colors.white.withOpacity(0.05) : Colors.white,
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: isDarkMode ? Colors.cyanAccent.withOpacity(0.3) : Colors.grey.shade300,
              width: 1.5,
            ),
            boxShadow: isDarkMode
                ? [BoxShadow(color: Colors.cyanAccent.withOpacity(0.1), blurRadius: 15, spreadRadius: 2)]
                : [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDarkMode ? Colors.cyanAccent.withOpacity(0.1) : Colors.black.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 36, color: isDarkMode ? Colors.cyanAccent : Colors.black87),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ====================================
// 📱 ANA SAYFA
// ====================================
class AnaSayfa extends StatefulWidget {
  final VoidCallback toggleTheme;
  const AnaSayfa({super.key, required this.toggleTheme});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('AI Platform'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: isDarkMode ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              onPressed: widget.toggleTheme,
              icon: Icon(
                isDarkMode ? Icons.light_mode : Icons.dark_mode,
                color: isDarkMode ? Colors.amberAccent : Colors.black87,
              ),
              tooltip: 'Tema Değiştir',
            ),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: isDarkMode
              ? const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF14142B), Color(0xFF24243E), Color(0xFF0F0C29)],
          )
              : const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF3F4F6), Colors.white],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Row(
                  children: [
                    Icon(Icons.auto_awesome, color: isDarkMode ? Colors.cyanAccent : Colors.black, size: 32),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Yapay Zeka Motoru',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: isDarkMode ? Colors.white : Colors.black87,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Araç veya Gayrimenkul değerini saniyeler içinde analiz et.',
                  style: TextStyle(fontSize: 16, color: isDarkMode ? Colors.white70 : Colors.black54),
                ),
                const SizedBox(height: 40),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    FeatureButton(
                      title: 'Araç Tahmini',
                      icon: Icons.directions_car_filled,
                      isDarkMode: isDarkMode,
                      onTap: () => Navigator.push(context, _createAIPortalRoute(MarkaSecSayfasi())),
                    ),
                    FeatureButton(
                      title: 'Araba Önerisi',
                      icon: Icons.car_rental,
                      isDarkMode: isDarkMode,
                      onTap: () => Navigator.push(context, _createAIPortalRoute(const ArabaOneriSayfasi())),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // 💡 EV TAHMİNİ: Buradaki Navigasyon artık Özel Animasyonlu!
                    FeatureButton(
                      title: 'Ev Tahmini',
                      icon: Icons.home,
                      isDarkMode: isDarkMode,
                      onTap: () => Navigator.push(
                          context,
                          _createAIPortalRoute(const EvLokasyonKonumSayfasi()) // Animasyonlu geçiş
                      ),
                    ),
                    FeatureButton(
                      title: 'Ev Önerisi',
                      icon: Icons.location_city,
                      isDarkMode: isDarkMode,
                      onTap: () => Navigator.push(
                          context,
                          _createAIPortalRoute(const EvOneriSayfasi()) // 💡 Özel animasyonla yeni sayfaya geçiş
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDarkMode ? Colors.cyanAccent : Colors.black,
                      foregroundColor: isDarkMode ? Colors.black : Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      elevation: isDarkMode ? 10 : 5,
                      shadowColor: isDarkMode ? Colors.cyanAccent.withOpacity(0.5) : Colors.black26,
                    ),
                    onPressed: () {
                      // 💡 İŞTE BURASI: Butona tıklandığında istatistik sayfasına yönlendiriyor
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const EvIstatistikSayfasi()),
                      );
                    },
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.explore),
                        SizedBox(width: 10),
                        Text("Tüm Özellikleri Keşfet", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

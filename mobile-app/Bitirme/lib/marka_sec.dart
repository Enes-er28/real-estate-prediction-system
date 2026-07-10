import 'package:flutter/material.dart';
import 'model_sec.dart';

class MarkaSecSayfasi extends StatelessWidget {
  MarkaSecSayfasi({super.key});

  // Not: Bu dosyaların 'assets/images/' klasöründe bulunması gerekir.
  final List<String> markaDosyalari = [
    "audi.png",
    "bmw.png",
    "chevrolet.png",
    "Dacia.png",
    "fiat.png"
  ];

  @override
  Widget build(BuildContext context) {
    // 🌑 Gece Modu Kontrolü
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // Renk Tanımlamaları
    final Color scaffoldBgColor = isDarkMode ? const Color(0xFF121212) : const Color(0xFFF5F5F5);
    final Color cardColor = isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
    final Color borderColor = isDarkMode ? Colors.grey.shade800 : Colors.grey.shade300;
    final Color textColor = isDarkMode ? Colors.white : Colors.black87;

    return Scaffold(
      // Arka plan rengini moda göre ayarla
      backgroundColor: scaffoldBgColor,
      appBar: AppBar(title: const Text('Marka Seç')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 1.1 // Kartların oranı
        ),
        itemCount: markaDosyalari.length,
        itemBuilder: (context, index) {
          String fileName = markaDosyalari[index];

          // Marka adını gösterim için formatla (Örn: CHERY)
          String markaAdi =
          fileName.split('.').first.replaceAll('_', ' ').toUpperCase();

          // Gönderilecek Marka anahtarını belirle (Örn: "chery")
          String secilenMarkaKey =
          fileName.split('.').first.replaceAll('_', '').toLowerCase();

          return GestureDetector(
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          ModelSecSayfasi(marka: secilenMarkaKey)));
            },
            child: Card(
              elevation: 4,
              color: cardColor, // Dinamik Kart Rengi
              surfaceTintColor: cardColor, // Tint rengini sabitle
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: borderColor, // Dinamik Çerçeve Rengi
                  width: 2.0,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Image.asset(
                        "assets/images/$fileName",
                        fit: BoxFit.contain,
                        // Resim yüklenemezse gösterilecek ikon rengi de dinamik
                        errorBuilder: (context, error, stackTrace) =>
                            Center(
                                child: Icon(Icons.directions_car,
                                    size: 50, color: isDarkMode ? Colors.white54 : Colors.grey)),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Text(
                      markaAdi,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: textColor, // Dinamik Yazı Rengi
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
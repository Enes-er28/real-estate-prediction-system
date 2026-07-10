import 'package:flutter/material.dart';
import 'tahmin.dart'; // TahminSayfasi'nın olduğu dosya

class DiyagramSayfasi extends StatefulWidget {
  final String kimden;
  final String marka;
  final String seri;
  final String model;
  final int yil;
  final String renk;
  final int km;

  const DiyagramSayfasi({
    super.key,
    required this.kimden,
    required this.marka,
    required this.seri,
    required this.model,
    required this.yil,
    required this.renk,
    required this.km,
  });

  @override
  State<DiyagramSayfasi> createState() => _DiyagramSayfasiState();
}

class _DiyagramSayfasiState extends State<DiyagramSayfasi> {
  // 15 Parça için durum indeksleri (0: Orijinal, 1: Boyalı, 2: Değişen, 3: Hasarlı)
  final List<int> _indexler = List.filled(15, 0);

  // Durum etiketleri
  final List<String> _durumlar = ["Orijinal", "Boyalı", "Değişen", "Hasarlı"];

  // Durum renkleri (UI göstergesi için)
  final List<Color> _durumRenkleri = [
    Colors.grey, // Orijinal (Koyu Yeşil)
    Colors.white, // Boyalı (Koyu Sarı)
    Colors.amber.shade600, // Değişen (Koyu Turuncu)
    Colors.red.shade700 // Hasarlı (Koyu Kırmızı)
  ];

  // Parça Resim Yolları
  final Map<String, List<String>> _resimler = {
    "on_tampon": ["assets/images/on_tampon_v.png", "assets/images/on_tampon_o.png", "assets/images/on_tampon_b.png", "assets/images/on_tampon_d.png"],
    "on_kaput": ["assets/images/on_kaput_v.png", "assets/images/on_kaput_o.png", "assets/images/on_kaput_b.png", "assets/images/on_kaput_d.png"],
    "on_cam": ["assets/images/on_cam.png", "assets/images/on_cam.png", "assets/images/on_cam.png", "assets/images/on_cam.png"],
    "tavan": ["assets/images/tavan_v.png", "assets/images/tavan_o.png", "assets/images/tavan_b.png", "assets/images/tavan_d.png"],
    "arka_cam": ["assets/images/arka_cam.png", "assets/images/arka_cam.png", "assets/images/arka_cam.png", "assets/images/arka_cam.png"],
    "bagaj": ["assets/images/bagaj_v.png", "assets/images/bagaj_o.png", "assets/images/bagaj_b.png", "assets/images/bagaj_d.png"],
    "arka_tampon": ["assets/images/arka_tampon_v.png", "assets/images/arka_tampon_o.png", "assets/images/arka_tampon_b.png", "assets/images/arka_tampon_d.png"],
    "sag_on": ["assets/images/sag_on_v.png", "assets/images/sag_on_o.png", "assets/images/sag_on_b.png", "assets/images/sag_on_d.png"],
    "sag_arka": ["assets/images/sag_arka_v.png", "assets/images/sag_arka_o.png", "assets/images/sag_arka_b.png", "assets/images/sag_arka_d.png"],
    "sag_arka_camurluk": ["assets/images/sag_arka_camurluk_v.png", "assets/images/sag_arka_camurluk_o.png", "assets/images/sag_arka_camurluk_b.png", "assets/images/sag_arka_camurluk_d.png"],
    "sag_on_camurluk": ["assets/images/sag_on_camurluk_v.png", "assets/images/sag_on_camurluk_o.png", "assets/images/sag_on_camurluk_b.png", "assets/images/sag_on_camurluk_d.png"],
    "sol_on_camurluk": ["assets/images/sol_on_camurluk_v.png", "assets/images/sol_on_camurluk_o.png", "assets/images/sol_on_camurluk_b.png", "assets/images/sol_on_camurluk_d.png"],
    "sol_arka_camurluk": ["assets/images/sol_arka_camurluk_v.png", "assets/images/sol_arka_camurluk_o.png", "assets/images/sol_arka_camurluk_b.png", "assets/images/sol_arka_camurluk_d.png"],
    "sol_arka": ["assets/images/sol_arka_v.png", "assets/images/sol_arka_o.png", "assets/images/sol_arka_b.png", "assets/images/sol_arka_d.png"],
    "sol_on": ["assets/images/sol_on_v.png", "assets/images/sol_on_o.png", "assets/images/sol_on_b.png", "assets/images/sol_on_d.png"],
  };

  void _degistir(int index) {
    setState(() {
      _indexler[index] = (_indexler[index] + 1) % 4;
    });
  }

  // Koordinatlara göre parçayı yerleştiren widget
  Widget _bolge(int index, String anahtar, double left, double top, double w, double h) {
    int currentStatus = _indexler[index];
    Color borderColor = _durumRenkleri[currentStatus];

    return Positioned(
      left: left,
      top: top,
      width: w,
      height: h,
      child: GestureDetector(
        onTap: () => _degistir(index),
        child: Container(

          child: Image.asset(
            (_resimler[anahtar] != null && _resimler[anahtar]!.length > currentStatus)
                ? _resimler[anahtar]![currentStatus]
                : "assets/images/on_tampon_v.png", // Hata önleyici placeholder
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Container(
              color: Colors.grey.withOpacity(0.3),
              child: Center(
                  child: Text(
                      anahtar,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 8, color: Colors.red)
                  )
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Renk Açıklamaları (Legend) - Gece Modu Uyumlu
  Widget _buildLegend(bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDarkMode ? Colors.grey[800]! : Colors.grey[300]!),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_durumlar.length, (index) {
          return Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _durumRenkleri[index],
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                _durumlar[index],
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white70 : Colors.black87
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 🌑 Gece Modu Kontrolü
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // Referans boyut (Resimlerin tam oturduğu tuval boyutu)
    const double referenceWidth = 360.0;
    const double referenceHeight = 600.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Hasar Durumu"),
        // AppBar renkleri gece moduna göre
        backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        foregroundColor: isDarkMode ? Colors.white : Colors.black,
        elevation: 0,
      ),
      // Scaffold arka planı
      backgroundColor: isDarkMode ? const Color(0xFF121212) : Colors.white,
      body: Column(
        children: [
          // 1. Bilgi Alanı (Legend)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: _buildLegend(isDarkMode),
          ),

          // 2. Diyagram Alanı (Ortalanmış ve Ölçeklenmiş)
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.contain, // Ekran boyutuna göre orantılı küçültür
                child: SizedBox(
                  width: referenceWidth,
                  height: referenceHeight,
                  child: Stack(
                    children: [
                      // Parçalar (Verilen koordinatlar)
                      _bolge(0, "on_tampon", 114, 5, 135, 90),
                      _bolge(1, "on_kaput", 35, 95, 290, 70),
                      _bolge(2, "on_cam", 120, 149, 120, 100),
                      _bolge(3, "tavan", 135, 227, 90, 100),
                      _bolge(9, "sag_arka_camurluk", 120, 317, 300, 100),
                      _bolge(4, "arka_cam", 127, 310, 105, 80),
                      _bolge(6, "arka_tampon", 112, 360, 141, 190),
                      _bolge(7, "sag_on", 210, 193, 100, 95),
                      _bolge(8, "sag_arka", 209, 265, 100, 85),
                      _bolge(10, "sag_on_camurluk", 220, 100, 100, 100),
                      _bolge(11, "sol_on_camurluk", 40, 100, 100, 100),
                      _bolge(12, "sol_arka_camurluk", 40, 317, 100, 103),
                      _bolge(13, "sol_arka", 62, 268, 75, 80),
                      _bolge(14, "sol_on", 65, 192, 65, 87),
                      _bolge(5, "bagaj", 125, 350, 110, 90),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 3. Hesapla Butonu
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  // Gece modunda beyaz buton, gündüz modunda siyah buton
                  backgroundColor: isDarkMode ? Colors.white : Colors.black,
                  foregroundColor: isDarkMode ? Colors.black : Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => TahminSayfasi(
                        marka: widget.marka,
                        seri: widget.seri,
                        model: widget.model,
                        yil: widget.yil,
                        renk: widget.renk,
                        km: widget.km,
                        parcalar: _indexler,
                      ),
                    ),
                  );
                },
                child: const Text(
                  "Fiyat Tahminini Hesapla",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
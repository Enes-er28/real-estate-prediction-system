import 'package:flutter/material.dart';
import 'ev_temel_yapi_bilgileri.dart';
import 'ev_tahmin.dart';

class EvOzetSayfasi extends StatelessWidget {
  const EvOzetSayfasi({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 🌟 PREMIUM TASARIM: Koyu Gradient Arka Plan
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF14142B), Color(0xFF24243E), Color(0xFF0F0C29)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Üst Header
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.white70),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Column(
                        children: [
                          Text(
                            "Veri Özeti",
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                          ),
                          SizedBox(height: 4),
                          Text(
                            "Analiz Öncesi Son Kontrol",
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.cyanAccent, fontSize: 12, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 48), // Ortalama dengesi için
                  ],
                ),
              ),

              // Dinamik İçerik Alanı (Kartlar)
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  children: [
                    _buildBilgiKarti(
                      '📍 Lokasyon Bilgileri', Icons.map_outlined,
                      [
                        _row('İl / İlçe', '${EvVeriDeposu.secilenIl} / ${EvVeriDeposu.secilenIlce}'),
                        _row('Mahalle', EvVeriDeposu.secilenMahalle ?? ''),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildBilgiKarti(
                      '🏠 Temel Yapı', Icons.home_work_outlined,
                      [
                        _row('Brüt / Net', '${EvVeriDeposu.brutM2.toInt()} m² / ${EvVeriDeposu.netM2.toInt()} m²'),
                        _row('Oda / Salon', '${EvVeriDeposu.odaSayisi.toInt()} / ${EvVeriDeposu.salonSayisi.toInt()}'),
                        _row('Bina Yaşı', '${EvVeriDeposu.binaYasiNum.toInt()} Yaşında'),
                        _row('Kat Bilgisi', '${EvVeriDeposu.bulunduguKatNum.toInt()}. Kat (Top: ${EvVeriDeposu.toplamKatNum.toInt()})'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildBilgiKarti(
                      '🌳 Çevre ve Mesafeler', Icons.directions_walk,
                      [
                        _row('Metro / Durak', '${EvVeriDeposu.metroM.toInt()}m / ${EvVeriDeposu.durakM.toInt()}m'),
                        _row('Hastane', '${EvVeriDeposu.hastaneM.toInt()}m'),
                        _row('Eğitim (Okul/Üni)', '${EvVeriDeposu.okulM.toInt()}m / ${EvVeriDeposu.universiteM.toInt()}m'),
                        _row('AVM / Market', '${EvVeriDeposu.avmM.toInt()}m'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildBilgiKarti(
                      '💎 Donanım ve Lüks', Icons.diamond_outlined,
                      [
                        _row('Lüks Skoru', '${EvVeriDeposu.luksSkoru.toInt()} Puan', isBold: true, color: Colors.cyanAccent),
                        _row('Otopark', EvVeriDeposu.kapaliOtopark == 1 ? "Kapalı" : (EvVeriDeposu.acikOtopark == 1 ? "Açık" : "Yok")),
                        _row('Havuz / Asansör', '${EvVeriDeposu.yuzmeHavuzu == 1 ? "Var" : "Yok"} / ${EvVeriDeposu.asansor == 1 ? "Var" : "Yok"}'),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),

              // ALT BUTONLAR (Premium Tasarım)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F0C29).withOpacity(0.8),
                  border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, -10))],
                ),
                child: Row(
                  children: [
                    // Geri / Düzenle Butonu
                    Expanded(
                      flex: 2,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          side: BorderSide(color: Colors.cyanAccent.withOpacity(0.5), width: 1.5),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: Text('Düzenle', style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.9))),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Analizi Başlat Butonu
                    Expanded(
                      flex: 3,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.cyanAccent,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          elevation: 10,
                          shadowColor: Colors.cyanAccent.withOpacity(0.5),
                        ),
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const EvTahminSayfasi()));
                        },
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.auto_awesome, size: 20),
                            SizedBox(width: 8),
                            Text('Analizi Başlat', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  // 🌟 CAM EFEKTLİ (GLASSMORPHISM) BİLGİ KARTLARI
  Widget _buildBilgiKarti(String baslik, IconData icon, List<Widget> satirlar) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.cyanAccent, size: 24),
              const SizedBox(width: 12),
              Text(baslik, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: Colors.white)),
            ],
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 12),
          ...satirlar,
        ],
      ),
    );
  }

  // 🌟 SATIR TASARIMI
  Widget _row(String l, String v, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
              l,
              style: TextStyle(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.w400,
                  color: isBold ? Colors.white : Colors.white.withOpacity(0.6),
                  fontSize: 15
              )
          ),
          Flexible(
              child: Text(
                  v,
                  style: TextStyle(
                      fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
                      color: color ?? Colors.white,
                      fontSize: 15
                  ),
                  textAlign: TextAlign.right
              )
          ),
        ],
      ),
    );
  }
}
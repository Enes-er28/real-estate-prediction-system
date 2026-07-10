import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'ev_harita.dart'; // 💡 Kendi harita sayfanı import ettik!
import 'ev_temel_yapi_bilgileri.dart'; // 💡 EvVeriDeposu'na ulaşmak için ekledik!

class EvDetaySayfasi extends StatelessWidget {
  final Map<String, dynamic> evVerisi;
  const EvDetaySayfasi({Key? key, required this.evVerisi}) : super(key: key);

  // Fiyat Formatlayıcı
  String _formatFiyat(dynamic v) => NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 0).format(double.tryParse(v.toString()) ?? 0);

  // 1/0 değerlerini Var/Yok'a çeviren yardımcı fonksiyon
  String _varYok(dynamic v) => (v == 1.0 || v == 1 || v == '1' || v == true) ? "Var" : "Yok";

  // Null veya sıfır olan verileri gizleyen yardımcı
  String _degerYaz(dynamic v, String ek) {
    if (v == null || v.toString() == 'null' || v.toString() == '0.0' || v.toString() == '0') return "Bilinmiyor";
    return "${v.toString().replaceAll('.0', '')} $ek";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0C29),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // 🌟 ÜST GÖRSEL KISMI
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            backgroundColor: const Color(0xFF14142B),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.indigo.shade900, Colors.cyan.shade900],
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Icon(Icons.home_work_outlined, size: 100, color: Colors.white.withOpacity(0.5)),
                ),
              ),
            ),
          ),

          // 🌟 İÇERİK KISMI
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // BAŞLIK VE FİYAT
                  Text("${evVerisi['Ilce'] ?? ''} / ${evVerisi['Mahalle'] ?? ''}", style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.cyanAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                    child: Text(_formatFiyat(evVerisi['gercek_fiyat'] ?? evVerisi['Fiyat']), style: const TextStyle(color: Colors.cyanAccent, fontSize: 24, fontWeight: FontWeight.w900)),
                  ),

                  const SizedBox(height: 30),

                  // 💡 KATEGORİ 1: TEMEL BİLGİLER
                  _kategoriBasligi(Icons.apartment, "Temel Bilgiler"),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(15)),
                    child: Column(
                      children: [
                        _bilgiSatiri("Brüt / Net m²", "${_degerYaz(evVerisi['Brut_m2'], '')} / ${_degerYaz(evVerisi['Net_m2'], 'm²')}"),
                        _bilgiSatiri("Oda Sayısı", "${evVerisi['Oda_Sayisi'] ?? 0}+${evVerisi['Salon_Sayisi'] ?? 0}"),
                        _bilgiSatiri("Bina Yaşı", _degerYaz(evVerisi['Bina_Yasi_Num'], "Yıl")),
                        _bilgiSatiri("Bulunduğu Kat", "${_degerYaz(evVerisi['Bulundugu_Kat_Num'], '. Kat')} / ${_degerYaz(evVerisi['Toplam_Kat_Num'], 'Katlı')}"),
                        _bilgiSatiri("Isınma Tipi", evVerisi['Isinma_Tipi']?.toString() ?? "Bilinmiyor"),
                        _bilgiSatiri("Krediye Uygun mu?", evVerisi['Krediye_Uygunluk'] == 1.0 ? "Evet, Uygun" : "Hayır"),
                        _bilgiSatiri("Banyo Sayısı", _degerYaz(evVerisi['Banyo_Sayisi'], "Adet")),
                        _bilgiSatiri("Aidat", _degerYaz(evVerisi['Aidat'], "₺")),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // 💡 KATEGORİ 2: DONANIM VE ÖZELLİKLER
                  _kategoriBasligi(Icons.weekend, "Donanım & Özellikler"),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(15)),
                    child: Column(
                      children: [
                        _bilgiSatiri("Asansör", _varYok(evVerisi['Asansor'])),
                        _bilgiSatiri("Yüzme Havuzu", _varYok(evVerisi['Yuzme_Havuzu'])),
                        _bilgiSatiri("Otopark", _varYok(evVerisi['Kapali_Otopark'] ?? evVerisi['Otopark'])),
                        _bilgiSatiri("7/24 Güvenlik", _varYok(evVerisi['Guvenlik_24_Saat'])),
                        _bilgiSatiri("Balkon / Teras", _varYok(evVerisi['Balkon_Teras'])),
                        _bilgiSatiri("Ebeveyn Banyosu", _varYok(evVerisi['Ebeveyn_Banyosu'])),
                        _bilgiSatiri("Akıllı Ev Sistemi", _varYok(evVerisi['Akilli_Ev'])),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // 💡 KATEGORİ 3: LOKASYON VE ULAŞIM
                  _kategoriBasligi(Icons.directions_transit, "Çevre & Ulaşım"),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(15)),
                    child: Column(
                      children: [
                        _bilgiSatiri("Metro / Tramvay", _degerYaz(evVerisi['Metro_m'], "metre")),
                        _bilgiSatiri("Otobüs Durağı", _degerYaz(evVerisi['Durak_m'], "metre")),
                        _bilgiSatiri("En Yakın AVM", _degerYaz(evVerisi['AVM_m'], "metre")),
                        _bilgiSatiri("En Yakın Hastane", _degerYaz(evVerisi['Hastane_m'], "metre")),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // 💡 KUSURSUZ HARİTA BUTONU ENTEGRASYONU
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          elevation: 10,
                          shadowColor: Colors.redAccent.withOpacity(0.5)
                      ),
                      icon: const Icon(Icons.map_outlined, color: Colors.white, size: 28),
                      label: const Text("BÖLGE EMSALLERİNİ HARİTADA GÖR", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 1)),
                      onPressed: () {
                        EvVeriDeposu.secilenIl = evVerisi['Il']?.toString() ?? '';
                        EvVeriDeposu.secilenIlce = evVerisi['Ilce']?.toString() ?? '';
                        EvVeriDeposu.secilenMahalle = evVerisi['Mahalle']?.toString() ?? '';

                        // YENİ: Seçili evin konumunu ve fiyatını depoya atıyoruz
                        EvVeriDeposu.secilenEvLat = double.tryParse(evVerisi['Enlem']?.toString() ?? '0') ?? 0.0;
                        EvVeriDeposu.secilenEvLng = double.tryParse(evVerisi['Boylam']?.toString() ?? '0') ?? 0.0;
                        EvVeriDeposu.secilenEvFiyat = evVerisi['gercek_fiyat'] ?? evVerisi['Fiyat'];

                        EvVeriDeposu.brutM2 = double.tryParse(evVerisi['Brut_m2']?.toString() ?? '0') ?? 0.0;
                        EvVeriDeposu.binaYasiNum = double.tryParse(evVerisi['Bina_Yasi_Num']?.toString() ?? '0') ?? 0.0;
                        // Eski yazdığımız kodlar...
                        EvVeriDeposu.secilenEvLat = double.tryParse(evVerisi['Enlem']?.toString() ?? '0') ?? 0.0;
                        EvVeriDeposu.secilenEvLng = double.tryParse(evVerisi['Boylam']?.toString() ?? '0') ?? 0.0;
                        EvVeriDeposu.secilenEvFiyat = evVerisi['gercek_fiyat'] ?? evVerisi['Fiyat'];

// 💡 YENİ EKLENEN SATIR (Haritada detay ekranını açabilmek için tüm veriyi depoluyoruz)
                        EvVeriDeposu.secilenEvTumVerisi = evVerisi;

                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const EvHaritaSayfasi()),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _kategoriBasligi(IconData ikon, String baslik) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(ikon, color: Colors.cyanAccent, size: 22),
          const SizedBox(width: 10),
          Text(baslik, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _bilgiSatiri(String baslik, String deger) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(baslik, style: const TextStyle(color: Colors.white54, fontSize: 15))),
          Text(deger, textAlign: TextAlign.right, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
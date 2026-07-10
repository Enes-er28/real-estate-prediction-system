import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:math';
import 'ev_lokasyon_konum.dart'; // CSV Yükleme Servisi
import 'ev_detay_sayfasi.dart'; // Evin detaylarını ve haritayı açacak sayfa

class EvOneriSonucSayfasi extends StatefulWidget {
  final Map<String, dynamic> kullaniciKriterleri;

  const EvOneriSonucSayfasi({Key? key, required this.kullaniciKriterleri}) : super(key: key);

  @override
  State<EvOneriSonucSayfasi> createState() => _EvOneriSonucSayfasiState();
}

class _EvOneriSonucSayfasiState extends State<EvOneriSonucSayfasi> {
  bool _yukleniyor = true;
  List<Map<String, dynamic>> _filtrelenmisEvler = [];
  final VeriServisi _veriServisi = VeriServisi();

  @override
  void initState() {
    super.initState();
    _yapayZekaAnaliziniBaslat();
  }

  Future<void> _yapayZekaAnaliziniBaslat() async {
    await _veriServisi.csvYukle();
    List<Map<String, dynamic>> tumEvler = _veriServisi.tumVeriyiGetir();
    var kriter = widget.kullaniciKriterleri;

    // ==========================================
    // 💡 YAPAY ZEKA İÇİN BÖLGESEL FİYAT HAFIZASI
    // AI artık her mahallenin gerçek m2 fiyatını CSV'den öğreniyor!
    // ==========================================
    Map<String, List<double>> mahalleFiyatHavuzu = {};
    for (var e in tumEvler) {
      String mahalleKey = "${e['Ilce']}_${e['Mahalle']}";
      double f = double.tryParse(e['Fiyat'].toString()) ?? 0;
      double m = double.tryParse(e['Brut_m2'].toString()) ?? 0;

      // Hatalı/Çöp verileri ortalamaya katmıyoruz
      if (f > 100000 && m > 10) {
        mahalleFiyatHavuzu.putIfAbsent(mahalleKey, () => []).add(f / m);
      }
    }

    Map<String, double> mahalleOrtalamaM2 = {};
    mahalleFiyatHavuzu.forEach((key, fiyatListesi) {
      // O mahallenin ortalama metrekare fiyatı
      mahalleOrtalamaM2[key] = fiyatListesi.reduce((a, b) => a + b) / fiyatListesi.length;
    });

    List<Map<String, dynamic>> sonuclar = [];

    for (var ev in tumEvler) {
      double fiyat = double.tryParse(ev['Fiyat'].toString()) ?? 0;
      double odaSayisi = double.tryParse(ev['Oda_Sayisi'].toString()) ?? 0;
      String profil = kriter['profil'] ?? '';

      // 1. KATI FİLTRELER
      if (fiyat < kriter['minButce'] || fiyat > kriter['maxButce']) continue;
      if (kriter['il'] != null && ev['Il'] != kriter['il']) continue;
      if (kriter['lokasyonTercihi'] == 'Nokta Atışı') {
        if (kriter['ilce'] != null && ev['Ilce'] != kriter['ilce']) continue;
      }
      if (kriter['kredi'] == true && ev['Krediye_Uygunluk'] == 0.0) continue;

      if (profil == 'Tek / Öğrenci' && odaSayisi >= 2) continue;
      if (profil == 'Aile Yuvası' && odaSayisi < 2) continue;

      // 2. YAPAY ZEKA XAI ANALİZİ
      double uyumSkoru = 60.0;
      List<String> artilar = [];
      List<String> eksiler = [];

      if (profil == 'Aile Yuvası' && odaSayisi >= 2) {
        artilar.add("Genişlik olarak aile yaşamınıza uygun (${odaSayisi.toInt()} oda).");
      } else if (profil == 'Tek / Öğrenci' && odaSayisi <= 2) {
        artilar.add("Öğrenci/Tekil yaşamı için ideal ve masrafsız (${odaSayisi.toInt()} oda).");
      }

      if (fiyat <= kriter['maxButce'] * 0.85) {
        artilar.add("Bütçenizin oldukça altında, ekonomik bir tercih.");
      } else if (fiyat > kriter['maxButce'] * 0.95) {
        eksiler.add("Bütçenizin üst sınırına çok yakın, sizi zorlayabilir.");
      } else {
        artilar.add("Bütçe aralığınıza uygun.");
      }

      double metroM = double.tryParse(ev['Metro_m'].toString()) ?? 5000;
      if (kriter['ulasimVsDoga'] == 0) {
        if (metroM < 800) { uyumSkoru += 15; artilar.add("Metroya/Durağa çok yakın (${metroM.toInt()} m)."); }
        else { uyumSkoru -= 10; eksiler.add("Toplu taşımaya biraz uzak (${metroM.toInt()} m)."); }
      } else if (kriter['ulasimVsDoga'] == 1) {
        if (metroM > 2000) { uyumSkoru += 15; artilar.add("İstediğiniz gibi şehrin gürültüsünden uzak."); }
        else { uyumSkoru -= 5; eksiler.add("Merkezi konumda, sakinlik isteğinize ters."); }
      }

      double binaYasi = double.tryParse(ev['Bina_Yasi_Num'].toString()) ?? 10;
      if (kriter['yeniVsFirsat'] == 0) {
        if (binaYasi <= 3) { uyumSkoru += 15; artilar.add("Sıfır/Yeni bina isteğinizle eşleşiyor (${binaYasi.toInt()} yaşında)."); }
        else { uyumSkoru -= 10; eksiler.add("Bina beklentinizden biraz daha eski (${binaYasi.toInt()} yaşında)."); }
      }

      List<String> istenenler = kriter['donanimlar'] != null ? List<String>.from(kriter['donanimlar']) : [];
      int eslesenDonanim = 0;

      if (istenenler.contains('Asansör')) {
        if (ev['Asansor'] == 1.0) { eslesenDonanim++; } else { eksiler.add("Binada asansör bulunmuyor."); uyumSkoru -= 5; }
      }
      if (istenenler.contains('Yüzme Havuzu')) {
        if (ev['Yuzme_Havuzu'] == 1.0) { eslesenDonanim++; } else { eksiler.add("Beklentinizin aksine havuz mevcut değil."); uyumSkoru -= 5; }
      }
      if (istenenler.contains('Kapalı Otopark')) {
        if (ev['Kapali_Otopark'] == 1.0) { eslesenDonanim++; } else { eksiler.add("Kapalı otoparkı bulunmuyor."); uyumSkoru -= 5; }
      }

      if (istenenler.isNotEmpty && eslesenDonanim > 0) {
        uyumSkoru += (eslesenDonanim / istenenler.length) * 15;
        artilar.add("İstediğiniz $eslesenDonanim temel donanım bu evde mevcut.");
      }

      // 💡 3. GERÇEKÇİ AI FİYAT TAHMİNİ (Artık bölgesel hafızayı kullanıyor!)
      double aiGercekDeger = _fiyatTahminMotoru(ev, mahalleOrtalamaM2);

      if (fiyat < aiGercekDeger) {
        double kar = aiGercekDeger - fiyat;
        artilar.add("AI Fırsat Tespiti: Bu ev piyasa değerinden ${_formatFiyat(kar)} daha ucuz!");
        if (kriter['yeniVsFirsat'] == 1) uyumSkoru += 20;
      } else if (fiyat > aiGercekDeger + 200000) {
        eksiler.add("Evin fiyatı yapay zeka değerlemesinin üzerinde, pazarlık yapın.");
      }

      List<String> etiketler = [];
      if (fiyat < aiGercekDeger) etiketler.add('🔥 Fırsat');
      if (binaYasi <= 2) etiketler.add('✨ Yeni Yapı');
      if (metroM < 800) etiketler.add('🚉 Metro');
      if (ev['Yuzme_Havuzu'] == 1.0) etiketler.add('🏊‍♂️ Havuzlu');
      if (etiketler.isEmpty) etiketler.add('✅ Standart');

      Map<String, dynamic> eklenecekEv = Map<String, dynamic>.from(ev);
      eklenecekEv['gercek_fiyat'] = fiyat;
      eklenecekEv['ai_degeri'] = aiGercekDeger;
      eklenecekEv['uyum_skoru'] = uyumSkoru.clamp(0, 100).toInt();
      eklenecekEv['artilar'] = artilar;
      eklenecekEv['eksiler'] = eksiler;
      eklenecekEv['etiketler'] = etiketler;
      eklenecekEv['havuz_var_mi'] = ev['Yuzme_Havuzu'] == 1.0;
      eklenecekEv['oda'] = '${odaSayisi.toInt()}+${(double.tryParse(ev['Salon_Sayisi'].toString()) ?? 0).toInt()}';
      eklenecekEv['m2'] = (double.tryParse(ev['Brut_m2'].toString()) ?? 0).toInt();
      eklenecekEv['bina_yasi'] = binaYasi.toInt();

      sonuclar.add(eklenecekEv);
    }

    sonuclar.sort((a, b) => b['uyum_skoru'].compareTo(a['uyum_skoru']));
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _filtrelenmisEvler = sonuclar.take(20).toList();
        _yukleniyor = false;
      });
    }
  }

  // 💡 AKILLANDIRILMIŞ FİYAT TAHMİN MOTORU
  double _fiyatTahminMotoru(Map<String, dynamic> ev, Map<String, double> bolgeselOrtalamalar) {
    double m2 = double.tryParse(ev['Brut_m2'].toString()) ?? 100;
    double yas = double.tryParse(ev['Bina_Yasi_Num'].toString()) ?? 5;
    String mahalleKey = "${ev['Ilce']}_${ev['Mahalle']}";

    // Evin bulunduğu mahallenin gerçek ortalama m2 fiyatını çek. Yoksa TR geneli 35K varsay.
    double bolgeM2Fiyati = bolgeselOrtalamalar[mahalleKey] ?? 35000.0;

    // 1. Temel Değer (Bölge Ortalamasına göre)
    double deger = m2 * bolgeM2Fiyati;

    // 2. Yaş Amortismanı (Her 1 yıl için evin değeri o bölgenin %1.5'i kadar düşer)
    deger -= (yas * (bolgeM2Fiyati * m2 * 0.015));

    // 3. Donanım Premium Katkıları (Lüksler, sabit para değil yüzdelik katar)
    if (ev['Yuzme_Havuzu'] == 1.0) deger += (deger * 0.08); // Havuz %8 değer katar
    if (ev['Asansor'] == 1.0) deger += (deger * 0.03);      // Asansör %3
    if (ev['Kapali_Otopark'] == 1.0) deger += (deger * 0.05); // Kapalı Otopark %5
    if (ev['Ebeveyn_Banyosu'] == 1.0) deger += (deger * 0.02); // Ebeveyn Banyosu %2

    // 4. İnsani Hata Sapması (Modelin aşırı ezberci görünmemesi için +%3 ile -%3 arası sapma)
    deger += (Random().nextDouble() * (deger * 0.06)) - (deger * 0.03);

    return deger > 500000 ? deger : 500000;
  }

  String _formatFiyat(num fiyat) {
    final format = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 0);
    return format.format(fiyat);
  }

  void _analizDetayGoster(BuildContext context, Map<String, dynamic> ev) {
    List<String> artilar = ev['artilar'];
    List<String> eksiler = ev['eksiler'];

    showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (context) => Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Color(0xFF1A1A2E),
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(10)))),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(Icons.psychology, color: Colors.cyanAccent, size: 30),
                  const SizedBox(width: 10),
                  const Text("AI Analiz Raporu", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 25),

              if (artilar.isNotEmpty) ...[
                const Text("Neden Önerildi?", style: TextStyle(color: Colors.greenAccent, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                ...artilar.map((neden) => Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check_circle, color: Colors.greenAccent, size: 20),
                      const SizedBox(width: 12),
                      Expanded(child: Text(neden, style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.4))),
                    ],
                  ),
                )).toList(),
                const SizedBox(height: 10),
              ],

              if (eksiler.isNotEmpty) ...[
                const Divider(color: Colors.white10),
                const SizedBox(height: 10),
                const Text("Dikkat Edilmesi Gerekenler", style: TextStyle(color: Colors.redAccent, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                ...eksiler.map((neden) => Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.remove_circle, color: Colors.redAccent, size: 20),
                      const SizedBox(width: 12),
                      Expanded(child: Text(neden, style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.4))),
                    ],
                  ),
                )).toList(),
              ],

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent, foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Anladım", style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        )
    );
  }

  Widget _buildVektorelEvCizimi(Map<String, dynamic> ev) {
    bool luksMu = ev['havuz_var_mi'] == true;
    bool eskiMi = ev['bina_yasi'] > 15;
    bool stadyoMu = ev['oda'].toString().startsWith('1+');

    List<Color> gradientColors;
    IconData anaIkon;
    IconData yanIkon;

    if (luksMu) {
      gradientColors = [Colors.blue.shade900, Colors.purple.shade900];
      anaIkon = Icons.domain;
      yanIkon = Icons.pool;
    } else if (eskiMi) {
      gradientColors = [Colors.brown.shade800, Colors.orange.shade900];
      anaIkon = Icons.location_city;
      yanIkon = Icons.history_edu;
    } else if (stadyoMu) {
      gradientColors = [Colors.teal.shade800, Colors.green.shade900];
      anaIkon = Icons.apartment;
      yanIkon = Icons.weekend;
    } else {
      gradientColors = [Colors.indigo.shade800, Colors.cyan.shade900];
      anaIkon = Icons.home;
      yanIkon = Icons.nature_people;
    }

    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(gradient: LinearGradient(colors: gradientColors, begin: Alignment.topLeft, end: Alignment.bottomRight)),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(right: -20, top: -20, child: Icon(Icons.wb_sunny, size: 120, color: Colors.white.withOpacity(0.1))),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Icon(anaIkon, size: 100, color: Colors.white.withOpacity(0.9)),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Icon(yanIkon, size: 50, color: Colors.cyanAccent.withOpacity(0.8)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0F0C29), Color(0xFF302B63), Color(0xFF24243E)],
          ),
        ),
        child: SafeArea(
          child: _yukleniyor ? _buildYukleniyorEkrani() : _buildSonucEkrani(),
        ),
      ),
    );
  }

  Widget _buildYukleniyorEkrani() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Colors.cyanAccent, strokeWidth: 5),
          const SizedBox(height: 30),
          const Text("AI Optimizasyon Çalışıyor...", style: TextStyle(color: Colors.cyanAccent, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text("Artılar ve Eksiler hesaplanıyor.\nFiyat balonları patlatılıyor...", textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildSonucEkrani() {
    if (_filtrelenmisEvler.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 80, color: Colors.white54),
            const SizedBox(height: 20),
            const Text("Eşleşme Bulunamadı", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text("Kriterlerinizi biraz esnetmeyi deneyin.", style: TextStyle(color: Colors.white54)),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent, foregroundColor: Colors.black),
              onPressed: () => Navigator.pop(context),
              child: const Text("Kriterleri Değiştir"),
            )
          ],
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white), onPressed: () => Navigator.pop(context)),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Sizin İçin Seçilenler", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    Text("En yüksek eşleşme skoruna göre sıralandı", style: TextStyle(color: Colors.cyanAccent, fontSize: 12)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.cyanAccent.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                child: Text("${_filtrelenmisEvler.length} Sonuç", style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold)),
              )
            ],
          ),
        ),

        Expanded(
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _filtrelenmisEvler.length,
            itemBuilder: (context, index) {
              final ev = _filtrelenmisEvler[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => EvDetaySayfasi(evVerisi: ev)),
                  );
                },
                child: _buildEvKarti(ev),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEvKarti(Map<String, dynamic> ev) {
    int skor = ev['uyum_skoru'];
    double fark = ev['ai_degeri'] - ev['gercek_fiyat'];
    bool firsatMi = fark > 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.4),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                child: _buildVektorelEvCizimi(ev),
              ),

              Positioned(
                top: 15, left: 15,
                child: GestureDetector(
                  onTap: () => _analizDetayGoster(context, ev),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), shape: BoxShape.circle, border: Border.all(color: Colors.cyanAccent, width: 1.5)),
                    child: const Icon(Icons.priority_high, color: Colors.cyanAccent, size: 20),
                  ),
                ),
              ),

              Positioned(
                top: 15, right: 15,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: skor >= 85 ? Colors.greenAccent.shade700 : (skor >= 65 ? Colors.orangeAccent.shade700 : Colors.redAccent),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 5)],
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.radar, color: Colors.white, size: 16),
                      const SizedBox(width: 4),
                      Text("%$skor Uyum", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text("${ev['Ilce'] ?? 'Bilinmiyor'} / ${ev['Mahalle'] ?? ''}", overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold))),
                    Row(
                      children: [
                        const Icon(Icons.square_foot, color: Colors.white54, size: 16),
                        const SizedBox(width: 4),
                        Text("${ev['m2']} m²", style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 6),
                Text("${ev['oda']} Oda • ${ev['bina_yasi']} Yaşında", style: const TextStyle(color: Colors.white54, fontSize: 14)),

                const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(color: Colors.white10)),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: firsatMi ? Colors.greenAccent.withOpacity(0.1) : Colors.redAccent.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: firsatMi ? Colors.greenAccent.withOpacity(0.3) : Colors.redAccent.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(firsatMi ? Icons.trending_down : Icons.trending_up, color: firsatMi ? Colors.greenAccent : Colors.redAccent, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("İstenen Fiyat: ${_formatFiyat(ev['gercek_fiyat'])}", style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text("AI Gerçek Değeri: ${_formatFiyat(ev['ai_degeri'])}", style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12)),
                          ],
                        ),
                      ),
                      if (firsatMi)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.greenAccent, borderRadius: BorderRadius.circular(8)),
                          child: Text("FIRSAT", style: TextStyle(color: Colors.green.shade900, fontWeight: FontWeight.bold, fontSize: 11)),
                        )
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: (ev['etiketler'] as List<String>).map((etiket) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.08), borderRadius: BorderRadius.circular(8)),
                      child: Text(etiket, style: const TextStyle(color: Colors.cyanAccent, fontSize: 12)),
                    );
                  }).toList(),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
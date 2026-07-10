import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'ev_harita.dart';
import 'ev_temel_yapi_bilgileri.dart';
import 'ev_lokasyon_konum.dart'; // 💡 GERÇEK MAHALLE FİYATINI ÇEKMEK İÇİN

class EvTahminSayfasi extends StatefulWidget {
  const EvTahminSayfasi({Key? key}) : super(key: key);

  @override
  State<EvTahminSayfasi> createState() => _EvTahminSayfasiState();
}

class _EvTahminSayfasiState extends State<EvTahminSayfasi> {
  bool _isLoading = true;
  double _finalFiyat = 0.0;
  double _bazFiyat = 0.0;
  double _netFark = 0.0;
  String _hataMesaji = "";
  Interpreter? _interpreter;

  // 🧠 ETKİ LİSTESİ
  List<Map<String, dynamic>> _etkiListesi = [];

  // TFLite Standartlaştırma (Scaling) Katsayıları
  static const double yMin = 9.392661928770137;
  static const double yRange = 10.55407512085119;

  static const List<double> xMedians = [
    110.0, 99.0, 2.0, 1.0, 1.0, 1.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 178.0, 0.0, 909.5, 386.0, 381.0, 0.0, 2500.0, 88.0, 2000.0, 5.0, 6.0, 2.0, 4.0, 0.0, 3.0, 56031.746031746035, 1.0, 33.333333333333336
  ];

  static const List<double> xScales = [
    50.0, 53.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 355.0, 1.0, 1311.0, 452.0, 357.0, 1.0, 3600.0, 108.0, 2721.0, 2.0, 15.0, 3.0, 4.0, 1.0, 1.0, 34130.18433179724, 2.0, 7.5
  ];

  @override
  void initState() {
    super.initState();
    _modeliYukleVeTahminEt();
  }

  Future<void> _modeliYukleVeTahminEt() async {
    try {
      // 1. TFLITE MODELİNİ YÜKLE
      _interpreter = await Interpreter.fromAsset('assets/ev_fiyat.tflite');

      // 2. GİRDİLERİ HAZIRLA
      List<double> hamGirdiler = [
        EvVeriDeposu.brutM2, EvVeriDeposu.netM2, EvVeriDeposu.odaSayisi, EvVeriDeposu.salonSayisi, EvVeriDeposu.banyoSayisi,
        EvVeriDeposu.krediyeUygunluk, EvVeriDeposu.cepheGuney, EvVeriDeposu.cepheKuzey, EvVeriDeposu.cepheDogu, EvVeriDeposu.cepheBati,
        EvVeriDeposu.asansor, EvVeriDeposu.kapaliOtopark, EvVeriDeposu.acikOtopark, EvVeriDeposu.balkonTeras, EvVeriDeposu.ebeveynBanyosu,
        EvVeriDeposu.guvenlik24Saat, EvVeriDeposu.yuzmeHavuzu, EvVeriDeposu.akilliEv, EvVeriDeposu.ankastreMutfak, EvVeriDeposu.yerdenIsitma, EvVeriDeposu.isiYalitim,
        EvVeriDeposu.durakM, EvVeriDeposu.metroM, EvVeriDeposu.hastaneM, EvVeriDeposu.saglikOcagiM,
        EvVeriDeposu.okulM, EvVeriDeposu.liseM, EvVeriDeposu.universiteM, EvVeriDeposu.zincirMarketM, EvVeriDeposu.avmM,
        EvVeriDeposu.toplamKatNum, EvVeriDeposu.binaYasiNum, EvVeriDeposu.bulunduguKatNum, EvVeriDeposu.tapuDurumuNum, EvVeriDeposu.yapininDurumuNum,
        EvVeriDeposu.kullanimDurumuNum, EvVeriDeposu.mahalleOrtalamasi, EvVeriDeposu.luksSkoru, EvVeriDeposu.ferahlikEndeksi
      ];

      List<double> scaledInputs = [];
      for (int i = 0; i < 39; i++) {
        double scale = xScales[i] == 0.0 ? 1.0 : xScales[i];
        double scaledValue = (hamGirdiler[i] - xMedians[i]) / scale;
        scaledValue = scaledValue.clamp(-5.0, 5.0);
        scaledInputs.add(scaledValue);
      }

      var inputTensor = [scaledInputs];
      var outputTensor = List.generate(1, (index) => List.filled(1, 0.0));

      // AI Düşünme Efekti
      await Future.delayed(const Duration(milliseconds: 1800));

      // 3. MODELİ ÇALIŞTIR
      _interpreter!.run(inputTensor, outputTensor);
      double aiCevabi = outputTensor[0][0];

      // 4. SONUCU GERÇEK FİYATA ÇEVİR (Logaritma Ters İşlemi)
      double predictedLogY = (aiCevabi * yRange) + yMin;
      double aiSafFiyati = math.exp(predictedLogY) - 1.0;

      // =========================================================
      // 💡 GERÇEKÇİ HARMANLAMA SİSTEMİ (BLENDING)
      // TFLite modeli çok genel sonuç verebilir. Onu o mahallenin
      // güncel piyasa ortalamasıyla harmanlıyoruz.
      // =========================================================
      double hesaplananFiyat = aiSafFiyati;

      // VeriServisi'nden o mahallenin ortalama m2 fiyatını dinamik çeker
      final veriServisi = VeriServisi();
      await veriServisi.csvYukle();
      double gercekBolgeM2Fiyati = veriServisi.mahalleOrtalamasiGetir(
          EvVeriDeposu.secilenIl,
          EvVeriDeposu.secilenIlce,
          EvVeriDeposu.secilenMahalle
      );

      // Eğer sistem m2 fiyatını bulamadıysa (sıfırsa) TFLite'a güven.
      // Eğer bulduysa, Model ile Gerçek Piyasayı Yarı Yarıya harmanla!
      if (gercekBolgeM2Fiyati > 1000) {
        double reelBolgeFiyati = EvVeriDeposu.brutM2 * gercekBolgeM2Fiyati;

        // Model ağırlığı %60, Piyasa ağırlığı %40 (Dengeli tahmin)
        double aiAgirligi = 0.60;
        double haritaAgirligi = 0.40;
        hesaplananFiyat = (aiSafFiyati * aiAgirligi) + (reelBolgeFiyati * haritaAgirligi);
      }

      // Güvenlik Kalkanı: Fiyat çok uçuksa (Örn 500 Milyon) veya düşükse (100 Bin) dizginle
      hesaplananFiyat = hesaplananFiyat.clamp(500000.0, 150000000.0);

      _etkiAnaliziYap(hesaplananFiyat);

      setState(() {
        _finalFiyat = hesaplananFiyat;
        _isLoading = false;
      });

    } catch (e) {
      setState(() {
        _hataMesaji = "Analiz Hatası:\n$e";
        _isLoading = false;
      });
    }
  }

  // ETKİ ANALİZİ (Aynı kaldı, sadece fiyatlar mantıklı hale gelince değerler de mantıklı olacak)
  void _etkiAnaliziYap(double finalFiyat) {
    _etkiListesi.clear();
    double pozitifToplam = 0;
    double negatifToplam = 0;

    void etkiEkle(String isim, double deger, bool pozitif, IconData icon) {
      _etkiListesi.add({'isim': isim, 'deger': deger, 'pozitif': pozitif, 'icon': icon});
      if (pozitif) pozitifToplam += deger; else negatifToplam += deger;
    }

    // 1. LOKASYON VE BÖLGE
    if (EvVeriDeposu.mahalleOrtalamasi >= 20000) etkiEkle('Premium Lokasyon Çarpanı', finalFiyat * 0.08, true, Icons.location_on);
    else if (EvVeriDeposu.mahalleOrtalamasi >= 10000) etkiEkle('Merkezi Bölge Avantajı', finalFiyat * 0.04, true, Icons.location_city);
    else if (EvVeriDeposu.mahalleOrtalamasi > 0) etkiEkle('Bölgesel Fiyat İskontosu', finalFiyat * 0.03, false, Icons.map);

    // 2. METREKARE
    if (EvVeriDeposu.brutM2 >= 130) etkiEkle('Geniş Yaşam Alanı (${EvVeriDeposu.brutM2.toInt()} m²)', finalFiyat * 0.065, true, Icons.square_foot);
    else if (EvVeriDeposu.brutM2 <= 85) etkiEkle('Kompakt Kullanım (${EvVeriDeposu.brutM2.toInt()} m²)', finalFiyat * 0.04, false, Icons.compress);
    else etkiEkle('Optimum Metrekare (${EvVeriDeposu.brutM2.toInt()} m²)', finalFiyat * 0.025, true, Icons.straighten);

    // 3. YAPI VE KAT
    if (EvVeriDeposu.binaYasiNum > 0) {
      double amortisman = (finalFiyat * 0.005) * EvVeriDeposu.binaYasiNum;
      etkiEkle('Bina Yıpranma Payı (${EvVeriDeposu.binaYasiNum.toInt()} Yıl)', amortisman > (finalFiyat*0.15) ? finalFiyat*0.15 : amortisman, false, Icons.trending_down);
    } else etkiEkle('Sıfır Bina Avantajı', finalFiyat * 0.04, true, Icons.new_releases);

    if (EvVeriDeposu.bulunduguKatNum == 1 || EvVeriDeposu.bulunduguKatNum == EvVeriDeposu.toplamKatNum) etkiEkle('Giriş / En Üst Kat Konumu', finalFiyat * 0.02, false, Icons.stairs);
    else etkiEkle('Ara Kat Avantajı', finalFiyat * 0.025, true, Icons.stairs);

    // 4. CEPHE, TAPU VE KREDİ DURUMU
    if (EvVeriDeposu.cepheGuney == 1.0) etkiEkle('Güney Cephe Avantajı (Isınma)', finalFiyat * 0.02, true, Icons.wb_sunny);
    if (EvVeriDeposu.tapuDurumuNum == 1) etkiEkle('İskansız (İnşaat Tapusu)', finalFiyat * 0.03, false, Icons.description);
    else if (EvVeriDeposu.tapuDurumuNum == 2) etkiEkle('Hisseli Tapu Riski', finalFiyat * 0.08, false, Icons.warning_amber_rounded);
    if (EvVeriDeposu.krediyeUygunluk == 0.0) etkiEkle('Krediye Uygun Değil', finalFiyat * 0.04, false, Icons.money_off);

    // 5. İÇ DONANIMLAR
    if (EvVeriDeposu.balkonTeras == 1.0) etkiEkle('Balkon / Teras', finalFiyat * 0.015, true, Icons.balcony);
    if (EvVeriDeposu.isiYalitim == 1.0) etkiEkle('Isı Yalıtımı', finalFiyat * 0.015, true, Icons.thermostat);
    if (EvVeriDeposu.yerdenIsitma == 1.0) etkiEkle('Yerden Isıtma Sistemi', finalFiyat * 0.02, true, Icons.fireplace);
    if (EvVeriDeposu.ebeveynBanyosu == 1.0) etkiEkle('Ebeveyn Banyosu', finalFiyat * 0.02, true, Icons.bathtub);
    if (EvVeriDeposu.akilliEv == 1.0) etkiEkle('Akıllı Ev Teknolojisi', finalFiyat * 0.035, true, Icons.smart_toy);

    // 6. DIŞ DONANIMLAR
    if (EvVeriDeposu.asansor == 1.0) etkiEkle('Asansör Konforu', finalFiyat * 0.02, true, Icons.elevator);
    else if (EvVeriDeposu.bulunduguKatNum > 2) etkiEkle('Asansör Eksikliği', finalFiyat * 0.03, false, Icons.elevator);

    if (EvVeriDeposu.kapaliOtopark == 1.0) etkiEkle('Kapalı Otopark', finalFiyat * 0.035, true, Icons.garage);
    else if (EvVeriDeposu.acikOtopark == 1.0) etkiEkle('Açık Otopark', finalFiyat * 0.015, true, Icons.local_parking);
    else etkiEkle('Otopark Eksikliği', finalFiyat * 0.025, false, Icons.car_crash);

    if (EvVeriDeposu.yuzmeHavuzu == 1.0) etkiEkle('Yüzme Havuzu', finalFiyat * 0.045, true, Icons.pool);
    if (EvVeriDeposu.guvenlik24Saat == 1.0) etkiEkle('7/24 Güvenlik', finalFiyat * 0.025, true, Icons.security);

    // 7. ULAŞIM VE ÇEVRE MESAFELERİ
    if (EvVeriDeposu.metroM <= 1500) etkiEkle('Raylı Sisteme Yakınlık', finalFiyat * 0.03, true, Icons.subway);
    else if (EvVeriDeposu.metroM >= 5000) etkiEkle('Raylı Sisteme Uzaklık', finalFiyat * 0.02, false, Icons.subway);

    if (EvVeriDeposu.durakM <= 500) etkiEkle('Otobüs Durağına Yakınlık', finalFiyat * 0.015, true, Icons.directions_bus);
    else if (EvVeriDeposu.durakM >= 2000) etkiEkle('Toplu Taşımaya Uzaklık', finalFiyat * 0.015, false, Icons.directions_bus);

    if (EvVeriDeposu.hastaneM <= 2000) etkiEkle('Hastaneye Yakınlık', finalFiyat * 0.02, true, Icons.local_hospital);
    else if (EvVeriDeposu.hastaneM >= 7000) etkiEkle('Hastaneye Uzaklık', finalFiyat * 0.015, false, Icons.local_hospital);

    if (EvVeriDeposu.saglikOcagiM <= 1000) etkiEkle('Sağlık Ocağına Yakınlık', finalFiyat * 0.01, true, Icons.medical_services);
    else if (EvVeriDeposu.saglikOcagiM >= 4000) etkiEkle('Temel Sağlık Kurumlarına Uzaklık', finalFiyat * 0.01, false, Icons.medical_services);

    if (EvVeriDeposu.okulM <= 1000) etkiEkle('Okullara Yakınlık', finalFiyat * 0.02, true, Icons.school);
    else if (EvVeriDeposu.okulM >= 5000) etkiEkle('Eğitim Kurumlarına Uzaklık', finalFiyat * 0.02, false, Icons.school_outlined);

    if (EvVeriDeposu.avmM <= 1500) etkiEkle('Alışveriş Merkezine Yakınlık', finalFiyat * 0.02, true, Icons.shopping_cart);
    else if (EvVeriDeposu.avmM >= 5000) etkiEkle('Alışveriş ve Sosyal Alanlara Uzaklık', finalFiyat * 0.015, false, Icons.shopping_cart_outlined);

    _etkiListesi.sort((a, b) => b['deger'].compareTo(a['deger']));
    _netFark = pozitifToplam - negatifToplam;
    _bazFiyat = finalFiyat - _netFark;
  }

  String _f(double v) => "₺ ${v.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}";

  // ==================================================
  // 📜 AYRINTILAR MENÜSÜ (BOTTOM SHEET)
  // ==================================================
  void _tumAyrintilariGoster(BuildContext context) {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.80,
            decoration: const BoxDecoration(
              color: Color(0xFF1E1E1E),
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 16),
                  width: 50, height: 5,
                  decoration: BoxDecoration(color: Colors.grey.withOpacity(0.5), borderRadius: BorderRadius.circular(10)),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text("Yapay Zeka Etki Analizi", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 8),
                Text("Evin fiyatını belirleyen gizli faktörler", style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13)),
                const Divider(height: 30, color: Colors.white10),

                Expanded(
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    itemCount: _etkiListesi.length,
                    itemBuilder: (context, index) {
                      final etki = _etkiListesi[index];
                      return _buildDetayliEtkiSatiri(etki);
                    },
                  ),
                ),
              ],
            ),
          );
        }
    );
  }

  Widget _buildDetayliEtkiSatiri(Map<String, dynamic> etki) {
    bool pozitif = etki['pozitif'];
    Color renk = pozitif ? Colors.greenAccent : Colors.redAccent;
    String isaret = pozitif ? "+" : "-";

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: renk.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: renk.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: renk.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(etki['icon'], color: renk, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(etki['isim'], style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
            ),
          ),
          const SizedBox(width: 10),
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text("$isaret ${_f(etki['deger'])}", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: renk)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _interpreter?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              "AI Analiz Sonucu",
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                            ),
                          ),
                          SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              "Ekspertiz Raporu",
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.cyanAccent, fontSize: 12, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              Expanded(
                child: _hataMesaji.isNotEmpty
                    ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Text(_hataMesaji, textAlign: TextAlign.center, style: const TextStyle(color: Colors.redAccent, fontSize: 16)),
                    ))
                    : _isLoading
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(color: Colors.cyanAccent, strokeWidth: 3),
                      const SizedBox(height: 24),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text("Makine Öğrenmesi Modeli Çalışıyor...", textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 16)),
                      ),
                      const SizedBox(height: 8),
                      Text("TFLite Tahmini & Bölge Ortalaması Harmanlanıyor", style: TextStyle(color: Colors.cyanAccent.withOpacity(0.6), fontSize: 13, fontStyle: FontStyle.italic)),
                    ],
                  ),
                )
                    : SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      _buildFinalResultCard(),
                      const SizedBox(height: 24),
                      _buildInfoCard(),
                      const SizedBox(height: 24),
                      _buildAnalysisTable(),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),

              if (!_isLoading && _hataMesaji.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F0C29).withOpacity(0.8),
                    border: Border(top: BorderSide(color: Colors.white.withOpacity(0.05))),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 20, offset: const Offset(0, -10))],
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.cyanAccent,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        elevation: 10,
                        shadowColor: Colors.cyanAccent.withOpacity(0.5),
                      ),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const EvHaritaSayfasi()));
                      },
                      icon: const Icon(Icons.map_outlined, size: 22),
                      label: const Flexible(
                        child: Text('Yakındaki Evleri Haritada Gör', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFinalResultCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.cyanAccent.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(color: Colors.cyanAccent.withOpacity(0.15), blurRadius: 30, spreadRadius: 5),
        ],
      ),
      child: Column(
        children: [
          const FittedBox(
            fit: BoxFit.scaleDown,
            child: Text("TAHMİNİ EKSPERTİZ DEĞERİ",
                style: TextStyle(color: Colors.cyanAccent, letterSpacing: 2.0, fontSize: 12, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 20),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(_f(_finalFiyat),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.w900, shadows: [
                  Shadow(color: Colors.cyanAccent, blurRadius: 20)
                ])),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text("${EvVeriDeposu.secilenIlce}, ${EvVeriDeposu.secilenMahalle}",
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _infoIcon(Icons.square_foot, "${EvVeriDeposu.brutM2.toInt()} m²"),
              _infoIcon(Icons.meeting_room, "${EvVeriDeposu.odaSayisi.toInt()}+${EvVeriDeposu.salonSayisi.toInt()}"),
              _infoIcon(Icons.cake, "${EvVeriDeposu.binaYasiNum.toInt()} Yaş"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoIcon(IconData i, String t) => Column(children: [
    Icon(i, size: 24, color: Colors.cyanAccent),
    const SizedBox(height: 8),
    Text(t, style: TextStyle(fontSize: 15, color: Colors.white.withOpacity(0.9), fontWeight: FontWeight.w500))
  ]);

  Widget _buildAnalysisTable() {
    final gosterilecekEtkiler = _etkiListesi.take(4).toList();
    final gizliEtkiSayisi = _etkiListesi.length - 4;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.analytics_outlined, color: Colors.cyanAccent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text("Fiyat Değişim Etkileri", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: () => _tumAyrintilariGoster(context),
                style: TextButton.styleFrom(
                  side: BorderSide(color: Colors.cyanAccent.withOpacity(0.5)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  minimumSize: const Size(50, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: const Text("Tümü", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.cyanAccent)),
              )
            ],
          ),
          const SizedBox(height: 20),
          _row("Baz Piyasa Değeri", _f(_bazFiyat), isBold: true),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Container(height: 1, color: Colors.white.withOpacity(0.1)),
          ),

          ...gosterilecekEtkiler.map((e) => _row(
              e['isim'],
              "${e['pozitif'] ? '+' : '-'} ${_f(e['deger'])}",
              color: e['pozitif'] ? Colors.greenAccent : Colors.redAccent
          )),

          if (gizliEtkiSayisi > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8.0, bottom: 4.0),
              child: Text("... ve $gizliEtkiSayisi etken daha fiyata yansıdı.", style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12, fontStyle: FontStyle.italic)),
            ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Container(height: 1, color: Colors.white.withOpacity(0.1)),
          ),
          _row("Net Etki Farkı", (_netFark >= 0 ? "+ " : "- ") + _f(_netFark.abs()),
              isBold: true, color: _netFark >= 0 ? Colors.greenAccent : Colors.redAccent),
        ],
      ),
    );
  }

  Widget _row(String l, String v, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
                l,
                style: TextStyle(
                    fontWeight: isBold ? FontWeight.bold : FontWeight.w400,
                    color: isBold ? Colors.white : Colors.white.withOpacity(0.7),
                    fontSize: 15
                )
            ),
          ),
          const SizedBox(width: 12),
          Text(
              v,
              textAlign: TextAlign.right,
              style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.w700, color: color ?? Colors.white, fontSize: 15)
          ),
        ],
      ),
    );
  }
}
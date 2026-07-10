import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:math' as math;

class EvIstatistikSayfasi extends StatefulWidget {
  const EvIstatistikSayfasi({Key? key}) : super(key: key);

  @override
  State<EvIstatistikSayfasi> createState() => _EvIstatistikSayfasiState();
}

class _EvIstatistikSayfasiState extends State<EvIstatistikSayfasi> {
  bool _isLoading = true;

  // 📊 Analiz Sonuçları (Python pandas muadili veriler)
  List<MapEntry<String, double>> _illerSiralamasi = [];
  List<MapEntry<String, double>> _korelasyonSiralamasi = [];

  // Şehir Bazlı Analiz İçin
  Map<String, List<Map<String, dynamic>>> _sehirVerileri = {};
  List<String> _sehirListesi = [];
  String? _seciliSehir;

  List<MapEntry<String, double>> _seciliIlceSiralamasi = [];
  List<MapEntry<String, double>> _seciliMahalleSiralamasi = [];

  @override
  void initState() {
    super.initState();
    _verileriAnalizEt();
  }

  // 🧮 Python 'median()' muadili fonksiyon
  double _medyanHesapla(List<double> liste) {
    if (liste.isEmpty) return 0.0;
    var kopya = List<double>.from(liste)..sort();
    int orta = kopya.length ~/ 2;
    return kopya.length % 2 == 1 ? kopya[orta] : (kopya[orta - 1] + kopya[orta]) / 2.0;
  }

  // 🧮 Python 'corr()' muadili (Pearson Korelasyonu)
  double _pearsonKorelasyonu(List<double> x, List<double> y) {
    if (x.isEmpty || y.isEmpty || x.length != y.length) return 0.0;
    double sumX = 0, sumY = 0, sumXY = 0, sumX2 = 0, sumY2 = 0;
    int n = x.length;
    for (int i = 0; i < n; i++) {
      sumX += x[i]; sumY += y[i]; sumXY += x[i] * y[i]; sumX2 += x[i] * x[i]; sumY2 += y[i] * y[i];
    }
    double pay = (n * sumXY) - (sumX * sumY);
    double payda = math.sqrt(((n * sumX2) - (sumX * sumX)) * ((n * sumY2) - (sumY * sumY)));
    return payda == 0 ? 0.0 : pay / payda;
  }

  Future<void> _verileriAnalizEt() async {
    try {
      final String csvString = await rootBundle.loadString('assets/data/emlak_verileri.csv');
      final List<String> satirlar = csvString.split('\n');
      if (satirlar.length <= 1) return;

      List<String> basliklar = satirlar[0].split(',');

      Map<String, List<double>> ilFiyatlari = {};

      // Korelasyon için listeler (Fiyat x Özellik)
      List<double> fiyatListesi = [];
      Map<String, List<double>> ozellikListeleri = {
        'Oda Sayısı': [], 'Net m²': [], 'Bina Yaşı': [], 'Bulunduğu Kat': [],
        'Asansör': [], 'Yüzme Havuzu': [], 'Kapalı Otopark': [], 'Akıllı Ev': [],
        'AVM Mesafe (m)': [], 'Metro Mesafe (m)': []
      };

      for (int i = 1; i < satirlar.length; i++) {
        if (satirlar[i].trim().isEmpty) continue;
        List<String> hucreler = satirlar[i].split(',');
        if (hucreler.length < 38) continue; // Sütun kontrolü

        double fiyat = double.tryParse(hucreler[0]) ?? 0;
        String il = hucreler[1];
        String ilce = hucreler[2];
        String mahalle = hucreler[3];
        double netM2 = double.tryParse(hucreler[7]) ?? 1;

        if (fiyat == 0 || netM2 == 0) continue;
        double m2Fiyat = fiyat / netM2;

        // İl Gruplaması
        if (!ilFiyatlari.containsKey(il)) ilFiyatlari[il] = [];
        ilFiyatlari[il]!.add(m2Fiyat);

        // Şehir bazlı detaylar için depolama
        if (!_sehirVerileri.containsKey(il)) _sehirVerileri[il] = [];
        _sehirVerileri[il]!.add({'Ilce': ilce, 'Mahalle': mahalle, 'm2_Fiyat': m2Fiyat});

        // Korelasyon verileri
        fiyatListesi.add(fiyat);
        ozellikListeleri['Oda Sayısı']!.add(double.tryParse(hucreler[8]) ?? 0);
        ozellikListeleri['Net m²']!.add(netM2);
        ozellikListeleri['Asansör']!.add(double.tryParse(hucreler[16]) ?? 0);
        ozellikListeleri['Kapalı Otopark']!.add(double.tryParse(hucreler[17]) ?? 0);
        ozellikListeleri['Yüzme Havuzu']!.add(double.tryParse(hucreler[22]) ?? 0);
        ozellikListeleri['Akıllı Ev']!.add(double.tryParse(hucreler[23]) ?? 0);
        ozellikListeleri['Metro Mesafe (m)']!.add(double.tryParse(hucreler[28]) ?? 0);
        ozellikListeleri['AVM Mesafe (m)']!.add(double.tryParse(hucreler[35]) ?? 0);
        ozellikListeleri['Bina Yaşı']!.add(double.tryParse(hucreler[37]) ?? 0);
        ozellikListeleri['Bulunduğu Kat']!.add(double.tryParse(hucreler[38]) ?? 0);
      }

      // 1️⃣ GRAFİK 1: İLLERİN MEDYAN m² FİYATLARI
      Map<String, double> ilMedyan = {};
      ilFiyatlari.forEach((il, fiyatlar) => ilMedyan[il] = _medyanHesapla(fiyatlar));
      _illerSiralamasi = ilMedyan.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

      // 2️⃣ GRAFİK 2: KORELASYON HESAPLAMA
      Map<String, double> korelasyonlar = {};
      ozellikListeleri.forEach((ozellik, list) {
        korelasyonlar[ozellik] = _pearsonKorelasyonu(fiyatListesi, list);
      });
      _korelasyonSiralamasi = korelasyonlar.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

      // 3️⃣ ŞEHİR LİSTESİ HAZIRLIĞI
      _sehirListesi = _sehirVerileri.keys.toList()..sort();
      if (_sehirListesi.isNotEmpty) {
        _sehirGuncelle(_sehirListesi.first); // İlk şehri otomatik seç
      }

      setState(() => _isLoading = false);
    } catch (e) {
      debugPrint("Analiz Hatası: $e");
      setState(() => _isLoading = false);
    }
  }

  // 🏙️ Seçilen Şehrin İlçe ve Mahallelerini Hesapla (Grafik 3 & 4)
  void _sehirGuncelle(String sehir) {
    if (!_sehirVerileri.containsKey(sehir)) return;

    Map<String, List<double>> ilceFiyatlari = {};
    Map<String, List<double>> mahalleFiyatlari = {};

    for (var ev in _sehirVerileri[sehir]!) {
      String ilce = ev['Ilce'];
      String mahalle = "$ilce - ${ev['Mahalle']}";
      double m2Fiyat = ev['m2_Fiyat'];

      if (!ilceFiyatlari.containsKey(ilce)) ilceFiyatlari[ilce] = [];
      ilceFiyatlari[ilce]!.add(m2Fiyat);

      if (!mahalleFiyatlari.containsKey(mahalle)) mahalleFiyatlari[mahalle] = [];
      mahalleFiyatlari[mahalle]!.add(m2Fiyat);
    }

    Map<String, double> ilceMedyan = {};
    ilceFiyatlari.forEach((k, v) => ilceMedyan[k] = _medyanHesapla(v));

    Map<String, double> mahalleMedyan = {};
    mahalleFiyatlari.forEach((k, v) => mahalleMedyan[k] = _medyanHesapla(v));

    setState(() {
      _seciliSehir = sehir;
      _seciliIlceSiralamasi = ilceMedyan.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
      // Sadece en değerli 20 mahalleyi (Python'daki gibi head(20)) alıyoruz
      _seciliMahalleSiralamasi = (mahalleMedyan.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).take(20).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0C29),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.cyanAccent))
          : CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            pinned: true,
            backgroundColor: const Color(0xFF14142B),
            flexibleSpace: FlexibleSpaceBar(
              title: const Text("Şehir Analiz Motoru", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Colors.indigo.shade900, Colors.cyan.shade900]),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildKategoriBaslik(Icons.map, "İllere Göre Ortalama m² Fiyatları"),
                  _buildStandartBarListesi(_illerSiralamasi, Colors.cyanAccent, "₺/m²"),
                  const SizedBox(height: 40),

                  _buildKategoriBaslik(Icons.insights, "Özelliklerin Fiyata Etkisi (Korelasyon)"),
                  _buildKorelasyonBarListesi(_korelasyonSiralamasi),
                  const SizedBox(height: 40),

                  // ŞEHİR BAZLI LOKAL ANALİZ BÖLÜMÜ (GRAFİK 3 & 4)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.cyanAccent.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.location_city, color: Colors.cyanAccent),
                            SizedBox(width: 8),
                            Text("Detaylı Değer Analizi", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildSehirSecici(),
                        const SizedBox(height: 24),

                        Text("$_seciliSehir - İlçeler", style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold)),
                        const Divider(color: Colors.white24),
                        _buildStandartBarListesi(_seciliIlceSiralamasi, Colors.blueAccent, "₺/m²"),
                        const SizedBox(height: 30),

                        Text("$_seciliSehir - En Değerli İlk 20 Mahalle", style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold)),
                        const Divider(color: Colors.white24),
                        _buildStandartBarListesi(_seciliMahalleSiralamasi, Colors.orangeAccent, "₺/m²"),
                      ],
                    ),
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildKategoriBaslik(IconData ikon, String baslik) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Icon(ikon, color: Colors.cyanAccent, size: 24),
          const SizedBox(width: 10),
          Flexible(child: Text(baslik, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _buildSehirSecici() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: const Color(0xFF1E1E1E), borderRadius: BorderRadius.circular(10)),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _seciliSehir,
          isExpanded: true,
          dropdownColor: const Color(0xFF1E1E1E),
          icon: const Icon(Icons.arrow_drop_down, color: Colors.cyanAccent),
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          items: _sehirListesi.map((String sehir) {
            return DropdownMenuItem<String>(value: sehir, child: Text(sehir));
          }).toList(),
          onChanged: (yeniSehir) {
            if (yeniSehir != null) _sehirGuncelle(yeniSehir);
          },
        ),
      ),
    );
  }

  // 📊 YATAY ÇUBUK GRAFİKLERİ (TÜM VERİYİ SIĞDIRAN ÖZEL MİMARİ)
  Widget _buildStandartBarListesi(List<MapEntry<String, double>> veri, Color barRengi, String birim) {
    if (veri.isEmpty) return const Text("Veri bulunamadı.", style: TextStyle(color: Colors.white54));

    double maxDeger = veri.first.value; // En yüksek değer en baştadır (sıralı geldiği için)

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(), // Ana sayfa kaydırmasını kullan
      itemCount: veri.length,
      itemBuilder: (context, index) {
        String etiket = veri[index].key;
        double deger = veri[index].value;
        double genislikOrani = maxDeger == 0 ? 0 : deger / maxDeger;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.0),
          child: Row(
            children: [
              Expanded(
                  flex: 3,
                  child: Text(etiket, textAlign: TextAlign.right, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white70, fontSize: 12))
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 5,
                child: Stack(
                  children: [
                    Container(height: 18, decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(4))),
                    FractionallySizedBox(
                      widthFactor: genislikOrani.clamp(0.0, 1.0),
                      child: Container(height: 18, decoration: BoxDecoration(color: barRengi, borderRadius: BorderRadius.circular(4))),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                  flex: 2,
                  child: Text("${deger.toInt()} $birim", style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))
              ),
            ],
          ),
        );
      },
    );
  }

  // 📊 KORELASYON GRAFİĞİ (- VE + DEĞERLERİ DESTEKLEYEN YAPI)
  Widget _buildKorelasyonBarListesi(List<MapEntry<String, double>> veri) {
    if (veri.isEmpty) return const SizedBox();

    // En yüksek mutlak değeri bul (Çubuğun sınırlarını belirlemek için)
    double maxMutlak = veri.map((e) => e.value.abs()).reduce(math.max);

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: veri.length,
      itemBuilder: (context, index) {
        String etiket = veri[index].key;
        double deger = veri[index].value;
        bool pozitif = deger >= 0;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Row(
            children: [
              Expanded(
                  flex: 3,
                  child: Text(etiket, textAlign: TextAlign.right, style: const TextStyle(color: Colors.white70, fontSize: 12))
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 5,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    double merkez = constraints.maxWidth / 2;
                    double cubukUzunlugu = maxMutlak == 0 ? 0 : (deger.abs() / maxMutlak) * merkez;

                    return SizedBox(
                      height: 18,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(color: Colors.white.withOpacity(0.05)), // Arka plan
                          Positioned(left: merkez, top: 0, bottom: 0, child: Container(width: 1, color: Colors.white54)), // Merkez çizgisi

                          if (pozitif)
                            Positioned(left: merkez, width: cubukUzunlugu, top: 2, bottom: 2, child: Container(decoration: BoxDecoration(color: Colors.greenAccent, borderRadius: const BorderRadius.horizontal(right: Radius.circular(3))))),
                          if (!pozitif)
                            Positioned(right: merkez, width: cubukUzunlugu, top: 2, bottom: 2, child: Container(decoration: BoxDecoration(color: Colors.redAccent, borderRadius: const BorderRadius.horizontal(left: Radius.circular(3))))),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                  flex: 2,
                  child: Text(deger.toStringAsFixed(2), style: TextStyle(color: pozitif ? Colors.greenAccent : Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold))
              ),
            ],
          ),
        );
      },
    );
  }
}
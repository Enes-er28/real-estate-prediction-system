import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:csv/csv.dart';
import 'ev_yapi_detaylari.dart';
import 'ev_temel_yapi_bilgileri.dart';

// ==================================================
// 🧠 CSV VERİ OKUMA SERVİSİ
// ==================================================
class VeriServisi {
  List<List<dynamic>> _tumVeriler = [];

  Future<void> csvYukle() async {
    try {
      final hamVeri = await rootBundle.loadString('assets/data/emlak_verileri.csv');
      _tumVeriler = const CsvToListConverter().convert(hamVeri);
    } catch (e) {
      debugPrint("CSV Yükleme Hatası: $e");
    }
  }

  int _turkceKiyasla(String a, String b) {
    const trMap = {
      'ç': 'cz', 'Ç': 'Cz', 'ğ': 'gz', 'Ğ': 'Gz',
      'ı': 'hz', 'I': 'Hz', 'i': 'i', 'İ': 'I',
      'ö': 'oz', 'Ö': 'Oz', 'ş': 'sz', 'Ş': 'Sz',
      'ü': 'uz', 'Ü': 'Uz',
    };
    String aDuzenli = a;
    String bDuzenli = b;
    trMap.forEach((key, value) {
      aDuzenli = aDuzenli.replaceAll(key, value);
      bDuzenli = bDuzenli.replaceAll(key, value);
    });
    return aDuzenli.toLowerCase().compareTo(bDuzenli.toLowerCase());
  }

  List<Map<String, dynamic>> illeriGetir() {
    if (_tumVeriler.isEmpty) return [];
    var counts = <String, int>{};
    for (var row in _tumVeriler.skip(1)) {
      String il = row[1].toString();
      counts[il] = (counts[il] ?? 0) + 1;
    }
    var liste = counts.entries.map((e) => {'ad': e.key, 'adet': e.value}).toList();
    liste.sort((a, b) => _turkceKiyasla(a['ad'].toString(), b['ad'].toString()));
    return liste;
  }

  List<Map<String, dynamic>> ilceleriGetir(String secilenIl) {
    var counts = <String, int>{};
    for (var row in _tumVeriler.skip(1).where((r) => r[1].toString() == secilenIl)) {
      String ilce = row[2].toString();
      counts[ilce] = (counts[ilce] ?? 0) + 1;
    }
    var liste = counts.entries.map((e) => {'ad': e.key, 'adet': e.value}).toList();
    liste.sort((a, b) => _turkceKiyasla(a['ad'].toString(), b['ad'].toString()));
    return liste;
  }

  List<Map<String, dynamic>> mahalleleriGetir(String secilenIl, String secilenIlce) {
    var counts = <String, int>{};
    for (var row in _tumVeriler.skip(1).where((r) => r[1].toString() == secilenIl && r[2].toString() == secilenIlce)) {
      String mahalle = row[3].toString();
      counts[mahalle] = (counts[mahalle] ?? 0) + 1;
    }
    var liste = counts.entries.map((e) => {'ad': e.key, 'adet': e.value}).toList();
    liste.sort((a, b) => _turkceKiyasla(a['ad'].toString(), b['ad'].toString()));
    return liste;
  }

  double mahalleOrtalamasiGetir(String secilenIl, String secilenIlce, String secilenMahalle) {
    var oMahalledekiEvler = _tumVeriler.skip(1).where((row) =>
    row[1].toString() == secilenIl &&
        row[2].toString() == secilenIlce &&
        row[3].toString() == secilenMahalle
    );

    if (oMahalledekiEvler.isEmpty) return 0.0;

    double toplamM2Fiyati = 0.0;
    int gecerliEvSayisi = 0;

    for (var ev in oMahalledekiEvler) {
      try {
        double fiyat = double.tryParse(ev[0].toString()) ?? 0.0;
        double m2 = double.tryParse(ev[6].toString()) ?? 0.0;
        if (fiyat > 0 && m2 > 0) {
          toplamM2Fiyati += (fiyat / m2);
          gecerliEvSayisi++;
        }
      } catch (e) {
        continue;
      }
    }
    return gecerliEvSayisi > 0 ? (toplamM2Fiyati / gecerliEvSayisi) : 0.0;
  }

  List<Map<String, dynamic>> yakindakiEvleriGetir(String secilenIl, String secilenIlce, String secilenMahalle) {
    if (_tumVeriler.isEmpty) return [];
    List<Map<String, dynamic>> yakinEvler = [];
    var oMahalledekiEvler = _tumVeriler.skip(1).where((row) =>
    row[1].toString() == secilenIl && row[2].toString() == secilenIlce && row[3].toString() == secilenMahalle);
    for (var row in oMahalledekiEvler) {
      try {
        yakinEvler.add({
          'fiyat': '${row[0]} ₺',
          'm2': row[6],
          'oda': '${row[8].toString().split('.')[0]}+${row[9].toString().split('.')[0]}',
          'yas': row[37],
          'lat': double.parse(row[4].toString()),
          'lng': double.parse(row[5].toString()),
        });
      } catch (e) { continue; }
    }
    return yakinEvler;
  }

  // CSV'deki tüm ev verilerini (sütun başlıklarıyla birlikte) Map listesi olarak dışarı aktarır
  List<Map<String, dynamic>> tumVeriyiGetir() {
    // Veri yoksa boş liste dön
    if (_tumVeriler.isEmpty || _tumVeriler.length < 2) return [];

    // En üst satırdaki başlıkları (Sütun İsimlerini) al
    List<String> basliklar = _tumVeriler[0].map((e) => e.toString().trim()).toList();

    List<Map<String, dynamic>> formatliEvler = [];

    // 1. satırdan (başlıklardan hemen sonraki satırdan) sona kadar tüm evleri dön
    for (int i = 1; i < _tumVeriler.length; i++) {
      Map<String, dynamic> ev = {};

      // Her evin hücrelerini, ait olduğu başlıkla eşleştir (Örn: ev['Fiyat'] = 5000000)
      for (int j = 0; j < basliklar.length; j++) {
        if (j < _tumVeriler[i].length) {
          ev[basliklar[j]] = _tumVeriler[i][j];
        }
      }
      formatliEvler.add(ev);
    }

    return formatliEvler;
  }

}

// ==================================================
// 📱 PREMIUM ARAYÜZ
// ==================================================
class EvLokasyonKonumSayfasi extends StatefulWidget {
  const EvLokasyonKonumSayfasi({Key? key}) : super(key: key);

  @override
  State<EvLokasyonKonumSayfasi> createState() => _EvLokasyonKonumSayfasiState();
}

class _EvLokasyonKonumSayfasiState extends State<EvLokasyonKonumSayfasi> {
  late PageController _pageController;
  int _gercekIndex = 0;

  // 💡 Başlıkları orijinal uzun hallerine döndürdük
  final List<String> _basliklar = ['İl Seçimi', 'İlçe Seçimi', 'Mahalle Seçimi', 'Tamamla'];

  String? secilenIl, secilenIlce, secilenMahalle;
  double arkaPlanMahalleOrtalamasi = 0.0;

  final VeriServisi _veriServisi = VeriServisi();
  bool _veriYukleniyor = true;

  List<Map<String, dynamic>> iller = [], ilceler = [], mahalleler = [];

  @override
  void initState() {
    super.initState();
    _initVeri();
    _pageController = PageController(viewportFraction: 0.28, initialPage: 1000 * _basliklar.length);
  }

  Future<void> _initVeri() async {
    await _veriServisi.csvYukle();
    setState(() {
      iller = _veriServisi.illeriGetir();
      _veriYukleniyor = false;
    });
  }

  void _sonrakiAdim() => _pageController.nextPage(duration: const Duration(milliseconds: 500), curve: Curves.fastOutSlowIn);
  void _oncekiAdim() => _pageController.previousPage(duration: const Duration(milliseconds: 500), curve: Curves.fastOutSlowIn);

  bool _mevcutAdimGecerliMi() {
    if (_gercekIndex == 0 && secilenIl == null) return _hataGoster('Lütfen bir İl seçin.');
    if (_gercekIndex == 1 && secilenIlce == null) return _hataGoster('Lütfen bir İlçe seçin.');
    if (_gercekIndex == 2 && secilenMahalle == null) return _hataGoster('Lütfen bir Mahalle seçin.');
    return true;
  }

  bool _hataGoster(String mesaj) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.white),
          const SizedBox(width: 10),
          Expanded(child: Text(mesaj, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold))),
        ],
      ),
      backgroundColor: Colors.redAccent.shade700,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: const EdgeInsets.all(20),
      duration: const Duration(seconds: 2),
    ));
    return false;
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
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Row(
                  children: [
                    IconButton(icon: const Icon(Icons.arrow_back_ios, color: Colors.white70), onPressed: () => Navigator.pop(context)),
                    const Expanded(
                      child: Text("Konum Belirleme", textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 1.1),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              SizedBox(
                height: 100,
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) => setState(() => _gercekIndex = index % _basliklar.length),
                  itemBuilder: (context, index) {
                    return AnimatedBuilder(
                      animation: _pageController,
                      builder: (context, child) {
                        double page = _pageController.position.haveDimensions ? _pageController.page! : _pageController.initialPage.toDouble();
                        double diff = (page - index);
                        double absDiff = diff.abs();
                        bool isCenter = absDiff < 0.5;

                        return Center(
                          child: Transform.scale(
                            scale: 1.0 - (absDiff * 0.2).clamp(0.0, 0.4),
                            child: Opacity(
                              opacity: 1.0 - (absDiff * 0.3).clamp(0.0, 0.7),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isCenter ? Colors.cyanAccent : Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: isCenter ? [BoxShadow(color: Colors.cyanAccent.withOpacity(0.4), blurRadius: 10)] : [],
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(_basliklar[index % _basliklar.length],
                                    maxLines: 1, // 💡 KESİN ÇÖZÜM: Asla alt satıra geçmez!
                                    softWrap: false, // 💡 KESİN ÇÖZÜM: Kelime kaydırmayı tamamen kapattık!
                                    style: TextStyle(fontSize: 16, fontWeight: isCenter ? FontWeight.w900 : FontWeight.w500, color: isCenter ? Colors.black : Colors.white70),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 10),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      child: _veriYukleniyor
                          ? const Center(child: CircularProgressIndicator(color: Colors.cyanAccent))
                          : _buildIcerik(key: ValueKey<int>(_gercekIndex)),
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextButton(
                        onPressed: _oncekiAdim,
                        child: const Text('Geri Dön', style: TextStyle(fontSize: 15, color: Colors.white60)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 4,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.cyanAccent,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          elevation: 8,
                        ),
                        onPressed: () {
                          if (_gercekIndex == _basliklar.length - 1) {
                            if (!_tumAdimlariKontrolEt()) return;
                            EvVeriDeposu.secilenIl = secilenIl ?? "";
                            EvVeriDeposu.secilenIlce = secilenIlce ?? "";
                            EvVeriDeposu.secilenMahalle = secilenMahalle ?? "";
                            EvVeriDeposu.mahalleOrtalamasi = arkaPlanMahalleOrtalamasi;
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const EvYapiDetaylariSayfasi()));
                          } else {
                            if (!_mevcutAdimGecerliMi()) return;
                            _sonrakiAdim();
                          }
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                _gercekIndex == _basliklar.length - 1 ? 'Yapı Bilgileri' : 'Devam Et',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_ios, size: 14),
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

  bool _tumAdimlariKontrolEt() {
    if (secilenIl == null || secilenIlce == null || secilenMahalle == null) {
      return _hataGoster('Lütfen tüm konum bilgilerini eksiksiz seçin.');
    }
    return true;
  }

  Widget _buildIcerik({required Key key}) {
    switch (_gercekIndex) {
      case 0: return _buildDropdown('Hangi İldeyiz?', iller, secilenIl, Icons.location_city, (val) {
        secilenIl = val; secilenIlce = null; secilenMahalle = null;
        ilceler = val != null ? _veriServisi.ilceleriGetir(val) : [];
      });
      case 1: return _buildDropdown('Hangi İlçedeyiz?', ilceler, secilenIlce, Icons.location_on, (val) {
        secilenIlce = val; secilenMahalle = null;
        if (secilenIl != null && val != null) mahalleler = _veriServisi.mahalleleriGetir(secilenIl!, val);
      });
      case 2: return _buildDropdown('Hangi Mahalle?', mahalleler, secilenMahalle, Icons.home_work, (val) {
        secilenMahalle = val;
        if (secilenIl != null && secilenIlce != null && val != null) {
          arkaPlanMahalleOrtalamasi = _veriServisi.mahalleOrtalamasiGetir(secilenIl!, secilenIlce!, val);
        }
      });
      case 3: return _buildTamamlaEkrani();
      default: return const SizedBox();
    }
  }

  Widget _buildDropdown(String label, List<Map<String, dynamic>> items, String? value, IconData icon, Function(String?) onChanged) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 60, color: Colors.cyanAccent.withOpacity(0.8)),
        const SizedBox(height: 20),
        Text(label, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 25),
        DropdownButtonFormField<String>(
          value: items.any((e) => e['ad'].toString() == value) ? value : null,
          isExpanded: true,
          dropdownColor: const Color(0xFF24243E),
          style: const TextStyle(fontSize: 16, color: Colors.white),
          decoration: InputDecoration(
            filled: true, fillColor: Colors.black.withOpacity(0.3),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 15),
          ),
          items: items.map((e) {
            String ad = e['ad'].toString();
            String adet = e['adet'].toString();
            return DropdownMenuItem<String>(
              value: ad,
              child: Row(
                children: [
                  Expanded(child: Text(ad, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.cyanAccent.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
                    child: Text('$adet Veri', style: const TextStyle(fontSize: 11, color: Colors.cyanAccent, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
            );
          }).toList(),
          onChanged: (val) => setState(() => onChanged(val)),
        ),
      ],
    );
  }

  Widget _buildTamamlaEkrani() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(color: Colors.cyanAccent.withOpacity(0.1), shape: BoxShape.circle),
          child: const Icon(Icons.check_circle_outline, size: 60, color: Colors.cyanAccent),
        ),
        const SizedBox(height: 20),
        const Text('Onaylandı!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 15),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            'Konum bazlı piyasa analizi hazırlandı.\nDevam ederek evin iç detaylarını girebilirsiniz.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.white70, height: 1.4),
          ),
        ),
      ],
    );
  }
}
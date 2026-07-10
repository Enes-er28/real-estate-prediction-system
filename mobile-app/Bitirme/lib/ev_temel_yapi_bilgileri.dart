import 'package:flutter/material.dart';
import 'ev_cevre_ve_ulasim.dart';

// ==================================================
// 🧠 GLOBAL HAFIZA DEPOSU (Tüm sayfalar buraya yazacak)
// Not: Bu sınıfı istersen ayrı bir 'veri_deposu.dart' dosyasına alabilirsin
// ==================================================
class EvVeriDeposu {
  static final EvVeriDeposu _instance = EvVeriDeposu._internal();
  factory EvVeriDeposu() => _instance;
  EvVeriDeposu._internal();

  // 1. Sayfa (Lokasyon)
  static String secilenIl = "";
  static String secilenIlce = "";
  static String secilenMahalle = "";
  static double mahalleOrtalamasi = 0.0;

  // 2. Sayfa (Yapı Detayları) - Yeni Eklenenler Dahil
  static double brutM2 = 0.0;
  static double netM2 = 0.0;
  static double odaSayisi = 0.0;
  static double salonSayisi = 0.0;
  static double banyoSayisi = 0.0; // YENİ
  static double binaYasiNum = 0.0;
  static double bulunduguKatNum = 0.0;
  static double toplamKatNum = 0.0;
  static double tapuDurumuNum = 0.0;
  static double kullanimDurumuNum = 0.0;
  static double yapininDurumuNum = 0.0; // YENİ
  static double krediyeUygunluk = 1.0;  // YENİ
  static double cepheGuney = 0.0;       // YENİ
  static double cepheKuzey = 0.0;       // YENİ
  static double cepheDogu = 0.0;        // YENİ
  static double cepheBati = 0.0;        // YENİ
  static double ferahlikEndeksi = 0.0;

  // 3. Sayfa (Çevre, Ulaşım ve Donanım) - Yeni Eklenenler Dahil
  static double asansor = 0.0;
  static double kapaliOtopark = 0.0;
  static double acikOtopark = 0.0;
  static double guvenlik24Saat = 0.0;
  static double yuzmeHavuzu = 0.0;
  static double balkonTeras = 0.0;
  static double ebeveynBanyosu = 0.0;
  static double akilliEv = 0.0;
  static double ankastreMutfak = 0.0; // YENİ
  static double yerdenIsitma = 0.0;   // YENİ
  static double isiYalitim = 0.0;     // YENİ

  static double metroM = 10000.0;    // Varsayılan ceza puanı (10km)
  static double durakM = 10000.0;
  static double hastaneM = 10000.0;
  static double okulM = 10000.0;
  static double avmM = 10000.0;
  static double liseM = 10000.0;     // YENİ
  static double universiteM = 10000.0; // YENİ
  static double saglikOcagiM = 10000.0; // YENİ
  static double zincirMarketM = 10000.0; // YENİ

  static double luksSkoru = 0.0;

  static double secilenEvLat = 0.0;
  static double secilenEvLng = 0.0;
  static dynamic secilenEvFiyat;
  // ev_temel_yapi_bilgileri.dart içine ekle:
  static Map<String, dynamic> secilenEvTumVerisi = {};
}

class EvTemelYapiBilgileriSayfasi extends StatefulWidget {
  const EvTemelYapiBilgileriSayfasi({Key? key}) : super(key: key);

  @override
  State<EvTemelYapiBilgileriSayfasi> createState() => _EvTemelYapiBilgileriSayfasiState();
}

class _EvTemelYapiBilgileriSayfasiState extends State<EvTemelYapiBilgileriSayfasi> {
  late PageController _pageController;
  int _gercekIndex = 0;

  final List<String> _basliklar = [
    'Brüt m²',
    'Net m²',
    'Oda Sayısı',
    'Salon Sayısı',
    'Bina Yaşı',
    'Kat Bilgileri',
    'Tapu Durumu',
    'Kullanım',
    'Tamamla'
  ];

  final TextEditingController brutM2Controller = TextEditingController();
  final TextEditingController netM2Controller = TextEditingController();
  final TextEditingController binaYasiController = TextEditingController();
  final TextEditingController bulunduguKatController = TextEditingController();
  final TextEditingController toplamKatController = TextEditingController();

  String? odaSayisi;
  String? salonSayisi;
  String? tapuDurumu;
  String? kullanimDurumu;

  final FocusNode f1 = FocusNode();
  final FocusNode f2 = FocusNode();
  final FocusNode f3 = FocusNode();
  final FocusNode f4 = FocusNode();
  final FocusNode f5 = FocusNode();

  @override
  void initState() {
    super.initState();
    int baslangicSayfasi = 1000 * _basliklar.length;
    _pageController = PageController(viewportFraction: 0.20, initialPage: baslangicSayfasi);
  }

  @override
  void dispose() {
    _pageController.dispose();
    brutM2Controller.dispose();
    netM2Controller.dispose();
    binaYasiController.dispose();
    bulunduguKatController.dispose();
    toplamKatController.dispose();
    f1.dispose(); f2.dispose(); f3.dispose(); f4.dispose(); f5.dispose();
    super.dispose();
  }

  void _sonrakiAdim() {
    _pageController.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
  }

  void _oncekiAdim() {
    _pageController.previousPage(duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
  }

  bool _mevcutAdimGecerliMi() {
    if (_gercekIndex == 0 && brutM2Controller.text.trim().isEmpty) return _hataGoster('Brüt m² boş bırakılamaz!');
    if (_gercekIndex == 1 && netM2Controller.text.trim().isEmpty) return _hataGoster('Net m² boş bırakılamaz!');
    if (_gercekIndex == 2 && odaSayisi == null) return _hataGoster('Oda sayısı seçmelisiniz!');
    if (_gercekIndex == 3 && salonSayisi == null) return _hataGoster('Salon sayısı seçmelisiniz!');
    if (_gercekIndex == 4 && binaYasiController.text.trim().isEmpty) return _hataGoster('Bina yaşı boş bırakılamaz!');

    if (_gercekIndex == 5) {
      if (bulunduguKatController.text.trim().isEmpty || toplamKatController.text.trim().isEmpty) {
        return _hataGoster('Kat bilgileri boş bırakılamaz!');
      }
      int bulundugu = int.tryParse(bulunduguKatController.text) ?? 0;
      int toplam = int.tryParse(toplamKatController.text) ?? 0;
      if (toplam < bulundugu) {
        return _hataGoster('Toplam kat, bulunduğu kattan küçük olamaz!');
      }
    }

    if (_gercekIndex == 6 && tapuDurumu == null) return _hataGoster('Tapu durumu seçmelisiniz!');
    if (_gercekIndex == 7 && kullanimDurumu == null) return _hataGoster('Kullanım durumu seçmelisiniz!');

    return true; // Her şey kusursuzsa geçişe izin ver
  }

  bool _hataGoster(String mesaj) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(mesaj, style: const TextStyle(fontSize: 16)),
      backgroundColor: Colors.redAccent,
      duration: const Duration(seconds: 2),
    ));
    return false;
  }

  // FİNAL KAPISI İÇİN: Bütün verilerin eksiksiz doldurulduğundan emin ol
  bool _tumAdimlariKontrolEt() {
    if (brutM2Controller.text.trim().isEmpty) return _hataGoster('Lütfen Brüt m² değerini girin!');
    if (netM2Controller.text.trim().isEmpty) return _hataGoster('Lütfen Net m² değerini girin!');
    if (odaSayisi == null) return _hataGoster('Lütfen Oda Sayısını seçin!');
    if (salonSayisi == null) return _hataGoster('Lütfen Salon Sayısını seçin!');
    if (binaYasiController.text.trim().isEmpty) return _hataGoster('Lütfen Bina Yaşını girin!');

    if (bulunduguKatController.text.trim().isEmpty || toplamKatController.text.trim().isEmpty) {
      return _hataGoster('Lütfen Kat Bilgilerini eksiksiz girin!');
    }
    int bulundugu = int.tryParse(bulunduguKatController.text) ?? 0;
    int toplam = int.tryParse(toplamKatController.text) ?? 0;
    if (toplam < bulundugu) {
      return _hataGoster('Toplam kat, bulunduğu kattan küçük olamaz!');
    }

    if (tapuDurumu == null) return _hataGoster('Lütfen Tapu Durumunu seçin!');
    if (kullanimDurumu == null) return _hataGoster('Lütfen Kullanım Durumunu seçin!');

    return true; // Gümrükten geçiş izni verildi!
  }

  // 🧠 ARKA PLAN BEYNİ: Kullanıcının girdiği metinleri modelin anlayacağı sayılara çevir
  void _verileriHafizayaKaydet() {
    EvVeriDeposu.brutM2 = double.tryParse(brutM2Controller.text) ?? 0.0;
    EvVeriDeposu.netM2 = double.tryParse(netM2Controller.text) ?? 0.0;
    EvVeriDeposu.binaYasiNum = double.tryParse(binaYasiController.text) ?? 0.0;
    EvVeriDeposu.bulunduguKatNum = double.tryParse(bulunduguKatController.text) ?? 0.0;
    EvVeriDeposu.toplamKatNum = double.tryParse(toplamKatController.text) ?? 0.0;

    // Oda sayısındaki "5+" metnini temizle
    if (odaSayisi == '5+') {
      EvVeriDeposu.odaSayisi = 5.0;
    } else {
      EvVeriDeposu.odaSayisi = double.tryParse(odaSayisi ?? '1') ?? 1.0;
    }

    if (salonSayisi == '5+') {
      EvVeriDeposu.salonSayisi = 5.0;
    } else {
      EvVeriDeposu.salonSayisi = double.tryParse(salonSayisi ?? '0') ?? 0.0;
    }

    // Kategorik verileri (Yazıları) Python modelindeki gibi 0,1,2 sayılarına çevir
    if (tapuDurumu == 'Kat Mülkiyeti') EvVeriDeposu.tapuDurumuNum = 0.0;
    else if (tapuDurumu == 'Kat İrtifakı') EvVeriDeposu.tapuDurumuNum = 1.0;
    else EvVeriDeposu.tapuDurumuNum = 2.0;

    if (kullanimDurumu == 'Boş') EvVeriDeposu.kullanimDurumuNum = 0.0;
    else if (kullanimDurumu == 'Mülk Sahibi') EvVeriDeposu.kullanimDurumuNum = 1.0;
    else EvVeriDeposu.kullanimDurumuNum = 2.0;

    // KENDİ İCADIMIZ: Ferahlık Endeksini Arka Planda Çaktırmadan Hesapla!
    double toplamOda = EvVeriDeposu.odaSayisi + EvVeriDeposu.salonSayisi;
    if (toplamOda <= 0) toplamOda = 1.0; // Sıfıra bölme hatasını önle
    EvVeriDeposu.ferahlikEndeksi = EvVeriDeposu.brutM2 / toplamOda;

    debugPrint("🤖 2. Sayfa Verileri Hafızaya Alındı! Ferahlık Endeksi: ${EvVeriDeposu.ferahlikEndeksi}");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yapı Bilgileri (Adım 2/4)'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),

          SizedBox(
            height: 120,
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _gercekIndex = index % _basliklar.length;
                });
              },
              itemBuilder: (context, index) {
                return AnimatedBuilder(
                  animation: _pageController,
                  builder: (context, child) {
                    double page = _pageController.initialPage.toDouble();
                    if (_pageController.position.haveDimensions) {
                      page = _pageController.page ?? _pageController.initialPage.toDouble();
                    }

                    double diff = (page - index);
                    double absDiff = diff.abs();

                    double translateY = -(absDiff * 25.0);
                    double rotationY = diff * 0.4;

                    double scale = 1.0 - (absDiff * 0.15).clamp(0.0, 0.5);
                    double opacity = 1.0 - (absDiff * 0.35).clamp(0.0, 0.8);

                    Matrix4 transform = Matrix4.identity()
                      ..setEntry(3, 2, 0.002)
                      ..translate(0.0, translateY, 0.0)
                      ..rotateY(-rotationY);

                    Color textColor = absDiff < 0.5 ? Colors.black : Colors.grey.shade500;
                    FontWeight fontWeight = absDiff < 0.5 ? FontWeight.w800 : FontWeight.w500;

                    int itemIndex = index % _basliklar.length;

                    return Center(
                      child: Container(
                        alignment: Alignment.center,
                        child: Transform(
                          alignment: Alignment.center,
                          transform: transform,
                          child: Opacity(
                            opacity: opacity,
                            child: Transform.scale(
                              scale: scale,
                              child: Text(
                                _basliklar[itemIndex],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: fontWeight,
                                  color: textColor,
                                ),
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

          const Spacer(flex: 1),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(begin: const Offset(0.0, 0.1), end: Offset.zero).animate(animation),
                  child: child,
                ),
              ),
              child: _buildIcerik(key: ValueKey<int>(_gercekIndex)),
            ),
          ),

          const Spacer(flex: 2),

          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: _oncekiAdim,
                  child: const Text('Geri', style: TextStyle(fontSize: 18)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () {
                    // 1. DURUM: KULLANICI SON ("TAMAMLA") ADIMINDAYSA
                    if (_gercekIndex == _basliklar.length - 1) {
                      // Bütün verileri baştan sona tara, eksik varsa geçişi durdur!
                      if (!_tumAdimlariKontrolEt()) return;

                      // Eksik yoksa hafızaya yaz ve diğer sayfaya zıpla
                      _verileriHafizayaKaydet();
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const EvCevreVeUlasimSayfasi()),
                      );
                    }
                    // 2. DURUM: KULLANICI ARA ADIMLARDAYSA (İLERİ BUTONUNA BASIYORSA)
                    else {
                      // Sadece bulunduğu adımı kontrol et, eksikse çarkın dönmesini durdur
                      if (!_mevcutAdimGecerliMi()) return;

                      // Geçerliyse çarkı bir sonrakine çevir
                      _sonrakiAdim();
                    }
                  },
                  child: Text(
                    _gercekIndex == _basliklar.length - 1 ? 'Çevre Adımına Geç' : 'İleri',
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildIcerik({required Key key}) {
    switch (_gercekIndex) {
      case 0: return _buildTekliInput(f1, brutM2Controller, 'Brüt m²', Icons.square_foot);
      case 1: return _buildTekliInput(f2, netM2Controller, 'Net m²', Icons.straighten);
      case 2: return _buildDropdown('Oda Sayısı', ['1', '2', '3', '4', '5+'], odaSayisi, (val) => odaSayisi = val);
      case 3: return _buildDropdown('Salon Sayısı', ['0', '1', '2', '3', '4', '5+'], salonSayisi, (val) => salonSayisi = val);
      case 4: return _buildTekliInput(f3, binaYasiController, 'Bina Yaşı', Icons.cake);
      case 5: return _buildKatBilgileri();
      case 6: return _buildDropdown('Tapu Durumu', ['Kat Mülkiyeti', 'Kat İrtifakı', 'Hisseli Tapu'], tapuDurumu, (val) => tapuDurumu = val);
      case 7: return _buildDropdown('Kullanım Durumu', ['Boş', 'Mülk Sahibi', 'Kiracı'], kullanimDurumu, (val) => kullanimDurumu = val);
      case 8: return _buildTamamlaEkrani();
      default: return const SizedBox();
    }
  }

  Widget _buildTekliInput(FocusNode node, TextEditingController controller, String label, IconData icon) {
    return AnimatedFieldWrapper(
      focusNode: node,
      child: TextFormField(
        focusNode: node,
        controller: controller,
        keyboardType: TextInputType.number,
        style: const TextStyle(fontSize: 20),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> items, String? value, Function(String?) onChanged) {
    return AnimatedFieldWrapper(
      focusNode: FocusNode(),
      child: DropdownButtonFormField<String>(
        value: value,
        style: const TextStyle(fontSize: 20, color: Colors.black87),
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        ),
        items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: (val) {
          setState(() { onChanged(val); });
        },
      ),
    );
  }

  Widget _buildKatBilgileri() {
    return Row(
      children: [
        Expanded(
          child: AnimatedFieldWrapper(
            focusNode: f4,
            child: TextFormField(
              focusNode: f4,
              controller: bulunduguKatController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Bulunduğu Kat', border: OutlineInputBorder(borderRadius: BorderRadius.circular(16))),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: AnimatedFieldWrapper(
            focusNode: f5,
            child: TextFormField(
              focusNode: f5,
              controller: toplamKatController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'Toplam Kat', border: OutlineInputBorder(borderRadius: BorderRadius.circular(16))),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTamamlaEkrani() {
    return Column(
      children: [
        const Icon(Icons.check_circle, size: 80, color: Colors.green),
        const SizedBox(height: 24),
        const Text('Harika!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text(
          'Evin temel yapı bilgilerini başarıyla girdiniz.\nSağ alttaki butondan bir sonraki adıma geçebilirsiniz.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      ],
    );
  }
}

class AnimatedFieldWrapper extends StatefulWidget {
  final Widget child;
  final FocusNode focusNode;

  const AnimatedFieldWrapper({Key? key, required this.child, required this.focusNode}) : super(key: key);

  @override
  State<AnimatedFieldWrapper> createState() => _AnimatedFieldWrapperState();
}

class _AnimatedFieldWrapperState extends State<AnimatedFieldWrapper> {
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(() {
      if (mounted) setState(() => _isFocused = widget.focusNode.hasFocus);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      transform: Matrix4.identity()..scale(_isFocused ? 1.02 : 1.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: _isFocused
            ? [BoxShadow(color: Theme.of(context).primaryColor.withOpacity(0.3), blurRadius: 15, spreadRadius: 3, offset: const Offset(0, 5))]
            : [],
      ),
      child: widget.child,
    );
  }
}
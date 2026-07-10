import 'package:flutter/material.dart';
import 'ev_cevre_ve_ulasim.dart';
import 'ev_temel_yapi_bilgileri.dart';

class EvYapiDetaylariSayfasi extends StatefulWidget {
  const EvYapiDetaylariSayfasi({Key? key}) : super(key: key);

  @override
  State<EvYapiDetaylariSayfasi> createState() => _EvYapiDetaylariSayfasiState();
}

class _EvYapiDetaylariSayfasiState extends State<EvYapiDetaylariSayfasi> {
  late PageController _pageController;
  int _gercekIndex = 0;

  final List<String> _basliklar = [
    'Büyüklük', 'Oda & Banyo', 'Yaş & Kat',
    'Tapu Durumu', 'Kredi & Yapı', 'Cephe Yönü', 'Tamamla'
  ];

  final TextEditingController brutM2C = TextEditingController();
  final TextEditingController netM2C = TextEditingController();
  final TextEditingController binaYasiC = TextEditingController();
  final TextEditingController bulunduguKatC = TextEditingController();
  final TextEditingController toplamKatC = TextEditingController();

  String? odaSayisi, salonSayisi, banyoSayisi;
  String? tapuDurumu, kullanimDurumu, yapiDurumu;
  bool krediUygun = true;
  String? cepheYonu;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.30, initialPage: 1000 * _basliklar.length);
  }

  bool _mevcutAdimGecerliMi() {
    if (_gercekIndex == 0 && (brutM2C.text.isEmpty || netM2C.text.isEmpty)) return _hataGoster('Lütfen Brüt ve Net m² bilgilerini girin.');
    if (_gercekIndex == 1 && (odaSayisi == null || salonSayisi == null || banyoSayisi == null)) return _hataGoster('Lütfen Oda, Salon ve Banyo sayısını seçin.');
    if (_gercekIndex == 2) {
      if (binaYasiC.text.isEmpty || bulunduguKatC.text.isEmpty || toplamKatC.text.isEmpty) return _hataGoster('Lütfen Yaş ve Kat bilgilerini eksiksiz girin.');
      if ((int.tryParse(toplamKatC.text) ?? 0) < (int.tryParse(bulunduguKatC.text) ?? 0)) return _hataGoster('Toplam kat, bulunduğu kattan daha küçük olamaz!');
    }
    if (_gercekIndex == 3 && (tapuDurumu == null || kullanimDurumu == null)) return _hataGoster('Lütfen Tapu ve Kullanım durumunu seçin.');
    if (_gercekIndex == 4 && yapiDurumu == null) return _hataGoster('Lütfen Yapı durumunu seçin.');
    if (_gercekIndex == 5 && cepheYonu == null) return _hataGoster('Lütfen ana cephe yönünü seçin.');
    return true;
  }

  bool _tumAdimlariKontrolEt() {
    return _mevcutAdimGecerliMi();
  }

  // 💡 GÜNCEL KISIM: Hata mesajları artık üst üste binmeyecek ve taşmayacak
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

  void _verileriHafizayaYaz() {
    EvVeriDeposu.brutM2 = double.tryParse(brutM2C.text) ?? 0;
    EvVeriDeposu.netM2 = double.tryParse(netM2C.text) ?? 0;
    EvVeriDeposu.binaYasiNum = double.tryParse(binaYasiC.text) ?? 0;
    EvVeriDeposu.bulunduguKatNum = double.tryParse(bulunduguKatC.text) ?? 0;
    EvVeriDeposu.toplamKatNum = double.tryParse(toplamKatC.text) ?? 0;

    EvVeriDeposu.odaSayisi = odaSayisi == '5+' ? 5.0 : double.tryParse(odaSayisi ?? '1') ?? 1;
    EvVeriDeposu.salonSayisi = salonSayisi == '3+' ? 3.0 : double.tryParse(salonSayisi ?? '0') ?? 0;
    EvVeriDeposu.banyoSayisi = banyoSayisi == '3+' ? 3.0 : double.tryParse(banyoSayisi ?? '1') ?? 1;

    EvVeriDeposu.tapuDurumuNum = tapuDurumu == 'İskanlı (Tam Tapu)' ? 0 : (tapuDurumu == 'İskansız (İnşaat Tapusu)' ? 1 : 2);
    EvVeriDeposu.kullanimDurumuNum = kullanimDurumu == 'Boş' ? 0 : (kullanimDurumu == 'Mülk Sahibi' ? 1 : 2);
    EvVeriDeposu.yapininDurumuNum = yapiDurumu == 'Sıfır Bina' ? 1 : 0;
    EvVeriDeposu.krediyeUygunluk = krediUygun ? 1.0 : 0.0;

    EvVeriDeposu.cepheGuney = (cepheYonu == 'Güney' || cepheYonu == 'Güneydoğu' || cepheYonu == 'Güneybatı') ? 1.0 : 0.0;
    EvVeriDeposu.cepheKuzey = (cepheYonu == 'Kuzey' || cepheYonu == 'Kuzeydoğu' || cepheYonu == 'Kuzeybatı') ? 1.0 : 0.0;
    EvVeriDeposu.cepheDogu = (cepheYonu == 'Doğu' || cepheYonu == 'Güneydoğu' || cepheYonu == 'Kuzeydoğu') ? 1.0 : 0.0;
    EvVeriDeposu.cepheBati = (cepheYonu == 'Batı' || cepheYonu == 'Güneybatı' || cepheYonu == 'Kuzeybatı') ? 1.0 : 0.0;

    double toplamOda = EvVeriDeposu.odaSayisi + EvVeriDeposu.salonSayisi;
    EvVeriDeposu.ferahlikEndeksi = EvVeriDeposu.brutM2 / (toplamOda > 0 ? toplamOda : 1);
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
                      child: Text(
                        "Yapı Bilgileri",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // 3D Çark Yapısı
              SizedBox(
                height: 120,
                child: PageView.builder(
                  controller: _pageController,
                  clipBehavior: Clip.none,
                  onPageChanged: (index) => setState(() => _gercekIndex = index % _basliklar.length),
                  itemBuilder: (context, index) {
                    return AnimatedBuilder(
                      animation: _pageController,
                      builder: (context, child) {
                        double page = _pageController.position.haveDimensions ? _pageController.page! : _pageController.initialPage.toDouble();
                        double diff = (page - index);
                        double absDiff = diff.abs();

                        bool isCenter = absDiff < 0.5;
                        double scale = 1.0 - (absDiff * 0.2).clamp(0.0, 0.4);
                        double opacity = 1.0 - (absDiff * 0.3).clamp(0.0, 0.7);

                        return Center(
                          child: Transform.scale(
                            scale: scale,
                            child: Opacity(
                              opacity: opacity,
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color: isCenter ? Colors.cyanAccent.withOpacity(0.9) : Colors.white.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(25),
                                  border: Border.all(color: isCenter ? Colors.cyanAccent : Colors.transparent, width: 2),
                                  boxShadow: isCenter ? [BoxShadow(color: Colors.cyanAccent.withOpacity(0.4), blurRadius: 15, spreadRadius: 2)] : [],
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    _basliklar[index % _basliklar.length],
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: isCenter ? FontWeight.w900 : FontWeight.w500,
                                      color: isCenter ? Colors.black : Colors.white70,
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

              const SizedBox(height: 20),

              // Dinamik İçerik Alanı
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    padding: const EdgeInsets.all(24),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      child: SingleChildScrollView(
                        key: ValueKey<int>(_gercekIndex),
                        physics: const BouncingScrollPhysics(),
                        child: _buildIcerik(),
                      ),
                    ),
                  ),
                ),
              ),

              // 💡 GÜNCEL KISIM: ALT BUTONLAR (Responsive Çözüm)
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextButton(
                        onPressed: () => _pageController.previousPage(duration: const Duration(milliseconds: 400), curve: Curves.easeOut),
                        child: Text('Geri Dön', style: TextStyle(fontSize: 15, color: Colors.white.withOpacity(0.6))),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 4,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.cyanAccent,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          elevation: 10,
                          shadowColor: Colors.cyanAccent.withOpacity(0.5),
                        ),
                        onPressed: () {
                          if (_gercekIndex == _basliklar.length - 1) {
                            if (!_tumAdimlariKontrolEt()) return;
                            _verileriHafizayaYaz();
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const EvCevreVeUlasimSayfasi()));
                          } else {
                            if (!_mevcutAdimGecerliMi()) return;
                            _pageController.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
                          }
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                _gercekIndex == _basliklar.length - 1 ? 'Çevre Adımı' : 'Devam Et',
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_ios, size: 16),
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

  Widget _buildIcerik() {
    switch (_gercekIndex) {
      case 0:
        return Column(
          children: [
            const Icon(Icons.square_foot, size: 60, color: Colors.cyanAccent),
            const SizedBox(height: 20),
            _tf(brutM2C, 'Brüt m² (Duvarlar Dahil)', Icons.format_shapes),
            const SizedBox(height: 20),
            _tf(netM2C, 'Net m² (Süpürülebilir Alan)', Icons.straighten),
          ],
        );
      case 1:
        return Column(
          children: [
            _dd('Oda Sayısı', ['1', '2', '3', '4', '5+'], odaSayisi, (v) => odaSayisi = v, Icons.meeting_room),
            const SizedBox(height: 20),
            _dd('Salon Sayısı', ['0', '1', '2', '3+'], salonSayisi, (v) => salonSayisi = v, Icons.weekend),
            const SizedBox(height: 20),
            _dd('Banyo Sayısı', ['1', '2', '3+'], banyoSayisi, (v) => banyoSayisi = v, Icons.bathtub),
          ],
        );
      case 2:
        return Column(
          children: [
            _tf(binaYasiC, 'Bina Yaşı (Yıl)', Icons.history),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _tf(bulunduguKatC, 'Bulunduğu Kat', Icons.stairs)),
                const SizedBox(width: 16),
                Expanded(child: _tf(toplamKatC, 'Toplam Kat', Icons.domain)),
              ],
            ),
          ],
        );
      case 3:
        return Column(
          children: [
            _dd('Tapu Durumu', ['İskanlı (Tam Tapu)', 'İskansız (İnşaat Tapusu)', 'Hisseli Tapu'], tapuDurumu, (v) => tapuDurumu = v, Icons.description),
            const SizedBox(height: 20),
            _dd('Evin Kullanım Durumu', ['Boş', 'Mülk Sahibi', 'Kiracı'], kullanimDurumu, (v) => kullanimDurumu = v, Icons.person),
          ],
        );
      case 4:
        return Column(
          children: [
            _dd('Bina Durumu', ['İkinci El Bina', 'Sıfır Bina'], yapiDurumu, (v) => yapiDurumu = v, Icons.construction),
            const SizedBox(height: 30),
            Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: SwitchListTile(
                title: const Text('Krediye Uygun mu?', style: TextStyle(color: Colors.white, fontSize: 16)),
                subtitle: Text('Banka kredisi çekilebilir', style: TextStyle(color: Colors.white.withOpacity(0.5))),
                value: krediUygun,
                activeColor: Colors.cyanAccent,
                secondary: const Icon(Icons.account_balance, color: Colors.cyanAccent),
                onChanged: (v) => setState(() => krediUygun = v),
              ),
            ),
          ],
        );
      case 5:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.explore, size: 60, color: Colors.cyanAccent),
            const SizedBox(height: 20),
            _dd('Ağırlıklı Cephe Yönü', [
              'Güney', 'Kuzey', 'Doğu', 'Batı',
              'Güneydoğu', 'Güneybatı', 'Kuzeydoğu', 'Kuzeybatı'
            ], cepheYonu, (v) => cepheYonu = v, Icons.wb_sunny),
            const SizedBox(height: 16),
            Text("Ara yönler (Örn: Güneydoğu) seçildiğinde, yapay zeka her iki ana cephenin avantajını da fiyata yansıtır.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13)
            ),
          ],
        );
      case 6:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: Colors.cyanAccent.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.domain_verification, size: 80, color: Colors.cyanAccent),
            ),
            const SizedBox(height: 30),
            const Text('Yapı Bilgileri Tamam!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 16),
            Text(
              'Evin tüm teknik detayları yapay zekaya aktarıldı. Sonraki adımda çevresel faktörleri belirleyeceğiz.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.white.withOpacity(0.7), height: 1.5),
            ),
          ],
        );
      default:
        return const SizedBox();
    }
  }

  Widget _tf(TextEditingController c, String l, IconData icon) {
    return TextFormField(
      controller: c,
      keyboardType: TextInputType.number,
      style: const TextStyle(color: Colors.white, fontSize: 18),
      decoration: InputDecoration(
        labelText: l,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
        prefixIcon: Icon(icon, color: Colors.cyanAccent.withOpacity(0.7)),
        filled: true,
        fillColor: Colors.black.withOpacity(0.3),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: Colors.cyanAccent)),
        contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      ),
    );
  }

  Widget _dd(String l, List<String> i, String? v, Function(String?) oc, IconData icon) {
    return DropdownButtonFormField<String>(
      value: v,
      isExpanded: true,
      dropdownColor: const Color(0xFF24243E),
      style: const TextStyle(fontSize: 18, color: Colors.white),
      decoration: InputDecoration(
        labelText: l,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
        prefixIcon: Icon(icon, color: Colors.cyanAccent.withOpacity(0.7)),
        filled: true,
        fillColor: Colors.black.withOpacity(0.3),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: Colors.cyanAccent)),
        contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
      ),
      items: i.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: (val) => setState(() => oc(val)),
    );
  }
}
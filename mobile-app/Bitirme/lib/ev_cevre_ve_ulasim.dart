import 'package:flutter/material.dart';
import 'ev_temel_yapi_bilgileri.dart'; // Global Hafıza
import 'ev_ozet_sayfasi.dart'; // Yeni 4. Sayfamız

class EvCevreVeUlasimSayfasi extends StatefulWidget {
  const EvCevreVeUlasimSayfasi({Key? key}) : super(key: key);

  @override
  State<EvCevreVeUlasimSayfasi> createState() => _EvCevreVeUlasimSayfasiState();
}

class _EvCevreVeUlasimSayfasiState extends State<EvCevreVeUlasimSayfasi> {
  late PageController _pageController;
  int _gercekIndex = 0;

  final List<String> _basliklar = [
    'Metro', 'Otobüs', 'Hastane', 'Sağlık Oc.',
    'İlk/Lise', 'Üniversite', 'Alışveriş',
    'Dış Donanım', 'İç Donanım', 'Tamamla'
  ];

  // Mesafe Kontrolcüleri
  final TextEditingController metroC = TextEditingController();
  final TextEditingController durakC = TextEditingController();
  final TextEditingController hastaneC = TextEditingController();
  final TextEditingController saglikOcagiC = TextEditingController();
  final TextEditingController okulC = TextEditingController();
  final TextEditingController universiteC = TextEditingController();
  final TextEditingController avmC = TextEditingController();

  // Dış Donanım
  bool asansor = false, kapaliOtopark = false, acikOtopark = false;
  bool guvenlik = false, yuzmeHavuzu = false, isiYalitim = false;

  // İç Donanım
  bool balkon = false, ebeveynBanyosu = false, akilliEv = false;
  bool ankastreMutfak = false, yerdenIsitma = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.30, initialPage: 1000 * _basliklar.length);

    // 🌟 GÜNCEL: Şık ve temaya uygun bilgilendirme mesajı
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.white),
            const SizedBox(width: 10),
            const Expanded(child: Text('Boş bırakılan mesafeler yapay zeka tarafından 10 km (en uzak) olarak hesaplanır.', style: TextStyle(fontSize: 14))),
          ],
        ),
        backgroundColor: Colors.orange.shade800,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        margin: const EdgeInsets.all(20),
        duration: const Duration(seconds: 5),
      ));
    });
  }

  void _verileriHafizayaYaz() {
    EvVeriDeposu.metroM = double.tryParse(metroC.text) ?? 10000.0;
    EvVeriDeposu.durakM = double.tryParse(durakC.text) ?? 10000.0;
    EvVeriDeposu.hastaneM = double.tryParse(hastaneC.text) ?? 10000.0;
    EvVeriDeposu.saglikOcagiM = double.tryParse(saglikOcagiC.text) ?? 10000.0;
    EvVeriDeposu.okulM = double.tryParse(okulC.text) ?? 10000.0;
    EvVeriDeposu.liseM = EvVeriDeposu.okulM;
    EvVeriDeposu.universiteM = double.tryParse(universiteC.text) ?? 10000.0;
    EvVeriDeposu.avmM = double.tryParse(avmC.text) ?? 10000.0;
    EvVeriDeposu.zincirMarketM = EvVeriDeposu.avmM;

    EvVeriDeposu.asansor = asansor ? 1.0 : 0.0;
    EvVeriDeposu.kapaliOtopark = kapaliOtopark ? 1.0 : 0.0;
    EvVeriDeposu.acikOtopark = acikOtopark ? 1.0 : 0.0;
    EvVeriDeposu.guvenlik24Saat = guvenlik ? 1.0 : 0.0;
    EvVeriDeposu.yuzmeHavuzu = yuzmeHavuzu ? 1.0 : 0.0;
    EvVeriDeposu.isiYalitim = isiYalitim ? 1.0 : 0.0;

    EvVeriDeposu.balkonTeras = balkon ? 1.0 : 0.0;
    EvVeriDeposu.ebeveynBanyosu = ebeveynBanyosu ? 1.0 : 0.0;
    EvVeriDeposu.akilliEv = akilliEv ? 1.0 : 0.0;
    EvVeriDeposu.ankastreMutfak = ankastreMutfak ? 1.0 : 0.0;
    EvVeriDeposu.yerdenIsitma = yerdenIsitma ? 1.0 : 0.0;

    EvVeriDeposu.luksSkoru = EvVeriDeposu.asansor + EvVeriDeposu.kapaliOtopark +
        EvVeriDeposu.yuzmeHavuzu + EvVeriDeposu.ebeveynBanyosu +
        EvVeriDeposu.akilliEv + EvVeriDeposu.ankastreMutfak +
        EvVeriDeposu.yerdenIsitma;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 🌟 YENİ TASARIM: Koyu ve Premium Gradient Arka Plan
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
                        "Çevre & Donanım",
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

              // Alt Butonlar
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => _pageController.previousPage(duration: const Duration(milliseconds: 400), curve: Curves.easeOut),
                      child: Text('Geri Dön', style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.6))),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.cyanAccent,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        elevation: 10,
                        shadowColor: Colors.cyanAccent.withOpacity(0.5),
                      ),
                      onPressed: () {
                        if (_gercekIndex == _basliklar.length - 1) {
                          _verileriHafizayaYaz();
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const EvOzetSayfasi()));
                        } else {
                          _pageController.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeOut);
                        }
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _gercekIndex == _basliklar.length - 1 ? 'Özeti Gör' : 'Devam Et',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_ios, size: 16),
                        ],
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
      case 0: return _tf(metroC, 'Metroya Uzaklık', Icons.subway);
      case 1: return _tf(durakC, 'Otobüs Durağına Uzaklık', Icons.directions_bus);
      case 2: return _tf(hastaneC, 'Hastaneye Uzaklık', Icons.local_hospital);
      case 3: return _tf(saglikOcagiC, 'Sağlık Ocağına Uzaklık', Icons.medical_services);
      case 4: return _tf(okulC, 'Okula (İlk/Orta/Lise) Uzaklık', Icons.school);
      case 5: return _tf(universiteC, 'Üniversiteye Uzaklık', Icons.account_balance);
      case 6: return _tf(avmC, 'AVM / Markete Uzaklık', Icons.shopping_cart);
      case 7: return Column(children: [
        _sw('Asansör', Icons.elevator, asansor, (v)=>asansor=v),
        _sw('Kapalı Otopark', Icons.garage, kapaliOtopark, (v)=>kapaliOtopark=v),
        _sw('Açık Otopark', Icons.local_parking, acikOtopark, (v)=>acikOtopark=v),
        _sw('7/24 Güvenlik', Icons.security, guvenlik, (v)=>guvenlik=v),
        _sw('Yüzme Havuzu', Icons.pool, yuzmeHavuzu, (v)=>yuzmeHavuzu=v),
        _sw('Isı Yalıtımı', Icons.thermostat, isiYalitim, (v)=>isiYalitim=v),
      ]);
      case 8: return Column(children: [
        _sw('Balkon / Teras', Icons.balcony, balkon, (v)=>balkon=v),
        _sw('Ebeveyn Banyosu', Icons.bathtub, ebeveynBanyosu, (v)=>ebeveynBanyosu=v),
        _sw('Akıllı Ev Sistemi', Icons.smart_toy, akilliEv, (v)=>akilliEv=v),
        _sw('Ankastre Mutfak', Icons.kitchen, ankastreMutfak, (v)=>ankastreMutfak=v),
        _sw('Yerden Isıtma', Icons.fireplace, yerdenIsitma, (v)=>yerdenIsitma=v),
      ]);
      case 9: return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.cyanAccent.withOpacity(0.1), shape: BoxShape.circle),
            child: const Icon(Icons.analytics, size: 80, color: Colors.cyanAccent),
          ),
          const SizedBox(height: 30),
          const Text('Veri Girişi Tamamlandı!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 16),
          Text(
            'Evin konumu, yapısı ve donanımları başarıyla kaydedildi. Artık yapay zeka motorunu çalıştırmak için hazırsın.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, color: Colors.white.withOpacity(0.7), height: 1.5),
          ),
        ],
      );
      default: return const SizedBox();
    }
  }

  // 🌟 ÖZEL TASARIM MESAFE GİRİŞ KUTUSU
  Widget _tf(TextEditingController c, String l, IconData icon) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 70, color: Colors.cyanAccent.withOpacity(0.8)),
        const SizedBox(height: 24),
        TextFormField(
          controller: c,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white, fontSize: 20),
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            labelText: l,
            labelStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
            suffixText: 'metre',
            suffixStyle: const TextStyle(color: Colors.cyanAccent),
            filled: true,
            fillColor: Colors.black.withOpacity(0.3),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: Colors.cyanAccent)),
            contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
          ),
        ),
        const SizedBox(height: 16),
        Text("Boş bırakılırsa evde bu özellik yok (10 km) kabul edilir.", textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13)),
      ],
    );
  }

  // 🌟 ÖZEL TASARIM AÇ/KAPAT (SWITCH) KARTLARI
  Widget _sw(String title, IconData icon, bool val, Function(bool) onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: val ? Colors.cyanAccent.withOpacity(0.5) : Colors.transparent),
      ),
      child: SwitchListTile(
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
        secondary: Icon(icon, color: val ? Colors.cyanAccent : Colors.white54),
        value: val,
        activeColor: Colors.cyanAccent,
        onChanged: (v) => setState(() => onChanged(v)),
      ),
    );
  }
}
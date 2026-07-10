import 'package:flutter/material.dart';
import 'ev_lokasyon_konum.dart'; // VeriServisi için
import 'ev_oneri_sonuc.dart'; // 💡 SONUÇ SAYFASINI IMPORT ETTİK

class EvOneriSayfasi extends StatefulWidget {
  const EvOneriSayfasi({Key? key}) : super(key: key);

  @override
  State<EvOneriSayfasi> createState() => _EvOneriSayfasiState();
}

class _EvOneriSayfasiState extends State<EvOneriSayfasi> {
  late PageController _pageController;
  int _gercekIndex = 0;

  final List<String> _basliklar = [
    'Profil', 'Bütçe', 'Lokasyon', 'Donanım', 'Yaşam Tarzı', 'Tamamla'
  ];

  // ====================================
  // 🧠 KULLANICI TERCİH VERİLERİ (STATE)
  // ====================================
  String? _secilenProfil;
  RangeValues _butceAraligi = const RangeValues(2500000, 6000000);
  bool _krediyeUygunlukSart = true;

  String? _lokasyonTercihi;
  final VeriServisi _veriServisi = VeriServisi();
  bool _veriYukleniyor = true;
  String? secilenIl, secilenIlce;
  List<Map<String, dynamic>> iller = [], ilceler = [];

  final List<String> _secilenDonanimlar = [];
  final List<String> _tumDonanimlar = [
    'Asansör', 'Kapalı Otopark', 'Ebeveyn Banyosu',
    '7/24 Güvenlik', 'Yüzme Havuzu', 'Balkon / Teras', 'Akıllı Ev'
  ];

  int? _ulasimVsDoga;
  int? _yeniVsFirsat;
  int? _siteVsApartman;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.28, initialPage: 1000 * _basliklar.length);
    _initVeri();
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

  bool _adimGecerliMi() {
    if (_gercekIndex == 0 && _secilenProfil == null) return _hataGoster("Lütfen bir kullanım amacı seçin.");
    if (_gercekIndex == 2) {
      if (_lokasyonTercihi == null) return _hataGoster("Lütfen bir lokasyon esnekliği seçin.");
      if (_lokasyonTercihi == 'Nokta Atışı' && (secilenIl == null || secilenIlce == null)) {
        return _hataGoster("Lütfen İl ve İlçe seçimini tamamlayın.");
      }
    }
    if (_gercekIndex == 4 && (_ulasimVsDoga == null || _yeniVsFirsat == null || _siteVsApartman == null)) {
      return _hataGoster("Lütfen tüm yaşam tarzı tercihlerinizi belirleyin.");
    }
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

  String _fiyatFormat(double v) => "${v.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')} ₺";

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
                      child: Text("Akıllı Ev Önerisi", textAlign: TextAlign.center,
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
                  physics: const BouncingScrollPhysics(),
                  onPageChanged: (index) {
                    if (index % _basliklar.length > _gercekIndex && !_adimGecerliMi()) {
                      _pageController.animateToPage(_gercekIndex, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
                      return;
                    }
                    setState(() => _gercekIndex = index % _basliklar.length);
                  },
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
                                    maxLines: 1, softWrap: false,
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
                      child: SingleChildScrollView(
                        key: ValueKey<int>(_gercekIndex),
                        physics: const BouncingScrollPhysics(),
                        child: _buildIcerik(),
                      ),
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
                        onPressed: _gercekIndex == 0 ? () => Navigator.pop(context) : _oncekiAdim,
                        child: Text(_gercekIndex == 0 ? 'İptal' : 'Geri Dön', style: const TextStyle(fontSize: 15, color: Colors.white60)),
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
                          shadowColor: Colors.cyanAccent.withOpacity(0.4),
                        ),
                        // 💡 YAPAY ZEKA MOTORUNA VERİLERİ FIRLATTIĞIMIZ YER
                        // 💡 YAPAY ZEKA MOTORUNA VERİLERİ FIRLATTIĞIMIZ YER
                        onPressed: () {
                          if (_gercekIndex == _basliklar.length - 1) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EvOneriSonucSayfasi(
                                  kullaniciKriterleri: {
                                    'profil': _secilenProfil, // 💡 EKSİK OLAN BUYDU, EKLENDİ!
                                    'minButce': _butceAraligi.start,
                                    'maxButce': _butceAraligi.end,
                                    'il': secilenIl,
                                    'ilce': secilenIlce,
                                    'kredi': _krediyeUygunlukSart,
                                    'donanimlar': _secilenDonanimlar,
                                    'ulasimVsDoga': _ulasimVsDoga,
                                    'yeniVsFirsat': _yeniVsFirsat,
                                    'siteVsApartman': _siteVsApartman,
                                    'lokasyonTercihi': _lokasyonTercihi,
                                  },
                                ),
                              ),
                            );
                          } else {
                            if (!_adimGecerliMi()) return;
                            _sonrakiAdim();
                          }
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                _gercekIndex == _basliklar.length - 1 ? 'Eşleşmeleri Bul' : 'Devam Et',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(_gercekIndex == _basliklar.length - 1 ? Icons.auto_awesome : Icons.arrow_forward_ios, size: 16),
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
      case 0: return _buildAdim1Profil();
      case 1: return _buildAdim2Butce();
      case 2: return _buildAdim3Lokasyon();
      case 3: return _buildAdim4Donanim();
      case 4: return _buildAdim5YasamTarzi();
      case 5: return _buildAdim6Tamamla();
      default: return const SizedBox();
    }
  }

  Widget _buildAdim1Profil() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Amacınız Nedir?", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 8),
        Text("Yapay zeka önerilerini niyetinize göre optimize edecektir.", style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14)),
        const SizedBox(height: 24),
        _profilKarti('Aile Yuvası', 'Geniş, güvenli ve sakin bir aile evi arıyorum.', Icons.family_restroom),
        _profilKarti('Yatırımcı', 'Kira getirisi yüksek, değerlenecek fırsatlar.', Icons.trending_up),
        _profilKarti('Tek / Öğrenci', 'Kompakt, merkeze ve ulaşıma yakın dinamik bir yaşam.', Icons.person),
      ],
    );
  }

  Widget _profilKarti(String baslik, String altBaslik, IconData icon) {
    bool seciliMi = _secilenProfil == baslik;
    return GestureDetector(
      onTap: () => setState(() => _secilenProfil = baslik),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: seciliMi ? Colors.cyanAccent.withOpacity(0.15) : Colors.black.withOpacity(0.3),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: seciliMi ? Colors.cyanAccent : Colors.transparent, width: 2),
        ),
        child: Row(
          children: [
            Icon(icon, size: 40, color: seciliMi ? Colors.cyanAccent : Colors.white54),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(baslik, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: seciliMi ? Colors.cyanAccent : Colors.white)),
                  const SizedBox(height: 4),
                  Text(altBaslik, style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.6))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdim2Butce() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Finansal Sınırlar", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 8),
        Text("Aramak istediğiniz fiyat aralığını belirleyin.", style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14)),
        const SizedBox(height: 30),

        Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              "${_fiyatFormat(_butceAraligi.start)}  -  ${_fiyatFormat(_butceAraligi.end)}",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.cyanAccent, shadows: [Shadow(color: Colors.cyanAccent, blurRadius: 10)]),
            ),
          ),
        ),
        const SizedBox(height: 30),

        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: Colors.cyanAccent,
            inactiveTrackColor: Colors.white.withOpacity(0.1),
            thumbColor: Colors.white,
            overlayColor: Colors.cyanAccent.withOpacity(0.2),
            valueIndicatorColor: Colors.cyanAccent,
            valueIndicatorTextStyle: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
          child: RangeSlider(
            values: _butceAraligi,
            min: 1000000, max: 20000000, divisions: 190,
            labels: RangeLabels(_fiyatFormat(_butceAraligi.start), _fiyatFormat(_butceAraligi.end)),
            onChanged: (values) => setState(() => _butceAraligi = values),
          ),
        ),

        const SizedBox(height: 40),
        Container(
          decoration: BoxDecoration(color: Colors.black.withOpacity(0.3), borderRadius: BorderRadius.circular(20)),
          child: SwitchListTile(
            title: const Text('Sadece Krediye Uygun Evler', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
            subtitle: Text('Banka kredisi çekilebilen, tapusu sorunsuz evler', style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
            value: _krediyeUygunlukSart,
            activeColor: Colors.cyanAccent,
            secondary: const Icon(Icons.account_balance, color: Colors.cyanAccent),
            onChanged: (v) => setState(() => _krediyeUygunlukSart = v),
          ),
        ),
      ],
    );
  }

  Widget _buildAdim3Lokasyon() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Bölge Seçimi", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 8),
        Text("AI'a ne kadar özgürlük tanımak istersiniz?", style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14)),
        const SizedBox(height: 24),

        _lokasyonKarti('Yapay Zeka Karar Versin', 'Bütçeme ve yaşam tarzıma en uygun, potansiyeli yüksek tüm ilçeleri benim için analiz et.', Icons.auto_awesome),
        _lokasyonKarti('Nokta Atışı', 'Sadece benim seçeceğim bölgedeki evleri listele.', Icons.location_on),

        // 💡 DÜZELTME: Her iki seçenekte de alt menü açılır
        if (_lokasyonTercihi != null) ...[
          const SizedBox(height: 10),
          const Divider(color: Colors.white10),
          const SizedBox(height: 10),

          if (_veriYukleniyor)
            const Center(child: CircularProgressIndicator(color: Colors.cyanAccent))
          else ...[
            // 💡 İL SEÇİMİ: Yapay zekada "İsteğe Bağlı", Nokta Atışında normal görünür
            _buildMiniDropdown(
                _lokasyonTercihi == 'Yapay Zeka Karar Versin' ? 'Hangi İlde Arayalım? (İsteğe Bağlı)' : 'İl Seçin',
                iller,
                secilenIl,
                    (val) {
                  setState(() {
                    secilenIl = val;
                    secilenIlce = null; // İlçe sıfırlanır
                    ilceler = val != null ? _veriServisi.ilceleriGetir(val) : [];
                  });
                }
            ),

            // 💡 İLÇE SEÇİMİ: Sadece Nokta Atışı seçildiyse görünür! Yapay Zeka modunda ilçe sorulmaz.
            if (_lokasyonTercihi == 'Nokta Atışı' && ilceler.isNotEmpty)
              _buildMiniDropdown('İlçe Seçin', ilceler, secilenIlce, (val) {
                setState(() => secilenIlce = val);
              }),
          ]
        ]
      ],
    );
  }

  Widget _lokasyonKarti(String baslik, String altBaslik, IconData icon) {
    bool seciliMi = _lokasyonTercihi == baslik;
    return GestureDetector(
      onTap: () => setState(() => _lokasyonTercihi = baslik),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: seciliMi ? Colors.cyanAccent.withOpacity(0.15) : Colors.black.withOpacity(0.3),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: seciliMi ? Colors.cyanAccent : Colors.transparent, width: 2),
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: seciliMi ? Colors.cyanAccent : Colors.white54),
            const SizedBox(height: 12),
            Text(baslik, textAlign: TextAlign.center, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: seciliMi ? Colors.cyanAccent : Colors.white)),
            const SizedBox(height: 8),
            Text(altBaslik, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.6))),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniDropdown(String label, List<Map<String, dynamic>> items, String? value, Function(String?) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: items.any((e) => e['ad'].toString() == value) ? value : null,
        isExpanded: true,
        dropdownColor: const Color(0xFF24243E),
        style: const TextStyle(fontSize: 15, color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.cyanAccent.withOpacity(0.8)),
          filled: true, fillColor: Colors.black.withOpacity(0.4),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        ),
        items: items.map((e) => DropdownMenuItem<String>(value: e['ad'].toString(), child: Text(e['ad'].toString()))).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildAdim4Donanim() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Olmazsa Olmazlar", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 8),
        Text("Kesinlikle evde bulunmasını istediğiniz özellikleri seçin.", style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14)),
        const SizedBox(height: 24),

        Wrap(
          spacing: 10, runSpacing: 12,
          children: _tumDonanimlar.map((donanim) {
            bool seciliMi = _secilenDonanimlar.contains(donanim);
            return FilterChip(
              label: Text(donanim, style: TextStyle(fontWeight: FontWeight.bold, color: seciliMi ? Colors.black : Colors.white70)),
              selected: seciliMi,
              selectedColor: Colors.cyanAccent,
              backgroundColor: Colors.black.withOpacity(0.4),
              checkmarkColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: seciliMi ? Colors.cyanAccent : Colors.white24)),
              onSelected: (bool selected) {
                setState(() {
                  if (selected) _secilenDonanimlar.add(donanim);
                  else _secilenDonanimlar.remove(donanim);
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildAdim5YasamTarzi() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Öncelikleriniz", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 8),
        Text("Karar vermeniz gerekse hangisini tercih ederdiniz?", style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14)),
        const SizedBox(height: 30),

        _ikiliSecenek("🚉 Toplu Taşıma\n(Metro/Otobüs)", "🌲 Sakinlik\n(Doğa/İzole)", _ulasimVsDoga, (v) => setState(() => _ulasimVsDoga = v)),
        const Divider(color: Colors.white10, height: 30),

        _ikiliSecenek("✨ Sıfır Bina\n(Yeni Yapı)", "🛠️ Fırsat Ev\n(Eski ama Ucuz)", _yeniVsFirsat, (v) => setState(() => _yeniVsFirsat = v)),
        const Divider(color: Colors.white10, height: 30),

        _ikiliSecenek("🏊‍♂️ Site İçi\n(Havuz/Güvenlik)", "🏢 Standart Apt\n(Düşük Aidat)", _siteVsApartman, (v) => setState(() => _siteVsApartman = v)),
      ],
    );
  }

  Widget _ikiliSecenek(String sol, String sag, int? secilenDeger, Function(int) onSelect) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => onSelect(0),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              decoration: BoxDecoration(
                color: secilenDeger == 0 ? Colors.cyanAccent.withOpacity(0.15) : Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: secilenDeger == 0 ? Colors.cyanAccent : Colors.transparent, width: 1.5),
              ),
              child: Text(sol, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: secilenDeger == 0 ? Colors.cyanAccent : Colors.white70)),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            onTap: () => onSelect(1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              decoration: BoxDecoration(
                color: secilenDeger == 1 ? Colors.cyanAccent.withOpacity(0.15) : Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: secilenDeger == 1 ? Colors.cyanAccent : Colors.transparent, width: 1.5),
              ),
              child: Text(sag, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: secilenDeger == 1 ? Colors.cyanAccent : Colors.white70)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAdim6Tamamla() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.cyanAccent.withOpacity(0.1), shape: BoxShape.circle),
          child: const Icon(Icons.analytics, size: 80, color: Colors.cyanAccent),
        ),
        const SizedBox(height: 30),
        const Text('Profiliniz Hazır!', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 16),
        Text(
          'Girdiğiniz veriler yapay zeka motoruna aktarıldı. Binlerce ev taranarak size en uygun olanlar Eşleşme Skoru ile listelenecek.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: Colors.white.withOpacity(0.7), height: 1.5),
        ),
      ],
    );
  }
}
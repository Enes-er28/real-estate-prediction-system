import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
// 💡 ÇÖZÜM: latlong2 kütüphanesindeki Path sınıfını gizliyoruz ki Flutter'ın çizim aracıyla çakışmasın!
import 'package:latlong2/latlong.dart' hide Path;
import 'ev_temel_yapi_bilgileri.dart';
import 'ev_lokasyon_konum.dart';

class EvHaritaSayfasi extends StatefulWidget {
  const EvHaritaSayfasi({Key? key}) : super(key: key);

  @override
  State<EvHaritaSayfasi> createState() => _EvHaritaSayfasiState();
}

class _EvHaritaSayfasiState extends State<EvHaritaSayfasi> {
  List<Map<String, dynamic>> _emsalEvler = [];
  LatLng _merkezKonum = const LatLng(41.0082, 28.9784);
  bool _isLoading = true;

  bool _uyduModu = false;

  @override
  void initState() {
    super.initState();
    _emsalVerileriYukle();
  }

  Future<void> _emsalVerileriYukle() async {
    try {
      final veriServisi = VeriServisi();
      await veriServisi.csvYukle();

      final tumVeriler = veriServisi.tumVeriyiGetir();
      List<Map<String, dynamic>> filtrelenmis = [];

      for (var ev in tumVeriler) {
        if (ev['Il'] == EvVeriDeposu.secilenIl &&
            ev['Ilce'] == EvVeriDeposu.secilenIlce &&
            ev['Mahalle'] == EvVeriDeposu.secilenMahalle) {

          double? lat = double.tryParse(ev['Enlem']?.toString() ?? '');
          double? lng = double.tryParse(ev['Boylam']?.toString() ?? '');

          if (lat != null && lng != null) {
            ev['lat'] = lat;
            ev['lng'] = lng;
            ev['fiyat'] = ev['Fiyat'].toString();
            ev['m2'] = ev['Brut_m2'].toString();
            ev['yas'] = ev['Bina_Yasi_Num'].toString();
            ev['oda'] = "${ev['Oda_Sayisi']?.toString().replaceAll('.0','')}+${ev['Salon_Sayisi']?.toString().replaceAll('.0','')}";

            filtrelenmis.add(ev);
          }
        }
      }

      setState(() {
        _emsalEvler = filtrelenmis;

        // DEĞİŞİKLİK: Harita merkezini doğrudan detaydan gelen eve odaklıyoruz
        if (EvVeriDeposu.secilenEvLat != 0.0) {
          _merkezKonum = LatLng(EvVeriDeposu.secilenEvLat, EvVeriDeposu.secilenEvLng);
        } else if (_emsalEvler.isNotEmpty) {
          _merkezKonum = LatLng(_emsalEvler.first['lat'], _emsalEvler.first['lng']);
        }
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Harita Yükleme Hatası: $e");
      setState(() => _isLoading = false);
    }
  }

  void _emsalKarsilastirmaRaporunuAc(BuildContext context) {
    if (_emsalEvler.isEmpty) return;

    double toplamFiyat = 0, toplamM2 = 0, toplamYas = 0;
    int gecerliEvSayisi = 0;

    for (var ev in _emsalEvler) {
      String fiyatMetni = ev['fiyat'].toString();
      fiyatMetni = fiyatMetni.replaceAll('₺', '').trim();

      if (fiyatMetni.endsWith('.0')) {
        fiyatMetni = fiyatMetni.substring(0, fiyatMetni.length - 2);
      }
      String temizFiyat = fiyatMetni.replaceAll(RegExp(r'[^0-9]'), '');

      double? f = double.tryParse(temizFiyat);
      double? m2 = double.tryParse(ev['m2'].toString());
      double? yas = double.tryParse(ev['yas'].toString());

      if (f != null && m2 != null && yas != null) {
        if (f > 100000 && f < 500000000) {
          toplamFiyat += f;
          toplamM2 += m2;
          toplamYas += yas;
          gecerliEvSayisi++;
        }
      }
    }

    if (gecerliEvSayisi == 0) return;

    double ortFiyat = toplamFiyat / gecerliEvSayisi;
    double ortM2 = toplamM2 / gecerliEvSayisi;
    double ortYas = toplamYas / gecerliEvSayisi;

    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.70,
            decoration: BoxDecoration(
              color: const Color(0xFF14142B),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
              border: Border(top: BorderSide(color: Colors.cyanAccent.withOpacity(0.4), width: 2)),
            ),
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 16),
                  width: 50, height: 5,
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.3), borderRadius: BorderRadius.circular(10)),
                ),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.analytics_outlined, color: Colors.cyanAccent, size: 28),
                    SizedBox(width: 10),
                    Text("Emsal Analiz Raporu", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
                const SizedBox(height: 8),
                Text("${EvVeriDeposu.secilenMahalle} mahallesindeki $gecerliEvSayisi ev incelendi", style: TextStyle(color: Colors.white.withOpacity(0.6))),
                const Divider(height: 30, color: Colors.white10),

                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      _buildKarsilastirmaSatiri("M² Büyüklüğü", EvVeriDeposu.brutM2, ortM2, "m²", true),
                      _buildKarsilastirmaSatiri("Bina Yaşı", EvVeriDeposu.binaYasiNum, ortYas, "Yıl", false),
                      _buildFiyatKarsilastirmaSatiri(ortFiyat),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
    );
  }

  Widget _buildKarsilastirmaSatiri(String baslik, double senin, double ortalama, String birim, bool buyukIyidir) {
    double fark = senin - ortalama;
    bool senDahaIyi = buyukIyidir ? fark > 0 : fark < 0;

    Color renk = fark == 0 ? Colors.cyanAccent : (senDahaIyi ? Colors.greenAccent : Colors.redAccent);
    String mesaj = fark == 0
        ? "Bölge ortalaması ile birebir aynı."
        : (senDahaIyi ? "Bölge ortalamasından daha avantajlı." : "Bölge ortalamasının gerisinde.");

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: renk.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: renk.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(baslik, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Senin Evin", style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
                  const SizedBox(height: 4),
                  Text("${senin.toStringAsFixed(0)} $birim", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: renk)),
                ],
              ),
              Icon(Icons.compare_arrows, color: Colors.white.withOpacity(0.3), size: 30),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("Bölge Ort.", style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12)),
                  const SizedBox(height: 4),
                  Text("${ortalama.toStringAsFixed(0)} $birim", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.white)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(height: 1, color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 12),
          Text(mesaj, style: TextStyle(color: renk, fontSize: 13, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }

  Widget _buildFiyatKarsilastirmaSatiri(double ortalamaFiyat) {
    String f(double v) => "${v.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')} ₺";

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.cyanAccent.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.cyanAccent.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.trending_up, color: Colors.cyanAccent),
              SizedBox(width: 8),
              Text("Bölgesel Fiyat Trendi", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
            ],
          ),
          const SizedBox(height: 12),
          Text("Haritadaki diğer emsal evlerin ortalama satış fiyatı:", style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
          const SizedBox(height: 12),
          Text(f(ortalamaFiyat), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 26, color: Colors.cyanAccent, shadows: [Shadow(color: Colors.cyanAccent, blurRadius: 10)])),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Bölge Emsalleri", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.0)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color(0xFF0F0C29).withOpacity(0.85),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (!_isLoading && _emsalEvler.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.analytics_outlined, size: 28, color: Colors.cyanAccent),
              onPressed: () => _emsalKarsilastirmaRaporunuAc(context),
              tooltip: 'Emsal Karşılaştırma Analizi',
            ),
        ],
      ),
      body: _isLoading
          ? Container(
        color: const Color(0xFF14142B),
        child: const Center(child: CircularProgressIndicator(color: Colors.cyanAccent)),
      )
          : _emsalEvler.isEmpty
          ? _buildBosDurum()
          : FlutterMap(
        options: MapOptions(
          initialCenter: _merkezKonum,
          initialZoom: 16.0,
        ),
        children: [
          TileLayer(
            urlTemplate: _uyduModu
                ? 'https://mt1.google.com/vt/lyrs=y&x={x}&y={y}&z={z}'
                : 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png',
            subdomains: const ['a', 'b', 'c', 'd'],
            userAgentPackageName: 'com.padisahim.evtahmin',
          ),

          // 🌟 SİHİRLİ MATEMATİĞİN OLDUĞU YER
      MarkerLayer(
        markers: [ // 💡 1. Köşeli parantezi burada açtık

          // 1. DİĞER EMSAL EVLER (Başına ... koyarak listeyi bu ana listenin içine yayıyoruz)
          ..._emsalEvler.map((ev) {
            // Eğer bu ev bizim seçtiğimiz evle aynı koordinattaysa emsal listesinde gösterme (üst üste binmesin)
            if (ev['lat'] == EvVeriDeposu.secilenEvLat && ev['lng'] == EvVeriDeposu.secilenEvLng) {
              return const Marker(point: LatLng(0, 0), child: SizedBox());
            }
            return Marker(
              point: LatLng(ev['lat'], ev['lng']),
              width: 120,
              height: 120,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Transform.translate(
                    offset: const Offset(0, -25),
                    child: GestureDetector(
                      onTap: () => _emsalTumDetaylariGoster(context, ev),
                      child: _buildFiyatMarker(ev['fiyat'], isMainHome: false),
                    ),
                  ),
                ],
              ),
            );
          }).toList(), // Buradaki virgüle dikkat

          // 2. SENİN SEÇTİĞİN EV (ÖZEL MARKER)
          Marker(
            point: LatLng(EvVeriDeposu.secilenEvLat, EvVeriDeposu.secilenEvLng),
            width: 140,
            height: 140,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Transform.translate(
                  offset: const Offset(0, -30),
                  // 💡 İŞTE BURAYA GESTURE DETECTOR GELDİ!
                  child: GestureDetector(
                    onTap: () {
                      // Detay penceresinin formatına uygun olması için veriyi hazırlıyoruz
                      var kendiEvimiz = Map<String, dynamic>.from(EvVeriDeposu.secilenEvTumVerisi);
                      kendiEvimiz['fiyat'] = EvVeriDeposu.secilenEvFiyat;
                      kendiEvimiz['oda'] = "${kendiEvimiz['Oda_Sayisi']?.toString().replaceAll('.0','')} + ${kendiEvimiz['Salon_Sayisi']?.toString().replaceAll('.0','')}";

                      // Ve detay penceresini açıyoruz!
                      _emsalTumDetaylariGoster(context, kendiEvimiz);
                    },
                    child: _buildFiyatMarker(EvVeriDeposu.secilenEvFiyat.toString(), isMainHome: true),
                  ),
                ),
              ],
            ),
          ),
        ], // 💡 1. MarkerLayer'ın 'markers' dizisini kapattık
      ), // 💡 2. MarkerLayer'ı kapattık

        ], // 🌟 EKSİK OLAN 1: FlutterMap'in 'children' dizisini kapattık
      ), // 🌟 EKSİK OLAN 2: FlutterMap'i kapattık (Yani Scaffold'un body kısmı bitti!)

// Şimdi Scaffold'un buton kısmına güvenle geçebiliriz:
      floatingActionButton: (!_isLoading && _emsalEvler.isNotEmpty)
          ? FloatingActionButton.extended(
        backgroundColor: Colors.cyanAccent,
        foregroundColor: Colors.black,
        onPressed: () {
          setState(() {
            _uyduModu = !_uyduModu;
          });
        },
        icon: Icon(_uyduModu ? Icons.map_outlined : Icons.satellite_alt_outlined, size: 22),
        label: Text(_uyduModu ? "Sokak Haritası" : "Uydu Görünümü", style: const TextStyle(fontWeight: FontWeight.bold)),
        elevation: 8,
      )
          : null,
    ); // Scaffold'u kapatan parantez
  } // build metodunu kapatan süslü parantez


  // 💡 FİYAT ETİKETİ ÇİZİMİ
  // 💡 FİYAT ETİKETİ ÇİZİMİ VE BİNLİK FORMATLAMA
  Widget _buildFiyatMarker(String fiyatMetni, {required bool isMainHome}) {
    String formatliFiyat = fiyatMetni;

    // 1. Önce '₺' ve boşlukları temizleyelim
    String temizFiyat = fiyatMetni.replaceAll('₺', '').trim();

    // 2. Eğer sayının sonunda ".0" gibi ondalık bir kısım varsa sadece tam sayı kısmını alalım
    if (temizFiyat.contains('.')) {
      temizFiyat = temizFiyat.split('.').first;
    }

    // 3. Sadece rakamları bırakarak güvenli bir çeviri yapalım
    temizFiyat = temizFiyat.replaceAll(RegExp(r'[^0-9]'), '');

    // 4. Metni tam sayıya çevirip Regex ile 3'lü gruplar hâlinde noktalandıralım
    int? gercekSayi = int.tryParse(temizFiyat);
    if (gercekSayi != null) {
      // İşte o sihirli formül: Her 3 rakamda bir araya nokta koyar
      formatliFiyat = "${gercekSayi.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')} ₺";
    } else {
      // Eğer çevrilemezse eski hâlini korusun
      formatliFiyat = fiyatMetni.contains('₺') ? fiyatMetni : "$fiyatMetni ₺";
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isMainHome)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            margin: const EdgeInsets.only(bottom: 2),
            decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(5)),
            child: const Text("SENİN EVİN", style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
          ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isMainHome ? const Color(0xFFD32F2F) : const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: isMainHome ? Colors.white : Colors.cyanAccent, width: 2),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 5)],
          ),
          child: Text(
              formatliFiyat, // 💡 Formatlanmış tertemiz fiyatı buraya verdik!
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)
          ),
        ),
        ClipPath(
          clipper: _TriangleClipper(),
          child: Container(
            color: isMainHome ? Colors.white : Colors.cyanAccent,
            width: 14, height: 8,
          ),
        ),
      ],
    );
  }
  String _degerYaz(dynamic v, String ek) {
    if (v == null || v.toString() == 'null' || v.toString() == '0.0' || v.toString() == '0') return "Bilinmiyor";
    return "${v.toString().replaceAll('.0', '')} $ek";
  }

  String _varYok(dynamic v) => (v == 1.0 || v == 1 || v == '1' || v == true) ? "Var" : "Yok";

  void _emsalTumDetaylariGoster(BuildContext context, Map<String, dynamic> ev) {
    String fiyatMetni = ev['fiyat'].toString();
    String formatliFiyat = fiyatMetni;

    double? gercekSayi = double.tryParse(fiyatMetni.replaceAll(' ₺', '').replaceAll('₺', '').trim());
    if (gercekSayi != null) {
      formatliFiyat = "${gercekSayi.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')} ₺";
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.85,
          margin: const EdgeInsets.only(top: 20),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            border: Border(top: BorderSide(color: Colors.cyanAccent.withOpacity(0.5), width: 2)),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.8), blurRadius: 20)],
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.white.withOpacity(0.3), borderRadius: BorderRadius.circular(10))),
              const SizedBox(height: 16),

              Text("${ev['Ilce'] ?? ''} / ${ev['Mahalle'] ?? ''}", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: Colors.cyanAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(15)),
                child: Text(formatliFiyat, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.cyanAccent)),
              ),
              const SizedBox(height: 16),
              Container(height: 1, color: Colors.white.withOpacity(0.1)),

              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(24),
                  children: [
                    _kategoriBasligi(Icons.apartment, "Temel Bilgiler"),
                    _bilgiSatiri("Brüt / Net m²", "${_degerYaz(ev['Brut_m2'], '')} / ${_degerYaz(ev['Net_m2'], 'm²')}"),
                    _bilgiSatiri("Oda Sayısı", "${ev['oda']}"),
                    _bilgiSatiri("Bina Yaşı", _degerYaz(ev['Bina_Yasi_Num'], "Yıl")),
                    _bilgiSatiri("Bulunduğu Kat", "${_degerYaz(ev['Bulundugu_Kat_Num'], '. Kat')} / ${_degerYaz(ev['Toplam_Kat_Num'], 'Katlı')}"),
                    _bilgiSatiri("Isınma Tipi", ev['Isinma_Tipi']?.toString() ?? "Bilinmiyor"),
                    _bilgiSatiri("Krediye Uygun mu?", ev['Krediye_Uygunluk'] == 1.0 ? "Evet, Uygun" : "Hayır"),
                    _bilgiSatiri("Aidat", _degerYaz(ev['Aidat'], "₺")),
                    const SizedBox(height: 24),

                    _kategoriBasligi(Icons.weekend, "Donanım & Özellikler"),
                    _bilgiSatiri("Asansör", _varYok(ev['Asansor'])),
                    _bilgiSatiri("Yüzme Havuzu", _varYok(ev['Yuzme_Havuzu'])),
                    _bilgiSatiri("Otopark", _varYok(ev['Kapali_Otopark'] ?? ev['Otopark'])),
                    _bilgiSatiri("7/24 Güvenlik", _varYok(ev['Guvenlik_24_Saat'])),
                    _bilgiSatiri("Balkon / Teras", _varYok(ev['Balkon_Teras'])),
                    _bilgiSatiri("Ebeveyn Banyosu", _varYok(ev['Ebeveyn_Banyosu'])),
                    const SizedBox(height: 24),

                    _kategoriBasligi(Icons.directions_transit, "Çevre & Ulaşım"),
                    _bilgiSatiri("Metro / Tramvay", _degerYaz(ev['Metro_m'], "metre")),
                    _bilgiSatiri("Otobüs Durağı", _degerYaz(ev['Durak_m'], "metre")),
                    _bilgiSatiri("En Yakın AVM", _degerYaz(ev['AVM_m'], "metre")),
                    _bilgiSatiri("En Yakın Hastane", _degerYaz(ev['Hastane_m'], "metre")),
                    const SizedBox(height: 20),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.cyanAccent,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      elevation: 5,
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Kapat", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              )
            ],
          ),
        );
      },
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

  Widget _buildBosDurum() {
    return Container(
      color: const Color(0xFF14142B),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.map_outlined, size: 80, color: Colors.white.withOpacity(0.2)),
            const SizedBox(height: 24),
            Text("Bu mahallede kayıtlı emsal ev bulunamadı.", style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

class _TriangleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(size.width, 0.0);
    path.lineTo(size.width / 2, size.height);
    path.close();
    return path;
  }
  @override
  bool shouldReclip(_TriangleClipper oldClipper) => false;
}
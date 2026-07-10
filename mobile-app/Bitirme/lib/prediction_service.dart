import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:flutter/foundation.dart';

// 🔹 Tahmin Analiz Sonuç Modeli
class PredictionAnalysis {
  final double finalPrice;
  final double bazFiyat;
  final Map<String, double> pozitifEtkiler;
  final Map<String, double> negatifEtkiler;
  final double netFark;

  PredictionAnalysis({
    required this.finalPrice,
    required this.bazFiyat,
    required this.pozitifEtkiler,
    required this.negatifEtkiler,
    required this.netFark,
  });
}

// 🔹 Araç Fiyat Tahmin Servisi
class CarPricePredictionService {
  Interpreter? _interpreter;
  Map<String, dynamic>? _config;

  // 🔹 Model ve config yükleme
  Future<void> loadModel() async {
    try {
      _interpreter =
      await Interpreter.fromAsset('assets/car_price_model_v5.tflite');
      String jsonString = await rootBundle.loadString(
          'assets/car_app_config.json');
      _config = json.decode(jsonString);
    } catch (e) {
      print("❌ Model yükleme hatası: $e");
    }
  }

  // 🔹 String normalize etme (trim + tek boşluk + büyük harf)
  String normalize(String s) {
    return s
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ')
        .toUpperCase();
  }

  Future<PredictionAnalysis> predictDetailedPrice({
    required String marka,
    required String seri,
    required String model,
    required int yil,
    required int kilometre,
    required String renk,
    required List<int> parcalarIndices,
  }) async {
    if (_interpreter == null || _config == null) throw Exception(
        "Sistem hazır değil");

    double yas = (2025 - yil).toDouble();

    // GRUP_ID oluştur
    String grupId = "$marka|$seri|$model|${yas.toStringAsFixed(1)}";

    // Case-insensitive arama
    Map<String, dynamic> bazFiyatlar = _config!['baz_fiyatlar'];
    String? matchedKey = bazFiyatlar.keys.firstWhere(
          (k) => k.toLowerCase() == grupId.toLowerCase(),
      orElse: () => "",
    );

    bool bazFiyatVar = matchedKey.isNotEmpty;
    double bazFiyat = bazFiyatVar
        ? bazFiyatlar[matchedKey].toDouble()
        : _config!['global_mean'].toDouble();

    debugPrint("══════════════════════════════════════");
    debugPrint("📌 GRUP_ID        → $grupId");
    debugPrint("📌 Baz Fiyat Var mı? → $bazFiyatVar");
    debugPrint("📌 Çekilen Baz Fiyat → ${bazFiyatVar
        ? bazFiyatlar[matchedKey]
        : 'null'}");
    debugPrint("📌 Global Mean      → ${_config!['global_mean']}");
    debugPrint(
        bazFiyatVar ? "✅ Bulundu" : "❌ BULUNAMADI → fallback kullanılacak");
    debugPrint("══════════════════════════════════════");

    Map<String, double> pozitifEtkiler = {};
    Map<String, double> negatifEtkiler = {};

    // 1. DİYAGRAM SIRALAMASIYLA EŞLEŞME
    final Map<int, String> diyagramEslesmesi = {
      0: "Ön Tampon", 1: "Motor Kaputu", 2: "Ön Cam", 3: "Tavan",
      4: "Arka Cam", 5: "Arka Kaput (Bagaj)", 6: "Arka Tampon",
      7: "Sağ Ön Kapı", 8: "Sağ Arka Kapı", 9: "Sağ Arka Çamurluk",
      10: "Sağ Ön Çamurluk", 11: "Sol Ön Çamurluk", 12: "Sol Arka Çamurluk",
      13: "Sol Arka Kapı", 14: "Sol Ön Kapı",
    };

    // 2. Kilometre ve Yaş Analizi
    double beklenenKm = yas * 15000;
    if (kilometre < beklenenKm) {
      pozitifEtkiler["Düşük Kilometre Avantajı"] =
          (beklenenKm - kilometre) * (bazFiyat * 0.0000008);
    } else if (kilometre > beklenenKm + 20000) {
      negatifEtkiler["Yüksek Kilometre Kaybı"] =
          (kilometre - beklenenKm) * (bazFiyat * 0.0000004);
    }
    if (yas <= 5) {
      pozitifEtkiler["Genç Araç Avantajı"] = bazFiyat * 0.02 * (6 - yas);
    }

    // 3. Hasar Analizi
    double toplamHasarSkoru = 0.0;
    Map<String, dynamic> weights = _config!['weights'];
    for (int i = 0; i < parcalarIndices.length; i++) {
      int durum = parcalarIndices[i];
      if (durum == 0) continue;
      String? parcaAdi = diyagramEslesmesi[i];
      if (parcaAdi == null || parcaAdi.contains("Cam")) continue;

      double score = (durum == 2) ? 1.0 : 0.30;
      double weight = (weights[parcaAdi] ?? 1.0).toDouble();
      toplamHasarSkoru += (score * weight);
      negatifEtkiler[parcaAdi] = (bazFiyat * 0.032) * weight * score;
    }

    // 4. Tahmin
    double logBazFiyat = log(bazFiyat + 1);
    List<dynamic> renkler = _config!['renkler'];
    double renkIdx = renkler.indexOf(renk).toDouble();
    if (renkIdx == -1) renkIdx = 0;

    List<double> input = [
      kilometre.toDouble(),
      yas,
      logBazFiyat,
      renkIdx,
      toplamHasarSkoru
    ];
    List<dynamic> mins = _config!['scaler']['min'];
    List<dynamic> maxs = _config!['scaler']['max'];
    List<double> scaledInput = List.generate(
        5, (i) => (input[i] - mins[i]) / (maxs[i] - mins[i]));

    var output = List.filled(1, List.filled(1, 0.0)).reshape([1, 1]);
    _interpreter!.run([scaledInput], output);
    double finalPrice = exp(output[0][0]) - 1;

    // 5. DENGELEME
    double hesaplananToplam = bazFiyat;
    pozitifEtkiler.values.forEach((v) => hesaplananToplam += v);
    negatifEtkiler.values.forEach((v) => hesaplananToplam -= v);

    double fark = finalPrice - hesaplananToplam;
    if (fark > 100)
      pozitifEtkiler["Piyasa Trendi/Model Etkisi"] = fark;
    else if (fark < -100) negatifEtkiler["Piyasa Düzeltmesi"] = fark.abs();

    return PredictionAnalysis(
      finalPrice: finalPrice,
      bazFiyat: bazFiyat,
      pozitifEtkiler: pozitifEtkiler,
      negatifEtkiler: negatifEtkiler,
      netFark: finalPrice - bazFiyat,
    );
  }
}
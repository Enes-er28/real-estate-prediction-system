import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

/// 🔹 JSON’daki 1 araç modelini temsil eder
class CarData {
  final String marka;
  final String seri;
  final String model;

  final int avgPrice;
  final int minPrice;
  final int maxPrice;
  final int avgKm;

  final List<int> years;
  final List<String> fuelTypes;
  final List<String> bodyTypes;
  final List<String> gearboxes; // 🔥 ŞANZIMAN
  final List<double> engineSizes; // 🔧 MOTOR HACMİ
  final String? model3D;

  CarData({
    required this.marka,
    required this.seri,
    required this.model,
    required this.avgPrice,
    required this.minPrice,
    required this.maxPrice,
    required this.avgKm,
    required this.years,
    required this.fuelTypes,
    required this.bodyTypes,
    required this.gearboxes,
    required this.engineSizes,
    required this.model3D,
  });

  factory CarData.fromJson(Map<String, dynamic> json) {
    return CarData(
      marka: json['marka']?.toString() ?? '',
      seri: json['seri']?.toString() ?? '',
      model: json['model']?.toString() ?? '',

      avgPrice: int.tryParse(json['avg_price']?.toString() ?? '0') ?? 0,
      minPrice: int.tryParse(json['min_price']?.toString() ?? '0') ?? 0,
      maxPrice: int.tryParse(json['max_price']?.toString() ?? '0') ?? 0,
      avgKm: int.tryParse(json['avg_km']?.toString() ?? '0') ?? 0,

      /// 📅 Yıllar
      years: json['years'] == null
          ? <int>[]
          : List<int>.from(json['years']),

      /// ⛽ Yakıt
      fuelTypes: json['fuel_types'] == null
          ? <String>[]
          : List<String>.from(json['fuel_types']),

      /// 🚙 Kasa
      bodyTypes: json['body_types'] == null
          ? <String>[]
          : List<String>.from(json['body_types']),

      /// ⚙️ Şanzıman
      gearboxes: json['gearboxes'] == null
          ? <String>[]
          : List<String>.from(json['gearboxes']),

      /// 🔧 Motor hacimleri (1.4, 1.6 vs)
      engineSizes: json['engine_sizes'] == null
          ? <double>[]
          : (json['engine_sizes'] as List)
          .where((e) => e != null)
          .map((e) => (e as num).toDouble())
          .toList(),

      /// 3D
      model3D: json['model_3d'],

    );
  }
}

/// 🔹 Araç filtreleme motoru
class ArabaOneriIslem {
  static List<CarData>? _cache;

  /// 📦 JSON sadece 1 kere okunur
  static Future<List<CarData>> _jsonOku() async {
    if (_cache != null) return _cache!;

    try {
      final rawJson =
      await rootBundle.loadString("assets/araba_oneri.json");

      final List decoded = json.decode(rawJson);
      _cache = decoded.map((e) => CarData.fromJson(e)).toList();

      debugPrint("[OK] JSON yüklendi → ${_cache!.length} araç");
      return _cache!;
    } catch (e) {
      debugPrint("[HATA] JSON okunamadı: $e");
      return [];
    }
  }

  /// 🔥 TÜM FİLTRELER (ŞANZIMAN DAHİL)
  static Future<List<CarData>> filtreliListeGetir({
    required RangeValues budgetRange,
    required RangeValues yearRange,
    required RangeValues kmRange,

    required List<String> selectedFuelTypes,
    required List<String> selectedBodyTypes,
    required List<String> selectedGearboxes,
    required List<double> selectedEngineSizes,
  }) async {
    final liste = await _jsonOku();

    return liste.where((car) {
      /// 💰 Bütçe → aralıkla kesişiyor mu?
      final budgetOk =
          car.maxPrice >= budgetRange.start &&
              car.minPrice <= budgetRange.end;

      /// 🚗 KM
      final kmOk = car.avgKm <= kmRange.end;

      /// 📅 Yıl
      final yearOk = car.years.isEmpty
          ? true
          : car.years.any(
            (y) => y >= yearRange.start && y <= yearRange.end,
      );

      /// ⛽ Yakıt
      final fuelOk = selectedFuelTypes.isEmpty
          ? true
          : car.fuelTypes.any(selectedFuelTypes.contains);

      /// 🚙 Kasa
      final bodyOk = selectedBodyTypes.isEmpty
          ? true
          : car.bodyTypes.any(selectedBodyTypes.contains);

      /// ⚙️ Şanzıman
      final gearboxOk = selectedGearboxes.isEmpty
          ? true
          : car.gearboxes.any(selectedGearboxes.contains);

      /// 🔧 Motor hacmi
      final engineOk = selectedEngineSizes.isEmpty
          ? true
          : car.engineSizes.any(selectedEngineSizes.contains);

      return budgetOk &&
          kmOk &&
          yearOk &&
          fuelOk &&
          bodyOk &&
          gearboxOk &&
          engineOk;
    }).toList();
  }
}

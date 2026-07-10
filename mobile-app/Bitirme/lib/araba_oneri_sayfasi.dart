import 'package:flutter/material.dart';
import 'araba_oner_islem.dart';
import 'araba_ayrinti.dart';

class ArabaOneriSayfasi extends StatefulWidget {
  final VoidCallback? toggleTheme; // Tema değişikliği için opsiyonel callback

  const ArabaOneriSayfasi({super.key, this.toggleTheme});

  @override
  State<ArabaOneriSayfasi> createState() => _ArabaOneriSayfasiState();
}

class _ArabaOneriSayfasiState extends State<ArabaOneriSayfasi> {
  RangeValues _budgetRange = const RangeValues(500000, 3000000);
  RangeValues _yearRange = const RangeValues(2005, 2024);
  RangeValues _kmRange = const RangeValues(0, 300000); // Kilometre aralığı başlangıcı

  final List<String> _fuelOptions = ["Benzin", "Dizel", "Hibrit", "Elektrik"];
  final List<String> _bodyOptions = ["Sedan", "Hatchback", "SUV", "Station"];
  final List<String> _gearboxOptions = ["Manuel", "Otomatik"];
  final List<double> _engineOptions = [1.0, 1.3, 1.4, 1.6, 2.0];

  final List<String> _selectedFuels = [];
  final List<String> _selectedBodies = [];
  final List<String> _selectedGearboxes = [];
  final List<double> _selectedEngines = [];

  List<CarData> _sonuclar = [];
  bool _isFilterVisible = false;

  /// 🔥 ORTAK SLIDER THEME (Karanlık Mod Uyumlu)
  Widget themedRangeSlider({
    required RangeValues values,
    required double min,
    required double max,
    required Function(RangeValues) onChanged,
    required bool isDarkMode,
  }) {
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        activeTrackColor: isDarkMode ? Colors.white : Colors.black,
        inactiveTrackColor: isDarkMode ? Colors.grey[800] : Colors.grey[300],
        thumbColor: isDarkMode ? Colors.white : Colors.black,
        overlayColor: (isDarkMode ? Colors.white : Colors.black).withOpacity(0.15),
        rangeThumbShape: const RoundRangeSliderThumbShape(enabledThumbRadius: 10),
        trackHeight: 4,
      ),
      child: RangeSlider(
        min: min,
        max: max,
        values: values,
        onChanged: onChanged,
      ),
    );
  }

  void _filtrele() async {
    final sonuc = await ArabaOneriIslem.filtreliListeGetir(
      budgetRange: _budgetRange,
      yearRange: _yearRange,
      kmRange: _kmRange,
      selectedFuelTypes: _selectedFuels,
      selectedBodyTypes: _selectedBodies,
      selectedGearboxes: _selectedGearboxes,
      selectedEngineSizes: _selectedEngines,
    );

    if (mounted) {
      setState(() => _sonuclar = sonuc);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _showFilterModal();
      }
    });
  }

  /// 🔹 Modal Açma
  void _showFilterModal() {
    setState(() => _isFilterVisible = true);
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (context, modalSetState) => Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Bütçe: ${_budgetRange.start.toInt()} - ${_budgetRange.end.toInt()} ₺",
                  style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
                ),
                themedRangeSlider(
                  min: 0,
                  max: 5000000,
                  values: _budgetRange,
                  isDarkMode: isDarkMode,
                  onChanged: (v) => modalSetState(() => _budgetRange = v),
                ),
                Text(
                  "Yıl: ${_yearRange.start.toInt()} - ${_yearRange.end.toInt()}",
                  style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
                ),
                themedRangeSlider(
                  min: 1995,
                  max: 2025,
                  values: _yearRange,
                  isDarkMode: isDarkMode,
                  onChanged: (v) => modalSetState(() => _yearRange = v),
                ),
                Text(
                  "KM: ${_kmRange.start.toInt()} - ${_kmRange.end.toInt()}",
                  style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
                ),
                themedRangeSlider(
                  min: 0,
                  max: 500000,
                  values: _kmRange,
                  isDarkMode: isDarkMode,
                  onChanged: (v) => modalSetState(() => _kmRange = v),
                ),
                const SizedBox(height: 10),
                _chipGroupString("Yakıt Türü", _fuelOptions, _selectedFuels, modalSetState, isDarkMode),
                _chipGroupString("Kasa Türü", _bodyOptions, _selectedBodies, modalSetState, isDarkMode),
                _chipGroupString("Şanzıman Türü", _gearboxOptions, _selectedGearboxes, modalSetState, isDarkMode),
                _chipGroupDouble("Motor Hacmi", _engineOptions, _selectedEngines, modalSetState, isDarkMode),
                const SizedBox(height: 20),
                Center(
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDarkMode ? Colors.white : Colors.black,
                        foregroundColor: isDarkMode ? Colors.black : Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      onPressed: () {
                        _filtrele();
                        Navigator.pop(context);
                        setState(() => _isFilterVisible = false);
                      },
                      child: const Text("Sonuçları Göster", style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    ).whenComplete(() {
      if (mounted) {
        setState(() => _isFilterVisible = false);
      }
    });
  }

  /// 🔹 CHIP GRUPLARI (Karanlık Mod Uyumlu)
  Widget _chipGroupString(String title, List<String> options, List<String> selected, StateSetter modalSetState, bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: isDarkMode ? Colors.white : Colors.black)),
        Wrap(
          spacing: 8,
          children: options.map((e) {
            return FilterChip(
              label: Text(e),
              selected: selected.contains(e),
              selectedColor: isDarkMode ? Colors.white : Colors.black,
              checkmarkColor: isDarkMode ? Colors.black : Colors.white,
              labelStyle: TextStyle(color: selected.contains(e) ? (isDarkMode ? Colors.black : Colors.white) : (isDarkMode ? Colors.white70 : Colors.black87)),
              onSelected: (v) => modalSetState(() {
                v ? selected.add(e) : selected.remove(e);
              }),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _chipGroupDouble(String title, List<double> options, List<double> selected, StateSetter modalSetState, bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: isDarkMode ? Colors.white : Colors.black)),
        Wrap(
          spacing: 8,
          children: options.map((e) {
            return FilterChip(
              label: Text(e.toStringAsFixed(1)),
              selected: selected.contains(e),
              selectedColor: isDarkMode ? Colors.white : Colors.black,
              checkmarkColor: isDarkMode ? Colors.black : Colors.white,
              labelStyle: TextStyle(color: selected.contains(e) ? (isDarkMode ? Colors.black : Colors.white) : (isDarkMode ? Colors.white70 : Colors.black87)),
              onSelected: (v) => modalSetState(() {
                v ? selected.add(e) : selected.remove(e);
              }),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        title: const Text("Araç Önerileri"),
        backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        foregroundColor: isDarkMode ? Colors.white : Colors.black,
        elevation: 0,
      ),
      body: Column(
        children: [
          if (!_isFilterVisible)
            Padding(
              padding: const EdgeInsets.all(16),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDarkMode ? Colors.white : Colors.black,
                  foregroundColor: isDarkMode ? Colors.black : Colors.white,
                ),
                onPressed: _showFilterModal,
                child: const Text("Filtreleri Düzenle"),
              ),
            ),
          Expanded(
            child: _sonuclar.isEmpty
                ? Center(child: Text("Uygun araç bulunamadı", style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black54)))
                : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _sonuclar.length,
              itemBuilder: (c, i) {
                final car = _sonuclar[i];
                return Card(
                  elevation: 3,
                  color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
                  surfaceTintColor: isDarkMode ? Colors.transparent : Colors.white,
                  margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: isDarkMode ? Colors.grey[800]! : Colors.grey.shade300,
                      width: 1.5,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ArabaAyrintiSayfasi(car: car, toggleTheme: widget.toggleTheme ?? (){}),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: ListTile(
                        title: Text(
                          "${car.marka} ${car.seri} ${car.model}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: isDarkMode ? Colors.white : Colors.black,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            "₺${car.minPrice} - ₺${car.maxPrice}\n"
                                "KM: ${car.avgKm}\n"
                                "Motor: ${car.engineSizes.join(", ")}\n"
                                "Şanzıman: ${car.gearboxes.join(", ")}",
                            style: TextStyle(
                              height: 1.5,
                              color: isDarkMode ? Colors.white60 : Colors.black87,
                            ),
                          ),
                        ),
                        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: isDarkMode ? Colors.white54 : Colors.grey),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
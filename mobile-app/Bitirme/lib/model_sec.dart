import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'diyagram.dart';

class ModelSecSayfasi extends StatefulWidget {
  final String marka; // Örn: "Audi"
  const ModelSecSayfasi({super.key, required this.marka});

  @override
  State<ModelSecSayfasi> createState() => _ModelSecSayfasiState();
}

class _ModelSecSayfasiState extends State<ModelSecSayfasi> {
  List<dynamic> _allData = [];
  List<String> _seriListesi = [];
  List<String> _modelListesi = [];
  List<String> _renkListesi = [];
  List<int> _yilListesi = [];

  String? secilenSeri;
  String? secilenModel;
  String? secilenRenk;
  int? secilenYil;

  final TextEditingController _kmController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadJsonData();
  }

  // 1. JSON verisini assets'ten yükle
  Future<void> _loadJsonData() async {
    try {
      final String response = await rootBundle.loadString('assets/araba_oneri.json');
      final data = await json.decode(response) as List<dynamic>;

      setState(() {
        // Sadece seçilen markaya ait verileri filtrele
        _allData = data.where((item) =>
        item['marka'].toString().toLowerCase() == widget.marka.toLowerCase()
        ).toList();

        // Seri listesini oluştur
        _seriListesi = _allData.map((e) => e['seri'].toString()).toSet().toList();
        _seriListesi.sort();

        _isLoading = false;
      });

      if (_seriListesi.isEmpty) {
        _showError("${widget.marka} için veri bulunamadı.");
      }
    } catch (e) {
      _showError("Veri yükleme hatası: $e");
    }
  }

  // 2. Seri seçilince Modelleri filtrele
  void _onSeriChanged(String? seri) {
    setState(() {
      secilenSeri = seri;
      secilenModel = null;
      secilenRenk = null;
      secilenYil = null;

      _modelListesi = _allData
          .where((item) => item['seri'] == seri)
          .map((e) => e['model'].toString())
          .toSet()
          .toList();
      _modelListesi.sort();
    });
  }

  // 3. Model seçilince Renk ve Yılları filtrele
  void _onModelChanged(String? model) {
    setState(() {
      secilenModel = model;
      secilenRenk = null;
      secilenYil = null;

      final matchingItem = _allData.firstWhere(
              (item) => item['seri'] == secilenSeri && item['model'] == model
      );

      _renkListesi = List<String>.from(matchingItem['colors']);
      _yilListesi = List<int>.from(matchingItem['years']);
      _yilListesi.sort((a, b) => b.compareTo(a)); // Yeni yılları üste al
    });
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final bool isButtonEnabled = secilenSeri != null &&
        secilenModel != null &&
        secilenRenk != null &&
        secilenYil != null &&
        _kmController.text.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text("${widget.marka} Detayları")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // SERİ SEÇİMİ
            _buildDropdown("Seri Seçin", _seriListesi, secilenSeri, _onSeriChanged),
            const SizedBox(height: 16),

            // MODEL SEÇİMİ
            _buildDropdown("Model Seçin", _modelListesi, secilenModel, _onModelChanged),
            const SizedBox(height: 16),

            // YIL SEÇİMİ (Artık Dropdown çünkü JSON'da mevcut)
            DropdownButtonFormField<int>(
              decoration: const InputDecoration(labelText: 'Yıl', border: OutlineInputBorder()),
              value: secilenYil,
              items: _yilListesi.map((y) => DropdownMenuItem(value: y, child: Text(y.toString()))).toList(),
              onChanged: (val) => setState(() => secilenYil = val),
            ),
            const SizedBox(height: 16),

            // RENK SEÇİMİ
            _buildDropdown("Renk Seçin", _renkListesi, secilenRenk, (val) => setState(() => secilenRenk = val)),
            const SizedBox(height: 16),

            // KM GİRİŞİ
            TextField(
              controller: _kmController,
              decoration: const InputDecoration(labelText: 'Kilometre', border: OutlineInputBorder()),
              keyboardType: TextInputType.number,
              onChanged: (val) => setState(() {}),
            ),
            const SizedBox(height: 30),

            // BUTON
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white),
                onPressed: isButtonEnabled
                    ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DiyagramSayfasi(
                        kimden: "Sahibinden", // Veya seçim ekleyebilirsiniz
                        marka: widget.marka,
                        seri: secilenSeri!,
                        model: secilenModel!,
                        yil: secilenYil!,
                        renk: secilenRenk!,
                        km: int.tryParse(_kmController.text) ?? 0,
                      ),
                    ),
                  );
                }
                    : null,
                child: const Text('Ekspertiz Adımına Geç', style: TextStyle(fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> items, String? value, Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      value: value,
      isExpanded: true,
      items: items.map((item) => DropdownMenuItem(value: item, child: Text(item, overflow: TextOverflow.ellipsis))).toList(),
      onChanged: onChanged,
    );
  }
}
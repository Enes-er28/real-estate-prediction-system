import 'package:flutter/material.dart';
import 'prediction_service.dart';

class TahminSayfasi extends StatefulWidget {
  final String marka;
  final String seri;
  final String model;
  final int yil;
  final String renk;
  final int km;
  final List<int> parcalar;

  const TahminSayfasi({
    super.key,
    required this.marka,
    required this.seri,
    required this.model,
    required this.yil,
    required this.renk,
    required this.km,
    required this.parcalar,
  });

  @override
  State<TahminSayfasi> createState() => _TahminSayfasiState();
}

class _TahminSayfasiState extends State<TahminSayfasi> {
  final CarPricePredictionService _service = CarPricePredictionService();
  PredictionAnalysis? _result;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _service.loadModel();
    _calculate();
  }

  Future<void> _calculate() async {
    setState(() => _isLoading = true);
    try {
      final res = await _service.predictDetailedPrice(
        marka: widget.marka,
        seri: widget.seri,
        model: widget.model,
        yil: widget.yil,
        kilometre: widget.km,
        renk: widget.renk,
        parcalarIndices: widget.parcalar,
      );
      setState(() => _result = res);
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String _f(double v) =>
      "₺ ${v.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}";

  @override
  Widget build(BuildContext context) {
    // 🌑 Gece Modu Kontrolü
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final Color bgColor = isDarkMode ? const Color(0xFF121212) : const Color(0xFFF5F5F7);
    final Color cardColor = isDarkMode ? const Color(0xFF1E1E1E) : Colors.white;
    final Color textColor = isDarkMode ? Colors.white : Colors.black;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text("Ekspertiz Analizi"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        foregroundColor: textColor,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _result == null
          ? Center(child: Text("Veri Hazırlanıyor...", style: TextStyle(color: textColor)))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildInfoCard(cardColor, textColor),
            const SizedBox(height: 20),
            _buildAnalysisTable(cardColor, textColor, isDarkMode),
            const SizedBox(height: 20),
            _buildFinalResultCard(isDarkMode),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(Color cardColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(15)),
      child: Column(
        children: [
          Text("${widget.marka} ${widget.seri}",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _infoIcon(Icons.calendar_today, widget.yil.toString(), textColor),
              _infoIcon(Icons.speed, "${widget.km} km", textColor),
              _infoIcon(Icons.color_lens, widget.renk, textColor),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoIcon(IconData i, String t, Color textColor) => Column(children: [
    Icon(i, size: 18, color: Colors.blueAccent),
    const SizedBox(height: 4),
    Text(t, style: TextStyle(fontSize: 12, color: textColor))
  ]);

  Widget _buildAnalysisTable(Color cardColor, Color textColor, bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bar_chart, color: Colors.blueAccent),
              const SizedBox(width: 8),
              Text("Fiyat Değişim Analizi",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textColor)),
            ],
          ),
          const SizedBox(height: 15),
          _row("Baz Piyasa Değeri", _f(_result!.bazFiyat), textColor, isBold: true),
          Divider(color: isDarkMode ? Colors.white10 : Colors.grey.shade200),

          // Pozitif Etkiler
          ..._result!.pozitifEtkiler.entries
              .map((e) => _row(e.key, "+ ${_f(e.value)}", textColor, color: Colors.greenAccent)),

          // Negatif Etkiler
          ..._result!.negatifEtkiler.entries
              .map((e) => _row(e.key, "- ${_f(e.value)}", textColor, color: Colors.redAccent)),

          Divider(color: isDarkMode ? Colors.white10 : Colors.grey.shade200),
          _row("Net Fark", (_result!.netFark >= 0 ? "+ " : "- ") + _f(_result!.netFark.abs()), textColor,
              isBold: true, color: _result!.netFark >= 0 ? Colors.greenAccent : Colors.redAccent),
        ],
      ),
    );
  }

  Widget _buildFinalResultCard(bool isDarkMode) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF2C2C2E) : const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Column(
        children: [
          const Text("TAHMİNİ EKSPERTİZ DEĞERİ",
              style: TextStyle(color: Colors.white60, letterSpacing: 1.5, fontSize: 11)),
          const SizedBox(height: 12),
          Text(_f(_result!.finalPrice),
              style: const TextStyle(color: Colors.greenAccent, fontSize: 36, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _row(String l, String v, Color textColor, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(l,
              style: TextStyle(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                  color: isBold ? textColor : textColor.withOpacity(0.8))),
          Text(v, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.w600, color: color ?? textColor)),
        ],
      ),
    );
  }
}
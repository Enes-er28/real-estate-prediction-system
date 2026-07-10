import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'araba_oner_islem.dart';

class ArabaAyrintiSayfasi extends StatelessWidget {
  final CarData car;
  final VoidCallback toggleTheme; // 🚩 Bu satırı ekledik

  // 🚩 Constructor (Yapıcı) metodunu da şu şekilde güncelledik:
  const ArabaAyrintiSayfasi({
    super.key,
    required this.car,
    required this.toggleTheme
  });

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF121212) : Colors.white,
      appBar: AppBar(
        title: Text("${car.marka} ${car.seri}"),
        elevation: 0,
        backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        foregroundColor: isDarkMode ? Colors.white : Colors.black,
        actions: [
          // 🌙 Karanlık Mod Butonu
          IconButton(
            onPressed: toggleTheme,
            icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🔹 3D Model Bölümü
            if (car.model3D != null && car.model3D!.isNotEmpty)
              Container(
                height: 300,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.grey[50],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: ModelViewer(
                    src: car.model3D!.startsWith('assets')
                        ? car.model3D!
                        : 'assets/models/${car.model3D}',
                    ar: false,
                    autoRotate: true,
                    cameraControls: true,
                    backgroundColor: Colors.transparent,
                  ),
                ),
              )
            else
              _buildNoModelWidget(isDarkMode),

            const SizedBox(height: 24),
            Text(
              "${car.marka} ${car.seri} ${car.model}",
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black
              ),
            ),
            const Divider(height: 30),

            _buildDetailRow("Fiyat Aralığı", "₺${car.minPrice} - ₺${car.maxPrice}", Icons.payments_outlined, isDarkMode),
            _buildDetailRow("Ortalama Kilometre", "${car.avgKm} km", Icons.speed, isDarkMode),
            _buildDetailRow("Üretim Yılları", car.years.join(", "), Icons.calendar_today, isDarkMode),
            _buildDetailRow("Yakıt Türleri", car.fuelTypes.join(", "), Icons.local_gas_station, isDarkMode),
            _buildDetailRow("Şanzıman", car.gearboxes.join(", "), Icons.settings_input_component, isDarkMode),
            _buildDetailRow("Kasa Tipi", car.bodyTypes.join(", "), Icons.directions_car_filled, isDarkMode),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String title, String value, IconData icon, bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: isDarkMode ? Colors.blueGrey[200] : Colors.blueGrey, size: 24),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: isDarkMode ? Colors.white60 : Colors.grey[600],
                    fontSize: 13,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDarkMode ? Colors.white : Colors.black,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoModelWidget(bool isDarkMode) {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
          color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.grey[100],
          borderRadius: BorderRadius.circular(20)
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.videocam_off_outlined, size: 50, color: isDarkMode ? Colors.white24 : Colors.grey),
          const SizedBox(height: 10),
          Text("3D Model Mevcut Değil", style: TextStyle(color: isDarkMode ? Colors.white24 : Colors.grey)),
        ],
      ),
    );
  }
}
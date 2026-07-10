class Ev {
  final double fiyat;
  final String il, ilce, mahalle;
  final double m2, oda, binaYasi, kat, toplamKat;
  final Map<String, bool> donanimlar; // Asansör, Havuz vb.
  final double metroM, durakM, avmM;

  Ev({
    required this.fiyat, required this.il, required this.ilce, required this.mahalle,
    required this.m2, required this.oda, required this.binaYasi,
    required this.kat, required this.toplamKat, required this.donanimlar,
    required this.metroM, required this.durakM, required this.avmM,
  });
}
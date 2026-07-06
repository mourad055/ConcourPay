class ConcoursModel {
  final String id;
  final String titre;   // ← "titre" dans la BDD (pas "nom")
  final String description;
  final int    frais;
  final String dateCloture;
  final bool   estActif;

  const ConcoursModel({
    required this.id,
    required this.titre,
    required this.description,
    required this.frais,
    required this.dateCloture,
    required this.estActif,
  });

  // Compatibilité avec les pages qui utilisent .nom et .sigle
  String get nom   => titre;
  String get sigle => titre.length > 4 ? titre.substring(titre.lastIndexOf('(')+1).replaceAll(')', '').trim() : titre;
  String get date  => dateCloture.substring(0, 10);
  int    get places => 0; // pas dans la BDD

  factory ConcoursModel.fromJson(Map<String, dynamic> json) {
    return ConcoursModel(
      id:          json['id'].toString(),
      titre:       json['titre'] ?? '',
      description: json['description'] ?? '',
      frais:       double.parse(json['montant_inscription'].toString()).toInt(),
      dateCloture: json['date_cloture'] ?? '',
      estActif:    json['est_actif'] ?? false,
    );
  }

  String get fraisFormate {
    final s = frais.toString();
    if (s.length <= 3) return s;
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(' ');
      b.write(s[i]);
    }
    return b.toString();
  }

  static const List<ConcoursModel> mockList = [];
}
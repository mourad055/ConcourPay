// ============================================================
// FICHIER : lib/features/concours/pages/accueil_page.dart
// RÔLE    : Page d'accueil — UC2 : Liste des concours
// CHARTE  : Vert #1B8A4A | Noir #111111 | SpaceMono
// ============================================================

import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/concours_model.dart';
import '../../../data/services/api_service.dart';
import '../../inscription/pages/inscription_page.dart';
import '../../auth/pages/connexion_page.dart';

// ── Page principale Accueil ──────────────────────────────────
class AccueilPage extends StatefulWidget {
  const AccueilPage({super.key});
  @override
  State<AccueilPage> createState() => _AccueilPageState();
}

class _AccueilPageState extends State<AccueilPage> {
  // Contrôleur barre de recherche
  final _searchCtrl = TextEditingController();
  // Liste filtrée des concours
  List<ConcoursModel> _filtered = [];


  @override
  void initState() {
    super.initState();
    _chargerConcours();
  }

  Future<void> _chargerConcours() async {
    try {
      final api = ApiService();
      final data = await api.getConcours();
      setState(() {
        _filtered = data.map((c) => ConcoursModel.fromJson(c)).toList();
      });
    } catch (e) {
      print('Erreur chargement concours: $e');
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // UC2 — Filtrer les concours selon la recherche
  void _onSearch(String q) {
    setState(() {
      _filtered = q.isEmpty
          ? ConcoursModel.mockList
          : ConcoursModel.mockList.where((c) =>
              c.nom.toLowerCase().contains(q.toLowerCase()) ||
              c.sigle.toLowerCase().contains(q.toLowerCase())).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Navbar en haut
          _Navbar(
            onDeconnexion: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ConnexionPage()),
            ),
          ),
          // Contenu scrollable
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // UC1 — Hero avec image
                  const _HeroSection(),
                  // Statistiques plateforme
                  const _StatsBar(),
                  // UC2 — Liste des concours
                  _ConcoursSection(
                    concours: _filtered,
                    searchCtrl: _searchCtrl,
                    onSearch: _onSearch,
                    onInscrire: (c) => Navigator.push(
                      context,
                      MaterialPageRoute(
                        // UC3 — Sélectionner et s'inscrire
                        builder: (_) => InscriptionPage(concours: c),
                      ),
                    ),
                  ),
                  // Résumé des 4 étapes UC1→UC14
      
                  // Footer
                  const _Footer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// WIDGET : Navbar
// ============================================================
class _Navbar extends StatelessWidget {
  final VoidCallback onDeconnexion;
  const _Navbar({required this.onDeconnexion});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 40),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(
          bottom: BorderSide(color: AppColors.greyLight, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          // Logo
          Row(children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: AppColors.green,
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: const Text('CP',
                style: TextStyle(
                  color: Colors.white, fontSize: 12,
                  fontWeight: FontWeight.w700, fontFamily: 'SpaceMono',
                )),
            ),
            const SizedBox(width: 8),
            RichText(
              text: const TextSpan(
                style: TextStyle(
                  fontFamily: 'SpaceMono', fontSize: 14,
                  fontWeight: FontWeight.w700, color: AppColors.dark,
                ),
                children: [
                  TextSpan(text: 'Concours'),
                  TextSpan(text: 'Pay',
                    style: TextStyle(color: AppColors.green)),
                ],
              ),
            ),
          ]),
          const SizedBox(width: 40),

          // Liens navigation
          _NavLink(label: 'Accueil', isActive: true),
          _NavLink(label: 'Concours'),
          _NavLink(label: 'Mes inscriptions'),
          _NavLink(label: 'Contact'),
          const Spacer(),

          // Avatar candidat
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: AppColors.greenLight,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.greenBorder, width: 1.5),
            ),
            alignment: Alignment.center,
            child: const Text('MC',
              style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w700,
                color: AppColors.green, fontFamily: 'SpaceMono',
              )),
          ),
          const SizedBox(width: 8),

          // Bouton déconnexion
          OutlinedButton(
            onPressed: onDeconnexion,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              side: const BorderSide(color: AppColors.greyLight, width: 0.5),
            ),
            child: const Text('Déconnexion',
              style: TextStyle(
                fontSize: 10, color: AppColors.grey, fontFamily: 'SpaceMono',
              )),
          ),
        ],
      ),
    );
  }
}

// ── Lien de navigation ──────────────────────────────────────
class _NavLink extends StatelessWidget {
  final String label;
  final bool isActive;
  const _NavLink({required this.label, this.isActive = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label,
            style: TextStyle(
              fontSize: 11, fontFamily: 'SpaceMono',
              color: isActive ? AppColors.green : AppColors.grey,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
            )),
          if (isActive)
            Container(
              height: 1.5, width: 40,
              margin: const EdgeInsets.only(top: 2),
              color: AppColors.green,
            ),
        ],
      ),
    );
  }
}

// ============================================================
// WIDGET : Hero Section
// UC1 — Image de fond + badges OM/MTN + texte
// ============================================================
class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Image de fond
          Image.network(
            'https://images.unsplash.com/photo-1529156069898-49953e39b3ac?w=1200&q=80',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            loadingBuilder: (_, child, progress) =>
                progress == null ? child : Container(color: AppColors.dark),
            errorBuilder: (_, __, ___) => Container(color: AppColors.dark),
          ),

          // Overlay
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xAA000000), Color(0x33000000), Colors.transparent],
                stops: [0, 0.6, 1],
              ),
            ),
          ),

          // Badges OM & MTN
          Positioned(
            top: 16, right: 40,
            child: Row(children: [
              _NotifBadge(
                code: 'OM', name: 'Orange Money', sub: '✓ Accepté',
                bg: const Color(0xEEFF6600), tc: Colors.white,
                cb: Colors.white, cc: const Color(0xFFFF6600),
              ),
              const SizedBox(width: 8),
              _NotifBadge(
                code: 'MTN', name: 'MTN MoMo', sub: '✓ Accepté',
                bg: const Color(0xF5FFCC00), tc: const Color(0xFF1A1A1A),
                cb: const Color(0xFF1A1A1A), cc: const Color(0xFFFFCC00),
              ),
            ]),
          ),

          // Texte
          Positioned(
            left: 40, top: 0, bottom: 0, width: 500,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.green.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: const Text('// PAIEMENTS OFFICIELS DE CONCOURS',
                    style: TextStyle(
                      color: Colors.white, fontSize: 9,
                      fontFamily: 'SpaceMono', letterSpacing: 1,
                    )),
                ),
                const SizedBox(height: 10),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(
                      fontFamily: 'SpaceMono', fontSize: 24,
                      fontWeight: FontWeight.w700, color: Colors.white,
                      height: 1.3,
                    ),
                    children: [
                      TextSpan(text: 'Inscrivez-vous & payez en\n'),
                      TextSpan(text: 'toute sécurité_',
                        style: TextStyle(color: Color(0xFF4ADE80))),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Via Orange Money ou MTN Mobile Money\nen moins de 30 secondes.',
                  style: TextStyle(
                    fontSize: 11, color: Color(0xBBFFFFFF),
                    fontFamily: 'SpaceMono', height: 1.7,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Badge OM / MTN ──────────────────────────────────────────
class _NotifBadge extends StatelessWidget {
  final String code, name, sub;
  final Color bg, tc, cb, cc;
  const _NotifBadge({
    required this.code, required this.name, required this.sub,
    required this.bg, required this.tc, required this.cb, required this.cc,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: bg, borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(
          color: Colors.black.withValues(alpha: 0.2),
          blurRadius: 8, offset: const Offset(0, 3),
        )],
      ),
      child: Row(children: [
        Container(
          width: 22, height: 22,
          decoration: BoxDecoration(color: cb, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text(code,
            style: TextStyle(
              color: cc, fontSize: 8,
              fontWeight: FontWeight.w700, fontFamily: 'SpaceMono',
            )),
        ),
        const SizedBox(width: 6),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: TextStyle(
            color: tc, fontSize: 9,
            fontWeight: FontWeight.w700, fontFamily: 'SpaceMono',
          )),
          Text(sub, style: TextStyle(
            color: tc.withValues(alpha: 0.8), fontSize: 8, fontFamily: 'SpaceMono',
          )),
        ]),
      ]),
    );
  }
}

// ============================================================
// WIDGET : Barre de statistiques
// ============================================================
class _StatsBar extends StatelessWidget {
  const _StatsBar();

  static const _stats = [
    ('12 000+', 'CANDIDATS INSCRITS'),
    ('98%',     'PAIEMENTS RÉUSSIS'),
    ('<30s',    'DURÉE DE PAIEMENT'),
    ('x3',      'OPÉRATEURS ACCEPTÉS'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: AppColors.white),
      child: Row(
        children: List.generate(_stats.length, (i) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              border: Border(
                right: i < _stats.length - 1
                    ? const BorderSide(color: AppColors.greyLight, width: 0.5)
                    : BorderSide.none,
                bottom: const BorderSide(color: AppColors.greyLight, width: 0.5),
              ),
            ),
            child: Column(children: [
              Text(_stats[i].$1,
                style: const TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w700,
                  color: AppColors.green, fontFamily: 'SpaceMono',
                )),
              const SizedBox(height: 2),
              Text(_stats[i].$2,
                style: const TextStyle(
                  fontSize: 8, color: AppColors.grey,
                  letterSpacing: 0.5, fontFamily: 'SpaceMono',
                )),
            ]),
          ),
        )),
      ),
    );
  }
}

// ============================================================
// WIDGET : Section Concours
// UC2 — Liste | UC3 — Sélection
// ============================================================
class _ConcoursSection extends StatelessWidget {
  final List<ConcoursModel> concours;
  final TextEditingController searchCtrl;
  final ValueChanged<String> onSearch;
  final ValueChanged<ConcoursModel> onInscrire;

  const _ConcoursSection({
    required this.concours, required this.searchCtrl,
    required this.onSearch, required this.onInscrire,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('// DISPONIBLES MAINTENANT',
            style: TextStyle(
              color: AppColors.green, fontSize: 9,
              fontWeight: FontWeight.w700,
              letterSpacing: 2, fontFamily: 'SpaceMono',
            )),
          const SizedBox(height: 6),
          Row(children: [
            const Expanded(
              child: Text('Concours ouverts aux inscriptions_',
                style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w700,
                  color: AppColors.dark, fontFamily: 'SpaceMono',
                )),
            ),
            // Barre de recherche
            SizedBox(
              width: 180, height: 36,
              child: TextField(
                controller: searchCtrl,
                onChanged: onSearch,
                style: const TextStyle(fontFamily: 'SpaceMono', fontSize: 11),
                decoration: const InputDecoration(
                  hintText: 'Rechercher...',
                  prefixIcon: Icon(Icons.search, size: 16, color: AppColors.grey),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ]),
          const SizedBox(height: 20),

          // Grille des concours
          concours.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: Text('Aucun concours trouvé.',
                      style: TextStyle(
                        color: AppColors.grey, fontFamily: 'SpaceMono',
                      )),
                  ),
                )
              : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.7,
                  ),
                  itemCount: concours.length,
                  itemBuilder: (_, i) => _ConcoursCard(
                    concours: concours[i],
                    onInscrire: () => onInscrire(concours[i]),
                  ),
                ),
        ],
      ),
    );
  }
}

// ============================================================
// WIDGET : Carte d'un concours
// ============================================================
class _ConcoursCard extends StatefulWidget {
  final ConcoursModel concours;
  final VoidCallback onInscrire;
  const _ConcoursCard({required this.concours, required this.onInscrire});

  @override
  State<_ConcoursCard> createState() => _ConcoursCardState();
}

class _ConcoursCardState extends State<_ConcoursCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.concours;
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit:  (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(16),
        transform: _hovered
            ? (Matrix4.identity()..translate(0.0, -2.0, 0.0))
            : Matrix4.identity(),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _hovered ? AppColors.green : AppColors.greyLight,
            width: _hovered ? 1.5 : 0.5,
          ),
          boxShadow: [BoxShadow(
            color: _hovered
                ? AppColors.green.withValues(alpha: 0.10)
                : Colors.black.withValues(alpha: 0.04),
            blurRadius: _hovered ? 16 : 8,
            offset: const Offset(0, 4),
          )],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sigle + badge Ouvert
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.greenLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(c.sigle,
                    style: const TextStyle(
                      color: AppColors.green, fontSize: 9,
                      fontWeight: FontWeight.w700, fontFamily: 'SpaceMono',
                    )),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDFDF3),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: const Text('● Ouvert',
                    style: TextStyle(
                      color: Color(0xFF16A349), fontSize: 8,
                      fontFamily: 'SpaceMono',
                    )),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Nom du concours
            Text(c.nom,
              style: const TextStyle(
                fontSize: 11, fontWeight: FontWeight.w700,
                color: AppColors.dark, fontFamily: 'SpaceMono', height: 1.4,
              ),
              maxLines: 2, overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),

            // Date + places
            Text('📅 ${c.date}  ·  👥 ${c.places} places',
              style: const TextStyle(
                fontSize: 9, color: AppColors.grey, fontFamily: 'SpaceMono',
              )),

            const Spacer(),

            // Prix + bouton S'inscrire
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(text: TextSpan(children: [
                  TextSpan(text: c.fraisFormate,
                    style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w700,
                      color: AppColors.green, fontFamily: 'SpaceMono',
                    )),
                  const TextSpan(text: ' FCFA',
                    style: TextStyle(
                      fontSize: 9, color: AppColors.grey,
                      fontFamily: 'SpaceMono',
                    )),
                ])),
                // UC3 — Bouton S'inscrire
                ElevatedButton(
                  onPressed: widget.onInscrire,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _hovered ? AppColors.green : AppColors.greenLight,
                    foregroundColor: _hovered ? Colors.white : AppColors.green,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                  child: const Text("S'inscrire →",
                    style: TextStyle(
                      fontSize: 9, fontWeight: FontWeight.w700,
                      fontFamily: 'SpaceMono',
                    )),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


// ============================================================
// WIDGET : Footer
// ============================================================
class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.dark,
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo
          Row(children: [
            Container(
              width: 24, height: 24,
              decoration: BoxDecoration(
                color: AppColors.green,
                borderRadius: BorderRadius.circular(6),
              ),
              alignment: Alignment.center,
              child: const Text('CP', style: TextStyle(
                color: Colors.white, fontSize: 9,
                fontWeight: FontWeight.w700, fontFamily: 'SpaceMono',
              )),
            ),
            const SizedBox(width: 7),
            RichText(text: const TextSpan(
              style: TextStyle(
                fontFamily: 'SpaceMono', fontSize: 13,
                fontWeight: FontWeight.w700, color: Colors.white,
              ),
              children: [
                TextSpan(text: 'Concours'),
                TextSpan(text: 'Pay',
                  style: TextStyle(color: Color(0xFF4ADE80))),
              ],
            )),
          ]),

          // Copyright
          const Text('© 2025 ConcoursPay — Tous droits réservés',
            style: TextStyle(
              color: Color(0xFF444444), fontSize: 9,
              fontFamily: 'SpaceMono',
            )),
        ],
      ),
    );
  }
}
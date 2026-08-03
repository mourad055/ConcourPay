import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/concours_model.dart';
import '../../../data/services/api_service.dart';
import '../../inscription/pages/inscription_page.dart';
import '../../auth/pages/connexion_page.dart';

class AccueilPage extends StatefulWidget {
  const AccueilPage({super.key});
  @override
  State<AccueilPage> createState() => _AccueilPageState();
}

class _AccueilPageState extends State<AccueilPage> {
  final _searchCtrl = TextEditingController();
  List<ConcoursModel> _filtered = [];
  List<ConcoursModel> _allConcours = [];

  @override
  void initState() {
    super.initState();
    _chargerConcours();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _chargerConcours() async {
    try {
      final data = await ApiService().getConcours();
      setState(() {
        _allConcours = data.map((c) => ConcoursModel.fromJson(c)).toList();
        _filtered = _allConcours;
      });
    } catch (e) {
      setState(() {
        _allConcours = ConcoursModel.mockList;
        _filtered = ConcoursModel.mockList;
      });
    }
  }

  void _onSearch(String q) {
    setState(() {
      _filtered = q.isEmpty
          ? _allConcours
          : _allConcours.where((c) =>
              c.nom.toLowerCase().contains(q.toLowerCase())).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _Navbar(
            onDeconnexion: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const ConnexionPage()),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const _HeroSection(),
                  const _StatsBar(),
                  _ConcoursSection(
                    concours: _filtered,
                    searchCtrl: _searchCtrl,
                    onSearch: _onSearch,
                    onInscrire: (c) => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => InscriptionPage(concours: c),
                      ),
                    ),
                  ),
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

class _Navbar extends StatelessWidget {
  final VoidCallback onDeconnexion;
  const _Navbar({required this.onDeconnexion});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 40),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE8EDE8), width: 0.5)),
      ),
      child: Row(
        children: [
          Row(children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(8)),
              alignment: Alignment.center,
              child: const Text('CP', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 8),
            RichText(text: const TextSpan(
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF111111)),
              children: [
                TextSpan(text: 'Concours'),
                TextSpan(text: 'Pay', style: TextStyle(color: Color(0xFF1B8A4A))),
              ],
            )),
          ]),
          const SizedBox(width: 40),
          _NavLink(label: 'Accueil', isActive: true),
          _NavLink(label: 'Concours'),
          _NavLink(label: 'Mes inscriptions'),
          _NavLink(label: 'Contact'),
          const Spacer(),
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: AppColors.greenLight, shape: BoxShape.circle,
              border: Border.all(color: AppColors.greenBorder, width: 1.5),
            ),
            alignment: Alignment.center,
            child: const Text('MC', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1B8A4A))),
          ),
          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: onDeconnexion,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              side: const BorderSide(color: Color(0xFFE8EDE8), width: 0.5),
            ),
            child: const Text('Déconnexion', style: TextStyle(fontSize: 10, color: Color(0xFF888888))),
          ),
        ],
      ),
    );
  }
}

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
          Text(label, style: TextStyle(
            fontSize: 11, color: isActive ? AppColors.green : AppColors.grey,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          )),
          if (isActive) Container(height: 1.5, width: 40, color: AppColors.green, margin: const EdgeInsets.only(top: 2)),
        ],
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/bg_accueil.png', fit: BoxFit.cover),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xAA000000), Color(0x33000000), Colors.transparent],
                stops: [0, 0.6, 1],
              ),
            ),
          ),
          Positioned(
            left: 40, top: 0, bottom: 0, width: 500,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(color: AppColors.green.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(3)),
                  child: const Text('// PAIEMENTS OFFICIELS DE CONCOURS',
                      style: TextStyle(color: Colors.white, fontSize: 9, letterSpacing: 1)),
                ),
                const SizedBox(height: 10),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white, height: 1.3),
                    children: [
                      TextSpan(text: 'Inscrivez-vous & payez en\n'),
                      TextSpan(text: 'toute sécurité_', style: TextStyle(color: Color(0xFF4ADE80))),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Text('Via Orange Money ou MTN Mobile Money\nen moins de 30 secondes.',
                    style: TextStyle(fontSize: 11, color: Color(0xBBFFFFFF), height: 1.7)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsBar extends StatelessWidget {
  const _StatsBar();

  static const _stats = [
    ('12 000+', 'CANDIDATS INSCRITS'),
    ('98%', 'PAIEMENTS RÉUSSIS'),
    ('<30s', 'DURÉE DE PAIEMENT'),
    ('x3', 'OPÉRATEURS ACCEPTÉS'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(color: Colors.white),
      child: Row(
        children: List.generate(_stats.length, (i) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              border: Border(
                right: i < _stats.length - 1 ? const BorderSide(color: Color(0xFFE8EDE8), width: 0.5) : BorderSide.none,
                bottom: const BorderSide(color: Color(0xFFE8EDE8), width: 0.5),
              ),
            ),
            child: Column(children: [
              Text(_stats[i].$1, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B8A4A))),
              const SizedBox(height: 2),
              Text(_stats[i].$2, style: const TextStyle(fontSize: 8, color: Color(0xFF888888), letterSpacing: 0.5)),
            ]),
          ),
        )),
      ),
    );
  }
}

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
              style: TextStyle(color: Color(0xFF1B8A4A), fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 2)),
          const SizedBox(height: 6),
          Row(children: [
            const Expanded(child: Text('Concours ouverts aux inscriptions_',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF111111)))),
            SizedBox(
              width: 180, height: 36,
              child: TextField(
                controller: searchCtrl,
                onChanged: onSearch,
                decoration: const InputDecoration(
                  hintText: 'Rechercher...',
                  prefixIcon: Icon(Icons.search, size: 16, color: Color(0xFF888888)),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
          ]),
          const SizedBox(height: 20),
          concours.isEmpty
              ? const Center(child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Text('Aucun concours trouvé.',
                      style: TextStyle(color: Color(0xFF888888)))))
              : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.7,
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
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: _hovered ? AppColors.green : const Color(0xFFE8EDE8),
            width: _hovered ? 1.5 : 0.5,
          ),
          boxShadow: [BoxShadow(
            color: _hovered ? AppColors.green.withValues(alpha: 0.10) : Colors.black.withValues(alpha: 0.04),
            blurRadius: _hovered ? 16 : 8, offset: const Offset(0, 4),
          )],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(color: AppColors.greenLight, borderRadius: BorderRadius.circular(8)),
                  alignment: Alignment.center,
                  child: Text(c.sigle, style: const TextStyle(color: Color(0xFF1B8A4A), fontSize: 9, fontWeight: FontWeight.bold)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(color: const Color(0xFFEDFDF3), borderRadius: BorderRadius.circular(3)),
                  child: const Text('● Ouvert', style: TextStyle(color: Color(0xFF16A349), fontSize: 8)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(c.nom, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF111111), height: 1.4),
                maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 6),
            Text('📅 ${c.date}', style: const TextStyle(fontSize: 9, color: Color(0xFF888888))),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(text: TextSpan(children: [
                  TextSpan(text: c.fraisFormate, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1B8A4A))),
                  const TextSpan(text: ' FCFA', style: TextStyle(fontSize: 9, color: Color(0xFF888888))),
                ])),
                ElevatedButton(
                  onPressed: widget.onInscrire,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _hovered ? AppColors.green : AppColors.greenLight,
                    foregroundColor: _hovered ? Colors.white : AppColors.green,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                  ),
                  child: const Text("S'inscrire →", style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF111111),
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(children: [
            Container(
              width: 24, height: 24,
              decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(6)),
              alignment: Alignment.center,
              child: const Text('CP', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 7),
            RichText(text: const TextSpan(
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
              children: [
                TextSpan(text: 'Concours'),
                TextSpan(text: 'Pay', style: TextStyle(color: Color(0xFF4ADE80))),
              ],
            )),
          ]),
          const Text('© 2025 ConcoursPay — Tous droits réservés',
              style: TextStyle(color: Color(0xFF444444), fontSize: 9)),
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: const Color(0x26FF6600), borderRadius: BorderRadius.circular(3)),
              child: const Text('Orange Money', style: TextStyle(color: Color(0xFFFF8C00), fontSize: 9, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: const Color(0x1FFFCC00), borderRadius: BorderRadius.circular(3)),
              child: const Text('MTN MoMo', style: TextStyle(color: Color(0xFFFFCC00), fontSize: 9, fontWeight: FontWeight.bold)),
            ),
          ]),
        ],
      ),
    );
  }
}

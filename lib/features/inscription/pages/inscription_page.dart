// ============================================================
// FICHIER : lib/features/inscription/pages/inscription_page.dart
//
// RÔLE    : Page d'inscription — UC3, UC4, UC5 du diagramme
//           UC3 — Sélectionner un concours et cliquer S'inscrire
//           UC4 — Remplir le formulaire d'inscription
//           UC5 — Valider les données et générer N° inscription
//
// FLUX    : Accueil → Inscription → Paiement
// ============================================================

import 'package:flutter/material.dart';
import '../../../data/models/concours_model.dart';
import '../../paiement/pages/paiement_page.dart';

// Couleurs locales
const _green      = Color(0xFF1B8A4A);
const _greenLight = Color(0xFFE8F5EE);
const _dark       = Color(0xFF111111);
const _grey       = Color(0xFF888888);
const _background = Color(0xFFF7FAF7);

class InscriptionPage extends StatefulWidget {
  // Le concours sélectionné transmis depuis AccueilPage (UC3)
  final ConcoursModel concours;
  const InscriptionPage({super.key, required this.concours});

  @override
  State<InscriptionPage> createState() => _InscriptionPageState();
}

class _InscriptionPageState extends State<InscriptionPage> {
  // Clé pour valider le formulaire (UC5 — valider les données)
  final _formKey = GlobalKey<FormState>();

  // Contrôleurs des champs texte
  final _nomCtrl     = TextEditingController();
  final _prenomsCtrl = TextEditingController();
  final _telCtrl     = TextEditingController();
  final _emailCtrl   = TextEditingController();

  // Valeurs des listes déroulantes
  String? _nationalite;
  String? _niveau;

  // Date de naissance sélectionnée
  DateTime? _dateNaissance;

  @override
  void dispose() {
    // Libère la mémoire des contrôleurs
    _nomCtrl.dispose();
    _prenomsCtrl.dispose();
    _telCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  // ── Ouvre le sélecteur de date ──────────────────────────────
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      locale: const Locale('fr', 'FR'),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: _green,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _dateNaissance = picked);
    }
  }

  // ── Formate la date en français ─────────────────────────────
  String get _dateFormatee {
    if (_dateNaissance == null) return '';
    return '${_dateNaissance!.day.toString().padLeft(2,'0')}/'
           '${_dateNaissance!.month.toString().padLeft(2,'0')}/'
           '${_dateNaissance!.year}';
  }

  // ── Soumission du formulaire (UC5) ──────────────────────────
  void _onContinuer() {
  if (_dateNaissance == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Veuillez sélectionner votre date de naissance'),
        backgroundColor: Colors.red,
      ),
    );
    return;
  }
  if (_formKey.currentState!.validate()) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PaiementPage(
          concours: widget.concours,
          nomComplet: '${_prenomsCtrl.text} ${_nomCtrl.text}',
          numeroInscription:
              '${widget.concours.sigle}-2025-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
        ),
      ),
    );
  }
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: Column(
        children: [
          // ── Navbar avec étapes ──────────────────────────────
          _buildNavbar(),

          // ── Contenu scrollable ──────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  // Limite la largeur à 700px (design web)
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Bouton retour
                        _buildRetour(),
                        const SizedBox(height: 16),

                        // Barre du concours sélectionné
                        _buildConcoursBar(),
                        const SizedBox(height: 10),

                        // Alerte de vérification (UC4)
                        _buildAlerte(),
                        const SizedBox(height: 18),

                        // Formulaire principal
                        _buildFormulaire(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Navbar ──────────────────────────────────────────────────
  Widget _buildNavbar() {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 40),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE8EDE8), width: 0.5),
        ),
      ),
      child: Row(
        children: [
          // Logo
          Row(children: [
            Container(
              width: 28, height: 28,
              decoration: BoxDecoration(
                color: _green,
                borderRadius: BorderRadius.circular(7),
              ),
              alignment: Alignment.center,
              child: const Text('CP',
                style: TextStyle(color: Colors.white, fontSize: 10,
                    fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 8),
            RichText(text: const TextSpan(
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold,
                  color: _dark),
              children: [
                TextSpan(text: 'Concours'),
                TextSpan(text: 'Pay',
                    style: TextStyle(color: _green)),
              ],
            )),
          ]),

          const Spacer(),

          // Étapes de progression
          _buildEtape('① Concours', true, false),
          _buildSep(),
          _buildEtape('② Inscription', true, true),
          _buildSep(),
          _buildEtape('③ Paiement', false, false),
          _buildSep(),
          _buildEtape('④ Confirmation', false, false),

          const Spacer(),
          const SizedBox(width: 100),
        ],
      ),
    );
  }

  // Étape de la navbar
  Widget _buildEtape(String label, bool done, bool active) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(label,
          style: TextStyle(
            fontSize: 10,
            color: (done || active) ? _green : _grey,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
          )),
        if (active)
          Container(height: 1.5, width: 60, color: _green,
              margin: const EdgeInsets.only(top: 1)),
      ],
    );
  }

  Widget _buildSep() => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 6),
    child: Text('──', style: TextStyle(color: Color(0xFFDDDDDD), fontSize: 10)),
  );

  // ── Bouton retour ────────────────────────────────────────────
  Widget _buildRetour() {
    return TextButton.icon(
      onPressed: () => Navigator.pop(context),
      icon: const Icon(Icons.arrow_back, size: 14, color: _grey),
      label: const Text('Retour aux concours',
        style: TextStyle(fontSize: 11, color: _grey)),
      style: TextButton.styleFrom(padding: EdgeInsets.zero),
    );
  }

  // ── Barre du concours sélectionné ───────────────────────────
  Widget _buildConcoursBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE8EDE8), width: 0.5),
      ),
      child: Row(
        children: [
          // Sigle du concours
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              color: _green,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Text(widget.concours.sigle,
              style: const TextStyle(color: Colors.white,
                  fontSize: 10, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),

          // Nom du concours
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.concours.nom,
                  style: const TextStyle(fontSize: 13,
                      fontWeight: FontWeight.bold, color: _dark)),
                const Text("Concours d'entrée — Session 2025",
                  style: TextStyle(fontSize: 10, color: _grey)),
              ],
            ),
          ),

          // Prix + opérateurs
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              RichText(text: TextSpan(children: [
                TextSpan(text: widget.concours.fraisFormate,
                  style: const TextStyle(fontSize: 20,
                      fontWeight: FontWeight.bold, color: _green)),
                const TextSpan(text: ' FCFA',
                  style: TextStyle(fontSize: 10, color: _grey)),
              ])),
              const SizedBox(height: 4),
              Row(children: [
                _opBadge('Orange Money', const Color(0xFFFF6600),
                    Colors.orange.shade50),
                const SizedBox(width: 5),
                _opBadge('MTN MoMo', const Color(0xFFCC9900),
                    Colors.yellow.shade50),
              ]),
            ],
          ),
        ],
      ),
    );
  }

  // Badge opérateur
  Widget _opBadge(String label, Color color, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 0.5),
      ),
      child: Text(label,
        style: TextStyle(fontSize: 8, color: color, fontWeight: FontWeight.bold)),
    );
  }

  // ── Alerte de vérification ───────────────────────────────────
  Widget _buildAlerte() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFFD54F), width: 0.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('⚠️', style: TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Vérifiez soigneusement vos informations !',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold,
                      color: Color(0xFFE65100))),
                const SizedBox(height: 4),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 11, color: Color(0xFFBF360C),
                        height: 1.7),
                    children: [
                      TextSpan(
                        text: 'Ces informations généreront votre reçu officiel'
                            ' et numéro d\'inscription. '),
                      TextSpan(
                        text: 'Toute erreur peut entraîner un refus de votre'
                            ' dossier.',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Formulaire principal ─────────────────────────────────────
  Widget _buildFormulaire() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE8EDE8), width: 0.5),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Vos informations personnelles',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold,
                  color: _dark)),
            const SizedBox(height: 4),
            const Text(
              "Remplissez avec vos informations exactes telles qu'elles"
              " apparaissent sur votre pièce d'identité.",
              style: TextStyle(fontSize: 11, color: _grey, height: 1.6)),
            const SizedBox(height: 20),

            // ── Nom & Prénoms ─────────────────────────────────
            Row(children: [
              Expanded(child: _buildTextField(
                label: 'NOM *',
                ctrl: _nomCtrl,
                hint: 'Ex : BALLA',
              )),
              const SizedBox(width: 14),
              Expanded(child: _buildTextField(
                label: 'PRÉNOMS *',
                ctrl: _prenomsCtrl,
                hint: 'Ex : Sindiely laetitia',
              )),
            ]),
            const SizedBox(height: 2),

            // ── Date de naissance ─────────────────────────────
            _buildLabel('DATE DE NAISSANCE *'),
            const SizedBox(height: 5),
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _dateNaissance != null
                        ? _green
                        : const Color(0xFFDDE8DD),
                    width: _dateNaissance != null ? 1.5 : 0.5,
                  ),
                  borderRadius: BorderRadius.circular(6),
                  color: Colors.white,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 16, color: _grey),
                    const SizedBox(width: 8),
                    Text(
                      _dateNaissance != null
                          ? _dateFormatee
                          : 'Sélectionner votre date de naissance',
                      style: TextStyle(
                        fontSize: 12,
                        color: _dateNaissance != null ? _dark : _grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // ── Nationalité & Niveau ──────────────────────────
            Row(children: [
              Expanded(child: _buildDropdown(
                label: 'NATIONALITÉ *',
                value: _nationalite,
                items: const ['Camerounaise','Congolaise',
                    'Gabonaise','Nigériane','Autre'],
                onChanged: (v) => setState(() => _nationalite = v),
              )),
              const SizedBox(width: 14),
              Expanded(child: _buildDropdown(
                label: 'NIVEAU DU CONCOURS *',
                value: _niveau,
                items: const [ 'CEP','CAP','BEPC','Probatoire','Baccalauréat','Licence (Bac+3)',
                    'Master (Bac+5)','Doctorat','Autre'],
                onChanged: (v) => setState(() => _niveau = v),
              )),
            ]),
            const SizedBox(height: 2),

            // ── Téléphone & Email
            Row(children: [
              Expanded(child: _buildTextField(
                label: 'TÉLÉPHONE *',
                ctrl: _telCtrl,
                hint: '690 000 000',
                keyboard: TextInputType.phone,
              )),
              const SizedBox(width: 14),
              Expanded(child: _buildTextField(
                label: 'EMAIL *',
                ctrl: _emailCtrl,
                hint: 'votre@email.com',
                keyboard: TextInputType.emailAddress,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Requis';
                  if (!val.contains('@')) return 'Email invalide';
                  return null;
                },
              )),
            ]),
            const SizedBox(height: 20),

            // ── Bouton Continuer 
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: _onContinuer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _green,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  shadowColor: _green.withValues(alpha: 0.3),
                ),
                child: const Text(
                  'Continuer vers le paiement →',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Note sécurité
            const Center(
              child: Text(
                '🔒 Données protégées — Ces informations figureront'
                ' sur votre reçu officiel',
                style: TextStyle(fontSize: 10, color: _grey),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Champ texte réutilisable ─────────────────────────────────
  Widget _buildTextField({
    required String label,
    required TextEditingController ctrl,
    required String hint,
    TextInputType keyboard = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        const SizedBox(height: 5),
        TextFormField(
          controller: ctrl,
          keyboardType: keyboard,
          style: const TextStyle(fontSize: 12, color: _dark),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: _grey, fontSize: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(
                  color: Color(0xFFDDE8DD), width: 0.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(
                  color: Color(0xFFDDE8DD), width: 0.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: _green, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 12, vertical: 10),
          ),
          validator: validator ?? (val) =>
              val == null || val.isEmpty ? 'Requis' : null,
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  // ── Liste déroulante réutilisable ────────────────────────────
  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLabel(label),
        const SizedBox(height: 5),
        DropdownButtonFormField<String>(
          value: value,
          style: const TextStyle(fontSize: 12, color: _dark),
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(
                  color: Color(0xFFDDE8DD), width: 0.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(
                  color: Color(0xFFDDE8DD), width: 0.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(6),
              borderSide: const BorderSide(color: _green, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 12, vertical: 10),
          ),
          hint: const Text('Sélectionner',
            style: TextStyle(fontSize: 12, color: _grey)),
          items: items.map((item) => DropdownMenuItem(
            value: item,
            child: Text(item,
              style: const TextStyle(fontSize: 12, color: _dark)),
          )).toList(),
          onChanged: onChanged,
          validator: (v) => v == null ? 'Requis' : null,
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  // ── Label de champ ───────────────────────────────────────────
  Widget _buildLabel(String text) {
    return Text(text,
      style: const TextStyle(
        fontSize: 9, color: _grey,
        letterSpacing: 0.5, fontWeight: FontWeight.bold,
      ));
  }
}
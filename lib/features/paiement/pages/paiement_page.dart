// ============================================================
// RÔLE    : Page de paiement — UC6 à UC11 du diagramme
//           UC6  — Afficher le montant et moyens de paiement
//           UC7  — Sélectionner Mobile Money et saisir numéro
//           UC8  — Initier la transaction auprès du provider
//           UC9  — Recevoir notification USSD
//           UC10 — Valider le paiement sur son téléphone
//           UC11 — Recevoir la confirmation de paiement
//
// FLUX    : Inscription → Paiement → Confirmation
// ============================================================

import 'package:flutter/material.dart';
import '../../../data/models/concours_model.dart';
import '../../confirmation/pages/confirmation_page.dart';

// Couleurs locales
const _green      = Color(0xFF1B8A4A);
const _dark       = Color(0xFF111111);
const _grey       = Color(0xFF888888);
const _background = Color(0xFFF7FAF7);
const _orange     = Color(0xFFFF6600);
const _yellow     = Color(0xFFD4A017);

// Opérateurs Mobile Money disponibles
enum Operateur { orangeMoney, mtnMomo }

class PaiementPage extends StatefulWidget {
  // Données transmises depuis InscriptionPage
  final ConcoursModel concours;
  final String nomComplet;
  final String numeroInscription;

  const PaiementPage({
    super.key,
    required this.concours,
    required this.nomComplet,
    required this.numeroInscription,
  });

  @override
  State<PaiementPage> createState() => _PaiementPageState();
}

class _PaiementPageState extends State<PaiementPage> {
  // UC7 — Opérateur sélectionné (Orange Money par défaut)
  Operateur _operateur = Operateur.orangeMoney;

  // Contrôleur du numéro de téléphone
  final _telCtrl = TextEditingController();

  // Clé pour valider le formulaire
  final _formKey = GlobalKey<FormState>();

  // État de chargement pendant la transaction (UC8)
  bool _loading = false;

  @override
  void dispose() {
    _telCtrl.dispose();
    super.dispose();
  }

  // ── Couleur selon l'opérateur sélectionné ──────────────────
  Color get _operateurColor =>
      _operateur == Operateur.orangeMoney ? _orange : _yellow;

  // ── Nom de l'opérateur ──────────────────────────────────────
  String get _operateurNom =>
      _operateur == Operateur.orangeMoney ? 'Orange Money' : 'MTN Mobile Money';

  // ── Placeholder du numéro selon l'opérateur ────────────────
  String get _telPlaceholder =>
      _operateur == Operateur.orangeMoney ? '690 000 000' : '670 000 000';

  // ── UC8 : Initier la transaction ────────────────────────────
  Future<void> _onPayer() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    // Simulation de l'appel API vers le provider Mobile Money
    // En production : appel API réel via dio
    await Future.delayed(const Duration(seconds: 2));

    setState(() => _loading = false);

    if (!mounted) return;

    // UC11 — Confirmation reçue → naviguer vers ConfirmationPage
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ConfirmationPage(
          concours: widget.concours,
          nomComplet: widget.nomComplet,
          numeroInscription: widget.numeroInscription,
          operateur: _operateurNom,
          numeroPaiement: '+237 ${_telCtrl.text}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: Column(
        children: [
          // Navbar avec étapes
          _buildNavbar(),

          // Contenu scrollable
          Expanded(
            child: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Bouton retour
                        _buildRetour(),
                        const SizedBox(height: 16),

                        // Récapitulatif de la commande
                        _buildRecap(),
                        const SizedBox(height: 20),

                        // Formulaire de paiement
                        _buildFormulairePaiement(),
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
                TextSpan(text: 'Pay', style: TextStyle(color: _green)),
              ],
            )),
          ]),

          const Spacer(),

          // Étapes
          _etape('① Concours', true, false),
          _sep(),
          _etape('② Inscription', true, false),
          _sep(),
          _etape('③ Paiement', true, true),
          _sep(),
          _etape('④ Confirmation', false, false),

          const Spacer(),
          const SizedBox(width: 100),
        ],
      ),
    );
  }

  Widget _etape(String label, bool done, bool active) {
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
          Container(height: 1.5, width: 60,
              color: _green, margin: const EdgeInsets.only(top: 1)),
      ],
    );
  }

  Widget _sep() => const Padding(
    padding: EdgeInsets.symmetric(horizontal: 6),
    child: Text('──',
      style: TextStyle(color: Color(0xFFDDDDDD), fontSize: 10)),
  );

  // ── Bouton retour ────────────────────────────────────────────
  Widget _buildRetour() {
    return TextButton.icon(
      onPressed: () => Navigator.pop(context),
      icon: const Icon(Icons.arrow_back, size: 14, color: _grey),
      label: const Text("Modifier l'inscription",
        style: TextStyle(fontSize: 11, color: _grey)),
      style: TextButton.styleFrom(padding: EdgeInsets.zero),
    );
  }

  // ── Récapitulatif ────────────────────────────────────────────
  // UC6 — Afficher le montant à payer
  Widget _buildRecap() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE8EDE8), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Titre
          const Text('RÉCAPITULATIF',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold,
                color: _green, letterSpacing: 1)),
          const SizedBox(height: 12),

          // Grille 3 colonnes
          Row(children: [
            Expanded(child: _recapItem('CANDIDAT', widget.nomComplet)),
            Expanded(child: _recapItem('CONCOURS',
                '${widget.concours.sigle} 2025')),
            Expanded(child: _recapItem('N° INSCRIPTION',
                widget.numeroInscription, isGreen: true)),
          ]),
          const SizedBox(height: 12),

          // Total
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: _green,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Montant total à payer',
                  style: TextStyle(color: Color(0xBBFFFFFF), fontSize: 11)),
                RichText(text: TextSpan(children: [
                  TextSpan(
                    text: widget.concours.fraisFormate,
                    style: const TextStyle(color: Colors.white,
                        fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const TextSpan(text: ' FCFA',
                    style: TextStyle(color: Color(0xBBFFFFFF), fontSize: 11)),
                ])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Item du récapitulatif
  Widget _recapItem(String label, String value, {bool isGreen = false}) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
            style: const TextStyle(fontSize: 8, color: _grey,
                letterSpacing: 0.5)),
          const SizedBox(height: 3),
          Text(value,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold,
                color: isGreen ? _green : _dark)),
        ],
      ),
    );
  }

  // ── Formulaire de paiement ───────────────────────────────────
  Widget _buildFormulairePaiement() {
    return Container(
      padding: const EdgeInsets.all(22),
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
            // Titre
            const Text('Choisissez votre mode de paiement',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold,
                  color: _dark)),
            const SizedBox(height: 4),
            const Text(
              'Sélectionnez votre opérateur et entrez votre numéro Mobile Money.',
              style: TextStyle(fontSize: 11, color: _grey, height: 1.6)),
            const SizedBox(height: 18),

            // ── Info USSD EN PREMIER (UC9) ──────────────────
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5EE),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: const Color(0xFFC8E8D2), width: 0.5),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('📲', style: TextStyle(fontSize: 18)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Comment se déroule le paiement ?',
                          style: TextStyle(fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1B3A20))),
                        const SizedBox(height: 4),
                        RichText(
                          text: const TextSpan(
                            style: TextStyle(fontSize: 10,
                                color: Color(0xFF2D6A4F), height: 1.7),
                            children: [
                              TextSpan(text: 'Après avoir cliqué sur '),
                              TextSpan(text: 'Payer',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                              TextSpan(
                                text: ', vous recevrez une notification USSD'
                                    ' sur votre téléphone. Confirmez en entrant'
                                    ' votre '),
                              TextSpan(text: 'code PIN Mobile Money',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                              TextSpan(
                                text: '. Assurez-vous d\'avoir un solde'
                                    ' suffisant avant de continuer.'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── UC7 : Choix de l'opérateur ──────────────────
            Row(children: [
              Expanded(child: _buildOperateurCard(Operateur.orangeMoney)),
              const SizedBox(width: 12),
              Expanded(child: _buildOperateurCard(Operateur.mtnMomo)),
            ]),
            const SizedBox(height: 16),

            // ── Numéro de téléphone ─────────────────────────
            Text('Numéro $_operateurNom *',
              style: const TextStyle(fontSize: 9, color: _grey,
                  letterSpacing: 0.5, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Row(children: [
              // Préfixe +237
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 11),
                decoration: BoxDecoration(
                  border: Border.all(
                      color: const Color(0xFFDDE8DD), width: 0.5),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(7),
                    bottomLeft: Radius.circular(7),
                  ),
                  color: const Color(0xFFF7FAF7),
                ),
                child: Text('🇨🇲 +237',
                  style: TextStyle(fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _operateurColor)),
              ),
              // Champ numéro
              Expanded(
                child: TextFormField(
                  controller: _telCtrl,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(fontSize: 13, color: _dark,
                      letterSpacing: 1),
                  decoration: InputDecoration(
                    hintText: _telPlaceholder,
                    hintStyle: const TextStyle(color: _grey, fontSize: 12),
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(7),
                        bottomRight: Radius.circular(7),
                      ),
                      borderSide: BorderSide(
                          color: Color(0xFFDDE8DD), width: 0.5),
                    ),
                    enabledBorder: const OutlineInputBorder(
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(7),
                        bottomRight: Radius.circular(7),
                      ),
                      borderSide: BorderSide(
                          color: Color(0xFFDDE8DD), width: 0.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(7),
                        bottomRight: Radius.circular(7),
                      ),
                      borderSide: BorderSide(
                          color: _operateurColor, width: 1.5),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 11),
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty) {
                      return 'Entrez votre numéro';
                    }
                    if (val.length < 9) {
                      return 'Numéro invalide (9 chiffres)';
                    }
                    return null;
                  },
                ),
              ),
            ]),
            const SizedBox(height: 6),
            const Text('⚠️ Solde minimum requis : 5 000 FCFA',
              style: TextStyle(fontSize: 10, color: _grey)),
            const SizedBox(height: 20),

            // ── Bouton Payer (UC8) ───────────────────────────
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _loading ? null : _onPayer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _operateurColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _loading
                    // Indicateur de chargement pendant la transaction
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        'Payer ${widget.concours.fraisFormate} FCFA',
                        style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
            const SizedBox(height: 8),

            // Note sécurité
            const Center(
              child: Text(
                ' Transaction sécurisée — Aucun frais supplémentaire',
                style: TextStyle(fontSize: 10, color: _grey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Carte opérateur Mobile Money ─────────────────────────────
  // UC7 — Sélectionner Mobile Money et saisir son numéro
  Widget _buildOperateurCard(Operateur op) {
    final isOm    = op == Operateur.orangeMoney;
    final isSelected = _operateur == op;
    final color   = isOm ? _orange : _yellow;
    final bgColor = isOm
        ? const Color(0xFFFF6600)
        : const Color(0xFFFFC107);
    final textColor = isOm ? Colors.white : const Color(0xFF7A4900);

    return GestureDetector(
      onTap: () => setState(() {
        _operateur = op;
        _telCtrl.clear(); // Vide le numéro quand on change d'opérateur
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.05)
              : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? color : const Color(0xFFE8EDE8),
            width: isSelected ? 1.5 : 0.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Icône opérateur
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(isOm ? 'OM' : 'MTN',
                    style: TextStyle(fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: textColor)),
                ),
                // Radio button
                Container(
                  width: 14, height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? color : Colors.transparent,
                    border: Border.all(
                      color: isSelected ? color : _grey,
                      width: 1.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(isOm ? 'Orange Money' : 'MTN Mobile Money',
              style: const TextStyle(fontSize: 12,
                  fontWeight: FontWeight.bold, color: _dark)),
            const SizedBox(height: 2),
            Text(isOm
                ? 'Numéro commençant par 69X'
                : 'Numéro commençant par 67X',
              style: const TextStyle(fontSize: 9, color: _grey)),
          ],
        ),
      ),
    );
  }
}
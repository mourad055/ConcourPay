// ============================================================
// FICHIER : lib/features/confirmation/pages/confirmation_page.dart
//
// RÔLE    : Page de confirmation — UC12, UC13, UC14
//           UC12 — Marquer l'inscription comme payée
//           UC13 — Envoyer SMS et email de confirmation
//           UC14 — Télécharger le reçu de paiement (PDF)
//
// FLUX    : PaiementPage → ConfirmationPage (fin du parcours)
//
// ============================================================

import 'package:flutter/material.dart';
import '../../../data/models/concours_model.dart';
import '../../concours/pages/accueil_page.dart';

// Couleurs locales
const _green      = Color(0xFF1B8A4A);
const _greenLight = Color(0xFFE8F5EE);
const _dark       = Color(0xFF111111);
const _grey       = Color(0xFF888888);
const _background = Color(0xFFF7FAF7);

class ConfirmationPage extends StatelessWidget {
  // Données transmises depuis PaiementPage
  final ConcoursModel concours;
  final String nomComplet;
  final String numeroInscription;
  final String operateur;
  final String numeroPaiement;

  const ConfirmationPage({
    super.key,
    required this.concours,
    required this.nomComplet,
    required this.numeroInscription,
    required this.operateur,
    required this.numeroPaiement,
  });

  // ── Génère un numéro de reçu depuis le N° d'inscription ────
  String get _numeroRecu => 'REC-${numeroInscription.substring(4)}';

  // ── Date du jour formatée ──────────────────────────────────
  String get _datePaiement {
    final now = DateTime.now();
    return '${now.day.toString().padLeft(2,'0')}/'
           '${now.month.toString().padLeft(2,'0')}/'
           '${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: Column(
        children: [
          // Navbar avec toutes les étapes complétées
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
                      children: [
                        // ── Icône succès ──────────────────────
                        _buildSuccesHeader(),
                        const SizedBox(height: 16),

                        // ── UC12 : N° d'inscription ───────────
                        _buildNumeroInscription(),
                        const SizedBox(height: 12),

                        // ── Détails inscription + paiement ────
                        _buildDetails(context),
                        const SizedBox(height: 12),

                        // ── UC13 : Notifications SMS + Email ──
                        _buildNotifications(),
                        const SizedBox(height: 12),

                        // ── UC14 : Aperçu reçu PDF ────────────
                        _buildRecuPreview(),
                        const SizedBox(height: 16),

                        // ── Boutons d'action ──────────────────
                        _buildActions(context),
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
          // Logos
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

          // Toutes les étapes complétées en vert
          ...[
            '① Concours', '② Inscription',
            '③ Paiement', '④ Confirmation'
          ].map((s) => Row(children: [
            if (s != '① Concours')
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: Text('──',
                  style: TextStyle(color: Color(0xFFDDDDDD), fontSize: 10)),
              ),
            Text(s,
              style: const TextStyle(
                fontSize: 10, color: _green, fontWeight: FontWeight.bold)),
          ])),

          const Spacer(),
          const SizedBox(width: 100),
        ],
      ),
    );
  }

  // ── En-tête succès ───────────────────────────────────────
  Widget _buildSuccesHeader() {
    return Column(
      children: [
        // Icône verte animée
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: _greenLight,
            shape: BoxShape.circle,
            border: Border.all(color: _green, width: 2.5),
          ),
          alignment: Alignment.center,
          child: const Text('✅', style: TextStyle(fontSize: 30)),
        ),
        const SizedBox(height: 14),

        const Text('Paiement confirmé !',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold,
              color: _dark)),
        const SizedBox(height: 6),

        Text(
          'Votre inscription au concours ${concours.sigle} 2025 est officiellement validée.\n'
          'Conservez votre numéro d\'inscription ci-dessous.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, color: _grey, height: 1.7),
        ),
      ],
    );
  }

  // ── UC12 : Numéro d'inscription ──────────────────────────
  Widget _buildNumeroInscription() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: _green,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          const Text('VOTRE NUMÉRO D\'INSCRIPTION OFFICIEL',
            style: TextStyle(
              color: Color(0xBBFFFFFF), fontSize: 10,
              letterSpacing: 1,
            )),
          const SizedBox(height: 6),
          Text(numeroInscription,
            style: const TextStyle(
              color: Colors.white, fontSize: 24,
              fontWeight: FontWeight.bold, letterSpacing: 2,
            )),
        ],
      ),
    );
  }

  // ── Détails inscription et paiement ─────────────────────
  Widget _buildDetails(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Détails inscription
        Expanded(child: _detailCard(
          title: '🎓 Détails inscription',
          rows: [
            ('CANDIDAT', nomComplet, false),
            ('CONCOURS', '${concours.sigle} 2025', false),
            ('DATE', _datePaiement, false),
            ('N° INSCRIPTION', numeroInscription, true),
          ],
        )),
        const SizedBox(width: 12),
        // Détails paiement
        Expanded(child: _detailCard(
          title: '💳 Détails paiement',
          rows: [
            ('MONTANT', '${concours.fraisFormate} FCFA', false),
            ('OPÉRATEUR', operateur, false),
            ('NUMÉRO', numeroPaiement, false),
            ('STATUT', '✓ Validé', true),
          ],
        )),
      ],
    );
  }

  // Card de détails
  Widget _detailCard({
    required String title,
    required List<(String, String, bool)> rows,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE8EDE8), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold,
                color: _green)),
          const SizedBox(height: 10),
          ...rows.map((row) => Container(
            padding: const EdgeInsets.symmetric(vertical: 5),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: rows.last == row
                      ? Colors.transparent
                      : const Color(0xFFEEEEEE),
                  width: 0.5,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(row.$1,
                  style: const TextStyle(fontSize: 9, color: _grey,
                      letterSpacing: 0.3)),
                Text(row.$2,
                  style: TextStyle(
                    fontSize: 10, fontWeight: FontWeight.bold,
                    color: row.$3 ? _green : _dark,
                  )),
              ],
            ),
          )),
        ],
      ),
    );
  }

  // ── UC13 : Notifications envoyées ────────────────────────
  Widget _buildNotifications() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE8EDE8), width: 0.5),
      ),
      child: Row(
        children: [
          _notifItem('📱', 'SMS ENVOYÉ', numeroPaiement),
          _divider(),
          _notifItem('✉️', 'EMAIL ENVOYÉ', 'Votre adresse email'),
          _divider(),
          _notifItem('📄', 'REÇU DISPONIBLE', 'Format PDF officiel'),
        ],
      ),
    );
  }

  Widget _notifItem(String icon, String titre, String sub) {
    return Expanded(
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 4),
          Text(titre,
            style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold,
                color: _dark, letterSpacing: 0.3)),
          const SizedBox(height: 2),
          Text(sub,
            style: const TextStyle(fontSize: 9, color: _grey),
            textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _divider() => Container(
    width: 0.5, height: 40,
    color: const Color(0xFFEEEEEE),
  );

  // ── UC14 : Aperçu du reçu PDF ────────────────────────────
  Widget _buildRecuPreview() {
    return ClipRect(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE8EDE8), width: 0.5),
        ),
        child: Column(
          children: [
            // En-tête du reçu (fond vert)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: _green,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('REÇU OFFICIEL',
                      style: TextStyle(color: Color(0x99FFFFFF),
                          fontSize: 8, letterSpacing: 1)),
                    const Text('ConcoursPay',
                      style: TextStyle(color: Colors.white,
                          fontSize: 14, fontWeight: FontWeight.bold)),
                  ]),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    const Text('N° REÇU',
                      style: TextStyle(color: Color(0x99FFFFFF),
                          fontSize: 8, letterSpacing: 1)),
                    Text(_numeroRecu,
                      style: const TextStyle(color: Colors.white,
                          fontSize: 12, fontWeight: FontWeight.bold)),
                  ]),
                ],
              ),
            ),

            // Corps du reçu
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  // Grille 2x2
                  Row(children: [
                    Expanded(child: _recuField('CANDIDAT', nomComplet)),
                    const SizedBox(width: 10),
                    Expanded(child: _recuField('CONCOURS',
                        '${concours.sigle} 2025')),
                  ]),
                  const SizedBox(height: 8),
                  Row(children: [
                    Expanded(child: _recuField('N° INSCRIPTION',
                        numeroInscription)),
                    const SizedBox(width: 10),
                    Expanded(child: _recuField('DATE PAIEMENT',
                        _datePaiement)),
                  ]),
                  const SizedBox(height: 10),

                  // Total
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: _greenLight,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('MONTANT PAYÉ',
                          style: TextStyle(fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1B3A20),
                              letterSpacing: 0.5)),
                        Text('${concours.fraisFormate} FCFA',
                          style: const TextStyle(fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _green)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _recuField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
          style: const TextStyle(fontSize: 8, color: _grey,
              letterSpacing: 0.3)),
        const SizedBox(height: 2),
        Text(value,
          style: const TextStyle(fontSize: 10,
              fontWeight: FontWeight.bold, color: _dark)),
      ],
    );
  }

  // ── Boutons d'action ─────────────────────────────────────
  Widget _buildActions(BuildContext context) {
    return Row(
      children: [
        // UC14 — Télécharger reçu PDF
        Expanded(
          flex: 2,
          child: ElevatedButton.icon(
            onPressed: () {
              // TODO : implémenter le téléchargement PDF
              // En production : appel API → ApiService().getRecuUrl()
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Téléchargement du reçu PDF...'),
                  backgroundColor: _green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _green,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            icon: const Icon(Icons.download, size: 16),
            label: const Text('Télécharger le reçu PDF',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(width: 10),

        // Retour à l'accueil
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const AccueilPage()),
              (route) => false,
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: const BorderSide(color: Color(0xFFE8EDE8), width: 0.5),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('🏠 Accueil',
              style: TextStyle(fontSize: 11, color: _dark)),
          ),
        ),
        const SizedBox(width: 10),

        // Nouveau concours
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const AccueilPage()),
              (route) => false,
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: const BorderSide(color: _green, width: 0.5),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('🔄 Nouveau concours',
              style: TextStyle(fontSize: 11, color: _green)),
          ),
        ),
      ],
    );
  }
}
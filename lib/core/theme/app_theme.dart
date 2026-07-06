// ============================================================
// RÔLE    : Définit le thème global de ConcoursPay
//           Plateforme de paiement des frais de concours
//           via Mobile Money (Orange Money / MTN MoMo)
//
// BASÉ SUR : Diagramme UC — Candidat → 14 cas d'utilisation
// CHARTE   : Vert #1B8A4A | Noir #111111 | Police Space Mono
// ============================================================

import 'package:flutter/material.dart';

// ── Toutes les couleurs de l'application ────────────────────
class AppColors {
  // Couleur principale — vert institutionnel (imposé)
  static const Color green       = Color(0xFF1B8A4A);
  // Vert clair — fonds de cards et badges
  static const Color greenLight  = Color(0xFFE8F5EE);
  // Vert bordure — séparateurs, contours
  static const Color greenBorder = Color(0xFFC8E8D2);

  // Noir principal — textes titres (imposé)
  static const Color dark        = Color(0xFF111111);
  // Gris — textes secondaires, placeholders
  static const Color grey        = Color(0xFF888888);
  // Gris clair — bordures neutres
  static const Color greyLight   = Color(0xFFE8EDE8);

  // Fond général de l'app
  static const Color background  = Color(0xFFF7FAF7);
  // Fond blanc — cards, sidebar, formulaires
  static const Color white       = Color(0xFFFFFFFF);

  // Orange Money — UC7 : sélection opérateur
  static const Color orange      = Color(0xFFFF6600);
  // MTN Mobile Money — UC7 : sélection opérateur
  static const Color yellow      = Color(0xFFFFCC00);

  // Succès — UC12 : inscription marquée payée
  static const Color success     = Color(0xFF16A349);
  // Erreur — validation formulaires UC4/UC5
  static const Color error       = Color(0xFFDC2626);
}

// ── Thème global passé à MaterialApp ────────────────────────
class AppTheme {
  /// Retourne le ThemeData complet de l'application
  static ThemeData get theme => ThemeData(
    
    //fontFamily: 'SpaceMono',

    // Schéma de couleurs basé sur le vert principal
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.green,
      primary:   AppColors.green,
    ),

    // Material Design 3
    useMaterial3: true,

    // Fond général
    scaffoldBackgroundColor: AppColors.background,

    // ── AppBar (Navbar fixe en haut) ─────────────────────────
    appBarTheme: const AppBarTheme(
      backgroundColor:  AppColors.white,
      elevation:        1,
      shadowColor:      Color(0x1A000000),
      foregroundColor:  AppColors.dark,
      titleTextStyle: TextStyle(
        fontFamily:  'SpaceMono',
        fontWeight:  FontWeight.w700,
        fontSize:    16,
        color:       AppColors.dark,
      ),
    ),

    // ── Bouton principal vert (ex: S'inscrire, Payer) ────────
    // Utilisé dans UC3, UC5, UC7, UC10
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.green,
        foregroundColor: AppColors.white,
        elevation:       0,
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical:   14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(
          fontFamily:  'SpaceMono',
          fontWeight:  FontWeight.w700,
          fontSize:    12,
          letterSpacing: 0.5,
        ),
      ),
    ),

    // ── Bouton secondaire avec bordure (ex: Connexion) ───────
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.green,
        side: const BorderSide(
          color: AppColors.green,
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: const TextStyle(
          fontFamily:   'SpaceMono',
          fontWeight:   FontWeight.w700,
          fontSize:     12,
          letterSpacing: 0.5,
        ),
      ),
    ),

    // ── Champs de saisie (formulaires UC4) ───────────────────
    inputDecorationTheme: InputDecorationTheme(
      filled:    true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical:   12,
      ),
      // Bordure par défaut
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: Color(0xFFDDE8DD),
          width: 1.5,
        ),
      ),
      // Bordure active (focus)
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: AppColors.green,
          width: 2,
        ),
      ),
      // Bordure erreur — validation UC5
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: AppColors.error,
          width: 1.5,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(
          color: AppColors.error,
          width: 2,
        ),
      ),
      // Style du texte indicatif
      hintStyle: const TextStyle(
        color:      AppColors.grey,
        fontFamily: 'SpaceMono',
        fontSize:   12,
      ),
      // Style du label flottant
      labelStyle: const TextStyle(
        color:      AppColors.grey,
        fontFamily: 'SpaceMono',
        fontSize:   12,
      ),
    ),
  );
}
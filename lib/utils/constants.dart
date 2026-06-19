import 'package:flutter/material.dart';

// ============= COULEURS =============
class AppColors {
  // Couleurs principales
  static const primaryTeal = Color(0xFF009688);
  static const secondaryTeal = Color(0xFF26A69A);
  static const thirdTeal = Color(0xFFB2DFDB);
  static const accentGreen = Color(0xFF4CAF50);
  static const accentBlue = Color(0xFF2196F3);
  static const accentOrange = Color(0xFFFF9800);

  // Status colors
  static const successColor = Color(0xFF4CAF50);
  static const warningColor = Color(0xFFFF9800);
  static const errorRed = Color(0xFFE57373);
  static const infoColor = Color(0xFF2196F3);

  // Surfaces
  static const surfaceWhite = Color(0xFFFFFFFF);
  static const surfaceLight = Color(0xFFF5F5F5);
  static const surfaceDark = Color(0xFF1E1E1E);
  static const cardBackground = Color(0xFFFFFFFF);

  // Texte
  static const textPrimary = Color(0xFF212121);
  static const textSecondary = Color(0xFF757575);
  static const textGrey = Color(0xFF757575);
  static const textDisabled = Color(0xFFBDBDBD);

  // Gradients
  static const primaryGradient = LinearGradient(
    colors: [primaryTeal, secondaryTeal],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const successGradient = LinearGradient(
    colors: [accentGreen, Color(0xFF66BB6A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// ============= STRINGS =============
class AppStrings {
  // App
  static const appName = 'HealthyLife';
  static const appVersion = '1.0.0';
  static const welcomeMessage = 'Bonjour ! Prêt pour une journée saine ?';

  // Navigation
  static const navHome = 'Accueil';
  static const navHabits = 'Habitudes';
  static const navAppointments = 'Rendez-vous';
  static const navMedications = 'Médicaments';
  static const navProfile = 'Profil';

  // Messages vides
  static const noHabits = 'Aucune habitude définie.';
  static const noAppointments = 'Aucun rendez-vous ajouté.';
  static const noMedications = 'Aucun médicament ajouté.';
  static const noDataToday = 'Rien de prévu aujourd\'hui';

  // Auth
  static const loginTitle = 'Connectez-vous';
  static const loginSubtitle = 'Commencez votre suivi santé';
  static const registerTitle = 'Créez un compte';
  static const registerSubtitle = 'Rejoignez HealthyLife';
  static const nameLabel = 'Nom complet';
  static const emailLabel = 'Email';
  static const passwordLabel = 'Mot de passe';
  static const confirmPasswordLabel = 'Confirmer mot de passe';
  static const loginButton = 'Se connecter';
  static const registerButton = 'S\'inscrire';
  static const noAccount = 'Pas de compte ? S\'inscrire';
  static const hasAccount = 'Déjà un compte ? Se connecter';
  static const forgotPassword = 'Mot de passe oublié ?';
  static const biometricLogin = 'Connexion biométrique';
  static const logout = 'Se déconnecter';

  // Success messages
  static const successLogin = 'Connexion réussie !';
  static const successRegister = 'Inscription réussie !';
  static const habitAdded = 'Habitude ajoutée !';
  static const habitCompleted = 'Bravo ! 🎉';
  static const habitReset = 'Réinitialisée';
  static const appointmentAdded = 'Rendez-vous ajouté !';
  static const medicineAdded = 'Médicament ajouté !';
  static const medicineTaken = 'Pris ! 💊';
  static const medicineNotTaken = 'Non pris';

  // Error messages
  static const errorGeneral = 'Une erreur est survenue';
  static const errorEmail = 'Email invalide';
  static const errorPasswordShort = 'Minimum 6 caractères';
  static const errorPasswordsMismatch = 'Les mots de passe ne correspondent pas';
  static const errorEmailExists = 'Email déjà utilisé';
  static const errorCreds = 'Email ou mot de passe incorrect';
  static const errorUnregistered = 'Compte introuvable';
  static const errorRequired = 'Champ requis';
  static const dateFutureError = 'Date invalide';

  // Actions
  static const add = 'Ajouter';
  static const edit = 'Modifier';
  static const delete = 'Supprimer';
  static const cancel = 'Annuler';
  static const save = 'Enregistrer';
  static const confirm = 'Confirmer';
  static const deleteConfirm = 'Confirmer la suppression ?';
  static const habitDeleted = 'Habitude supprimée';
  static const appointmentDeleted = 'Rendez-vous supprimé';
  static const medicineDeleted = 'Médicament supprimé';

  // Habits
  static const addHabit = 'Ajouter une habitude';
  static const editHabit = 'Modifier l\'habitude';
  static const habitName = 'Nom de l\'habitude';
  static const habitDescription = 'Description (optionnel)';
  static const habitTarget = 'Objectif';
  static const habitUnit = 'Unité';
  static const todayOnly = 'Aujourd\'hui seulement';
  static const allHabits = 'Toutes les habitudes';

  // Appointments
  static const addAppointment = 'Ajouter un rendez-vous';
  static const editAppointment = 'Modifier le rendez-vous';
  static const appointmentDoctorName = 'Médecin';
  static const appointmentSpeciality = 'Spécialité';
  static const appointmentDate = 'Date';
  static const appointmentTime = 'Heure';
  static const appointmentDiseaseType = 'Type de maladie';
  static const appointmentNotes = 'Notes (optionnel)';
  static const upcomingOnly = 'À venir';
  static const pastAppointments = 'Passés';

  // Medications
  static const addMedicine = 'Ajouter un médicament';
  static const editMedicine = 'Modifier le médicament';
  static const medicineName = 'Nom du médicament';
  static const medicineDosage = 'Dosage';
  static const medicineFrequency = 'Fréquence';
  static const medicineTimeSlots = 'Horaires de prise';
  static const medicineStartDate = 'Date de début';
  static const medicineEndDate = 'Date de fin (optionnel)';
  static const medicineNotes = 'Notes (optionnel)';
  static const activeMedications = 'Actifs';
  static const inactiveMedications = 'Inactifs';

  // Stats
  static const statsToday = 'Aujourd\'hui';
  static const statsWeek = 'Cette semaine';
  static const statsMonth = 'Ce mois';
  static const completionRate = 'Taux de réussite';
  static const streak = 'Série';
  static const days = 'jours';
}

// ============= TAILLES =============
class AppSizes {
  // Padding
  static const double paddingXSmall = 4.0;
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;
  static const double defaultPadding = 24.0;

  // Border radius
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXLarge = 24.0;
  static const double cardRadius = 12.0;

  // Heights
  static const double buttonHeight = 50.0;
  static const double inputHeight = 56.0;
  static const double appBarHeight = 56.0;
  static const double bottomNavHeight = 60.0;

  // Icon sizes
  static const double iconSizeXSmall = 16.0;
  static const double iconSizeSmall = 20.0;
  static const double iconSizeMedium = 24.0;
  static const double iconSizeLarge = 48.0;
  static const double iconSizeXLarge = 80.0;

  // Font sizes
  static const double fontSizeCaption = 12.0;
  static const double fontSizeBody = 14.0;
  static const double fontSizeBodyLarge = 16.0;
  static const double fontSizeTitle = 18.0;
  static const double fontSizeTitleLarge = 20.0;
  static const double fontSizeHeadline = 24.0;
  static const double fontSizeHeadlineLarge = 32.0;

  // Spacing
  static const double spacingXSmall = 4.0;
  static const double spacingSmall = 8.0;
  static const double spacingMedium = 16.0;
  static const double spacingLarge = 24.0;
  static const double listSpacing = 16.0;
  static const double gridSpacing = 16.0;

  // Elevation
  static const double elevationLow = 2.0;
  static const double elevationMedium = 4.0;
  static const double elevationHigh = 8.0;
  static const double cardElevation = 4.0;
}

// ============= CONSTANTES =============
class AppConstants {
  // Database
  static const String dbName = 'healthylife.db';
  static const int dbVersion = 1;

  // SharedPreferences keys
  static const String userIdKey = 'user_id';
  static const String userEmailKey = 'user_email';
  static const String userNameKey = 'user_name';
  static const String isLoggedInKey = 'is_logged_in';
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language';

  // Validation
  static const int minPasswordLength = 6;
  static const int maxNameLength = 50;
  static const int maxDescriptionLength = 200;

  // Notifications
  static const int notificationChannelId = 1;
  static const String notificationChannelName = 'Médicaments';
  static const String notificationChannelDescription = 'Rappels de prise de médicaments';

  // Habits icons
  static const Map<String, IconData> habitIcons = {
    'water': Icons.water_drop,
    'exercise': Icons.fitness_center,
    'sleep': Icons.bed,
    'meditation': Icons.self_improvement,
    'reading': Icons.menu_book,
    'steps': Icons.directions_walk,
    'food': Icons.restaurant,
    'vitamin': Icons.medication,
    'check': Icons.check_circle,
  };

  // Medication frequencies
  static const List<String> medicationFrequencies = [
    'Quotidien',
    'Deux fois par jour',
    'Trois fois par jour',
    'Hebdomadaire',
    'Au besoin',
  ];

  // Time slots
  static const List<String> defaultTimeSlots = [
    '08:00',
    '12:00',
    '18:00',
    '22:00',
  ];

  // Habit units
  static const List<String> habitUnits = [
    'fois',
    'verres',
    'minutes',
    'heures',
    'pas',
    'pages',
    'km',
  ];
}

// ============= VALIDATION =============
class AppValidation {
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.errorRequired;
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return AppStrings.errorEmail;
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.errorRequired;
    }
    if (value.length < AppConstants.minPasswordLength) {
      return AppStrings.errorPasswordShort;
    }
    return null;
  }

  static String? validateRequired(String? value, [String? fieldName]) {
    if (value == null || value.isEmpty) {
      return fieldName != null ? '$fieldName requis' : AppStrings.errorRequired;
    }
    return null;
  }

  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.errorRequired;
    }
    if (value.length > AppConstants.maxNameLength) {
      return 'Maximum ${AppConstants.maxNameLength} caractères';
    }
    return null;
  }
}
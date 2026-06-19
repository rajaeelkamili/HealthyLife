// lib/services/notification_service.dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:permission_handler/permission_handler.dart';
import '../models/appointment.dart';
import '../models/medicine.dart';
import '../utils/constants.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._init();
  final FlutterLocalNotificationsPlugin _notifications =
  FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  NotificationService._init();

  /// Initialiser le service de notifications
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Initialiser les timezones
      tz.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Africa/Casablanca')); // Maroc

      // Configuration Android
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

      // Configuration iOS
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      // Initialiser les notifications
      await _notifications.initialize(
        settings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Demander les permissions
      await _requestPermissions();

      _isInitialized = true;
      print('✅ NotificationService initialisé avec succès');
    } catch (e) {
      print('❌ Erreur initialisation notifications: $e');
      // Ne pas bloquer l'app si les notifications échouent
      _isInitialized = false;
    }
  }

  /// Demander les permissions de notification
  Future<bool> _requestPermissions() async {
    try {
      // Vérifier si déjà accordé
      if (await Permission.notification.isGranted) {
        print('✅ Permission notifications déjà accordée');
        return true;
      }

      // Demander la permission
      final status = await Permission.notification.request();

      if (status.isGranted) {
        print('✅ Permission notifications accordée');

        // Demander permission pour alarmes exactes (Android 12+)
        try {
          final androidPlugin = _notifications
              .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

          if (androidPlugin != null) {
            await androidPlugin.requestExactAlarmsPermission();
            print('✅ Permission alarmes exactes demandée');
          }
        } catch (e) {
          print('⚠️ Erreur permission alarmes exactes: $e');
        }

        return true;
      } else {
        print('❌ Permission notifications refusée');
        return false;
      }
    } catch (e) {
      print('❌ Erreur demande permissions: $e');
      return false;
    }
  }

  /// Callback quand une notification est tapée
  void _onNotificationTapped(NotificationResponse response) {
    print('📱 Notification tapée: ${response.payload}');
    // TODO: Gérer la navigation selon le payload
  }

  // ==================== MÉDICAMENTS ====================

  /// Planifier les notifications pour un médicament
  Future<void> scheduleMedicineNotifications(Medicine medicine) async {
    if (!_isInitialized) {
      print('⚠️ Service notifications non initialisé');
      await initialize();
    }

    if (!medicine.isActive) return;

    try {
      // Annuler les anciennes notifications
      await cancelMedicineNotifications(medicine.id!);

      final now = DateTime.now();

      // Planifier pour chaque horaire
      for (int i = 0; i < medicine.timeSlots.length; i++) {
        try {
          final timeSlot = medicine.timeSlots[i];
          final parts = timeSlot.split(':');
          final hour = int.parse(parts[0]);
          final minute = int.parse(parts[1]);

          // Date/heure de la première notification
          DateTime scheduledDate = DateTime(
            now.year,
            now.month,
            now.day,
            hour,
            minute,
          );

          // Si l'heure est passée aujourd'hui, commencer demain
          if (scheduledDate.isBefore(now)) {
            scheduledDate = scheduledDate.add(const Duration(days: 1));
          }

          // Vérifier si c'est avant la date de fin
          if (medicine.endDate != null && scheduledDate.isAfter(medicine.endDate!)) {
            continue;
          }

          // ID unique pour chaque horaire
          final notificationId = (medicine.id! * 100) + i;

          await _notifications.zonedSchedule(
            notificationId,
            '💊 ${medicine.name}',
            '${medicine.dosage} - Il est temps de prendre votre médicament',
            tz.TZDateTime.from(scheduledDate, tz.local),
            NotificationDetails(
              android: AndroidNotificationDetails(
                'medicines_channel',
                'Médicaments',
                channelDescription: AppConstants.notificationChannelDescription,
                importance: Importance.high,
                priority: Priority.high,
                icon: '@mipmap/ic_launcher',
                color: AppColors.primaryTeal,
                playSound: true,
                enableVibration: true,
              ),
              iOS: const DarwinNotificationDetails(
                presentAlert: true,
                presentBadge: true,
                presentSound: true,
              ),
            ),
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            matchDateTimeComponents: _getDateTimeComponents(medicine.frequency),
            payload: 'medicine_${medicine.id}_$timeSlot',
          );

          print('✅ Notification médicament planifiée: ID $notificationId');
        } catch (e) {
          print('❌ Erreur planification médicament slot $i: $e');
        }
      }
    } catch (e) {
      print('❌ Erreur globale planification médicament: $e');
    }
  }

  /// Annuler les notifications d'un médicament
  Future<void> cancelMedicineNotifications(int medicineId) async {
    if (!_isInitialized) return;

    try {
      // Annuler toutes les notifications du médicament (jusqu'à 10 horaires)
      for (int i = 0; i < 10; i++) {
        final notificationId = (medicineId * 100) + i;
        await _notifications.cancel(notificationId);
      }
      print('✅ Notifications médicament $medicineId annulées');
    } catch (e) {
      print('❌ Erreur annulation notifications médicament: $e');
    }
  }

  /// Déterminer les composants de date selon la fréquence
  DateTimeComponents? _getDateTimeComponents(String frequency) {
    switch (frequency.toLowerCase()) {
      case 'quotidien':
      case 'daily':
      case 'deux fois par jour':
      case 'trois fois par jour':
        return DateTimeComponents.time;
      case 'hebdomadaire':
      case 'weekly':
        return DateTimeComponents.dayOfWeekAndTime;
      default:
        return DateTimeComponents.time;
    }
  }

  // ==================== RENDEZ-VOUS ====================

  /// Planifier une notification pour un rendez-vous
  Future<void> scheduleAppointmentNotification(Appointment appointment) async {
    if (!_isInitialized) {
      print('⚠️ Service notifications non initialisé pour rendez-vous');
      await initialize();
    }

    if (!appointment.reminderEnabled) {
      print('ℹ️ Rappels désactivés pour ce rendez-vous');
      return;
    }

    if (appointment.date.isBefore(DateTime.now())) {
      print('ℹ️ Rendez-vous dans le passé, pas de notification');
      return;
    }

    try {
      // Annuler l'ancienne notification
      await cancelAppointmentNotification(appointment.id!);

      // Calculer l'heure du rappel
      final reminderTime = appointment.date.subtract(
        Duration(minutes: appointment.reminderMinutesBefore),
      );

      // Vérifier que le rappel est dans le futur
      if (reminderTime.isBefore(DateTime.now())) {
        print('ℹ️ Heure de rappel déjà passée');
        return;
      }

      await _notifications.zonedSchedule(
        appointment.id!,
        '📅 Rendez-vous avec : ${appointment.doctorName}',
        'Dans ${appointment.reminderMinutesBefore} minutes',
        tz.TZDateTime.from(reminderTime, tz.local),
        NotificationDetails(
          android: AndroidNotificationDetails(
            'appointments_channel',
            'Rendez-vous',
            channelDescription: 'Rappels de rendez-vous médicaux',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            color: AppColors.accentBlue,
            playSound: true,
            enableVibration: true,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: 'appointment_${appointment.id}',
      );

      print('✅ Notification rendez-vous planifiée: ID ${appointment.id}');
    } catch (e) {
      print('❌ Erreur planification notification rendez-vous: $e');
      // Ne pas bloquer l'ajout du rendez-vous si la notification échoue
    }
  }

  /// Annuler la notification d'un rendez-vous
  Future<void> cancelAppointmentNotification(int appointmentId) async {
    if (!_isInitialized) return;

    try {
      await _notifications.cancel(appointmentId);
      print('✅ Notification rendez-vous $appointmentId annulée');
    } catch (e) {
      print('❌ Erreur annulation notification rendez-vous: $e');
    }
  }

  // ==================== HABITUDES ====================

  /// Rappel quotidien pour compléter les habitudes
  Future<void> scheduleDailyHabitReminder({
    int hour = 20,
    int minute = 0,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      final now = DateTime.now();
      DateTime scheduledDate = DateTime(now.year, now.month, now.day, hour, minute);

      // Si l'heure est passée, planifier pour demain
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      await _notifications.zonedSchedule(
        999, // ID fixe pour le rappel quotidien
        '🎯 HealthyLife',
        'N\'oubliez pas de compléter vos habitudes du jour !',
        tz.TZDateTime.from(scheduledDate, tz.local),
        NotificationDetails(
          android: AndroidNotificationDetails(
            'habits_channel',
            'Habitudes',
            channelDescription: 'Rappels quotidiens pour vos habitudes',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            icon: '@mipmap/ic_launcher',
            color: AppColors.accentGreen,
            playSound: true,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'daily_habit_reminder',
      );

      print('✅ Rappel quotidien habitudes planifié');
    } catch (e) {
      print('❌ Erreur planification rappel habitudes: $e');
    }
  }

  /// Annuler le rappel quotidien des habitudes
  Future<void> cancelDailyHabitReminder() async {
    if (!_isInitialized) return;

    try {
      await _notifications.cancel(999);
      print('✅ Rappel quotidien habitudes annulé');
    } catch (e) {
      print('❌ Erreur annulation rappel habitudes: $e');
    }
  }

  // ==================== UTILITAIRES ====================

  /// Afficher une notification immédiate (test)
  Future<void> showNotificationNow({
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      await _notifications.show(
        DateTime.now().millisecondsSinceEpoch % 100000,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'instant_channel',
            'Notifications instantanées',
            channelDescription: 'Notifications de test',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: payload,
      );
      print('✅ Notification immédiate envoyée');
    } catch (e) {
      print('❌ Erreur notification immédiate: $e');
    }
  }

  /// Obtenir toutes les notifications en attente
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    if (!_isInitialized) return [];

    try {
      return await _notifications.pendingNotificationRequests();
    } catch (e) {
      print('❌ Erreur récupération notifications en attente: $e');
      return [];
    }
  }

  /// Annuler toutes les notifications
  Future<void> cancelAllNotifications() async {
    if (!_isInitialized) return;

    try {
      await _notifications.cancelAll();
      print('✅ Toutes les notifications annulées');
    } catch (e) {
      print('❌ Erreur annulation toutes notifications: $e');
    }
  }

  /// Vérifier si les notifications sont autorisées
  Future<bool> areNotificationsEnabled() async {
    try {
      return await Permission.notification.isGranted;
    } catch (e) {
      print('❌ Erreur vérification permissions: $e');
      return false;
    }
  }
}
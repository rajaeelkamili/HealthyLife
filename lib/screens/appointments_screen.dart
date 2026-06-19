import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/appointment.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../utils/database_helper.dart';
import '../utils/constants.dart';
import '../widgets/appointment_card.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({Key? key}) : super(key: key);

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen>
    with TickerProviderStateMixin {
  List<Appointment> _appointments = [];
  bool _showUpcomingOnly = true;
  bool _isLoading = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
    _loadAppointments();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadAppointments() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    if (authService.userId == null) return;

    setState(() => _isLoading = true);

    try {
      final apps = await DatabaseHelper.instance.getAppointments(
        authService.userId!,
        upcomingOnly: _showUpcomingOnly,
      );

      if (mounted) {
        setState(() {
          _appointments = apps;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur chargement: $e'),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    }
  }

  Future<void> _addAppointment(Appointment newApp) async {
    try {
      // 1. Créer d'abord le rendez-vous dans la BD
      final createdApp = await DatabaseHelper.instance.createAppointment(newApp);
      print('✅ Rendez-vous créé avec ID: ${createdApp.id}');

      // 2. Essayer de planifier la notification (sans bloquer si ça échoue)
      try {
        await NotificationService.instance.scheduleAppointmentNotification(createdApp);
        print('✅ Notification planifiée');
      } catch (notifError) {
        print('⚠️ Erreur notification (rendez-vous quand même créé): $notifError');
      }

      // 3. Mettre à jour l'interface
      if (mounted) {
        setState(() => _appointments.add(createdApp));
        _appointments.sort((a, b) => a.date.compareTo(b.date));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Expanded(child: Text(AppStrings.appointmentAdded)),
              ],
            ),
            backgroundColor: AppColors.successColor,
          ),
        );
      }
    } catch (e) {
      print('❌ Erreur ajout rendez-vous: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur ajout: $e'),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    }
  }

  // Planifier plusieurs notifications pour un rendez-vous
  Future<void> _scheduleMultipleNotifications(Appointment appointment) async {
    final baseId = appointment.id! % 100000;

    try {
      // Notification 1 jour avant à 20h
      final oneDayBefore = DateTime(
        appointment.date.year,
        appointment.date.month,
        appointment.date.day - 1,
        20,
        0,
      );

      if (oneDayBefore.isAfter(DateTime.now())) {
        await NotificationService.instance.showNotificationNow(
          title: 'Rappel de rendez-vous',
          body: 'Demain: ${appointment.doctorName} - ${appointment.diseaseType}}',
        );
      }
    } catch (e) {
      print('Erreur notification 1 jour: $e');
    }

    try {
      // Notification le matin du rendez-vous (8h)
      if (appointment.isToday == false) {
        final morningNotif = DateTime(
          appointment.date.year,
          appointment.date.month,
          appointment.date.day,
          8,
          0,
        );

        if (morningNotif.isAfter(DateTime.now())) {
          // Planifier pour le matin
        }
      }
    } catch (e) {
      print('Erreur notification matin: $e');
    }
  }

  Future<void> _toggleComplete(int index) async {
    final appointment = _appointments[index];
    final updatedAppointment = appointment.copyWith(
      isCompleted: !appointment.isCompleted,
    );

    try {
      await DatabaseHelper.instance.updateAppointment(updatedAppointment);

      if (mounted) {
        setState(() => _appointments[index] = updatedAppointment);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              updatedAppointment.isCompleted
                  ? 'Rendez-vous marqué comme effectué'
                  : 'Rendez-vous marqué comme non effectué',
            ),
            backgroundColor: updatedAppointment.isCompleted
                ? AppColors.successColor
                : AppColors.warningColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    }
  }

  Future<void> _deleteAppointment(int index) async {
    final appointment = _appointments[index];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text('Supprimer le rendez-vous', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Êtes-vous sûr de vouloir supprimer ce rendez-vous avec ${appointment.doctorName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler', style: TextStyle(color: Colors.grey[700])),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorRed,
            ),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await NotificationService.instance.cancelAppointmentNotification(appointment.id!);
        await DatabaseHelper.instance.deleteAppointment(appointment.id!);

        if (mounted) {
          setState(() => _appointments.removeAt(index));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(AppStrings.appointmentDeleted),
              backgroundColor: AppColors.warningColor,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erreur: $e'),
              backgroundColor: AppColors.errorRed,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF0F4F3),
      appBar: AppBar(
        title: Text(
          'Rendez-vous',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Color(0xFF00897B),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAppointments,
            tooltip: 'Actualiser',
          ),
          PopupMenuButton<bool>(
            icon: Icon(
              _showUpcomingOnly ? Icons.upcoming : Icons.calendar_month,
            ),
            tooltip: 'Filtrer',
            onSelected: (value) {
              setState(() => _showUpcomingOnly = value);
              _loadAppointments();
            },
            itemBuilder: (context) => [
              CheckedPopupMenuItem(
                value: true,
                checked: _showUpcomingOnly,
                child: const Text(AppStrings.upcomingOnly),
              ),
              CheckedPopupMenuItem(
                value: false,
                checked: !_showUpcomingOnly,
                child: const Text(AppStrings.pastAppointments),
              ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : FadeTransition(
        opacity: _fadeAnimation,
        child: _appointments.isEmpty
            ? _buildEmptyState()
            : _buildAppointmentsList(),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddAppointmentDialog(context),
        backgroundColor: Color(0xFF00897B),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text('Ajouter', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        elevation: 4,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
        Container(
        padding: EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Color(0xFFB2DFDB),
          shape: BoxShape.circle,
        ),
            child : Icon(
              Icons.calendar_today_outlined,
              size: 80,
              color: Color(0xFF00695C),
            ),
        ),
        const SizedBox(height: 24),
            Text(
              AppStrings.noAppointments,
              style: TextStyle(
                fontSize: 24,
                color: Color(0xFF00695C),
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Appuyez sur + pour planifiez\nvotre premier rendez-vous médical',
              style: TextStyle(
                fontSize: AppSizes.fontSizeBody,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.paddingLarge),
            ElevatedButton.icon(
              onPressed: () => _showAddAppointmentDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Créer un rendez-vous'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryTeal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingLarge,
                  vertical: AppSizes.paddingMedium,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppointmentsList() {
    return RefreshIndicator(
      onRefresh: _loadAppointments,
      color: AppColors.primaryTeal,
      child: ListView.separated(
        padding: const EdgeInsets.all(AppSizes.paddingMedium),
        itemCount: _appointments.length,
        separatorBuilder: (context, index) => const SizedBox(
          height: AppSizes.paddingSmall,
        ),
        itemBuilder: (context, index) {
          final appointment = _appointments[index];
          return AppointmentCard(
            appointment: appointment,
            onComplete: !appointment.isCompleted
                ? () => _toggleComplete(index)
                : null,
            onDelete: () => _deleteAppointment(index),
          );
        },
      ),
    );
  }

  Future<void> _showAddAppointmentDialog(BuildContext context) async {
    final authService = Provider.of<AuthService>(context, listen: false);
    if (authService.userId == null) return;

    final formKey = GlobalKey<FormState>();
    final doctorController = TextEditingController();
    final specialityController = TextEditingController();
    final diseaseTypeController = TextEditingController();
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    TimeOfDay selectedTime = const TimeOfDay(hour: 9, minute: 0);
    final notesController = TextEditingController();


    return showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> pickDate() async {
              final picked = await showDatePicker(
                context: context,
                initialDate: selectedDate,
                firstDate: DateTime.now(),
                lastDate: DateTime(2030),
              );
              if (picked != null) {
                setDialogState(() => selectedDate = picked);
              }
            }

            Future<void> pickTime() async {
              final picked = await showTimePicker(
                context: context,
                initialTime: selectedTime,
              );
              if (picked != null) {
                setDialogState(() => selectedTime = picked);
              }
            }

            final dateTime = DateTime(
              selectedDate.year,
              selectedDate.month,
              selectedDate.day,
              selectedTime.hour,
              selectedTime.minute,
            );

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
              ),
              title: Row(
                children: const [
                  Icon(Icons.calendar_today, color: AppColors.primaryTeal),
                  SizedBox(width: AppSizes.paddingSmall),
                  Text(AppStrings.addAppointment),
                ],
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Docteur
                      TextFormField(
                        controller: doctorController,
                        decoration: const InputDecoration(
                          labelText: 'Nom du docteur',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Spécialité
                      TextFormField(
                        controller: specialityController,
                        decoration: const InputDecoration(
                          labelText: 'Spécialité',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.medical_services),
                        ),
                      ),
                      const SizedBox( height : 16),

                      // Tyoe de maladie
                      TextFormField(
                        controller: diseaseTypeController,
                        decoration: const InputDecoration(
                          labelText: 'Type de maladie / Raison',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.health_and_safety),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Date et heure
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: pickDate,
                              child: AbsorbPointer(
                                child: TextFormField(
                                  decoration: InputDecoration(
                                    labelText: AppStrings.appointmentDate,
                                    border: const OutlineInputBorder(),
                                    suffixIcon:
                                    const Icon(Icons.calendar_today),
                                    hintText: DateFormat('dd/MM/yyyy')
                                        .format(selectedDate),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSizes.paddingSmall),
                          Expanded(
                            child: GestureDetector(
                              onTap: pickTime,
                              child: AbsorbPointer(
                                child: TextFormField(
                                  decoration: InputDecoration(
                                    labelText: AppStrings.appointmentTime,
                                    border: const OutlineInputBorder(),
                                    suffixIcon:
                                    const Icon(Icons.access_time),
                                    hintText: selectedTime.format(context),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.paddingMedium),

                      // Notes
                      TextFormField(
                        controller: notesController,
                        decoration: const InputDecoration(
                          labelText: AppStrings.appointmentNotes,
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.note_outlined),
                        ),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(AppStrings.cancel),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      if (dateTime.isBefore(DateTime.now())) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(AppStrings.dateFutureError),
                            backgroundColor: AppColors.errorRed,
                          ),
                        );
                        return;
                      }


                      final newApp = Appointment(
                        doctorName: doctorController.text.trim(),
                        speciality: specialityController.text.trim(),
                        diseaseType: diseaseTypeController.text.trim(),
                        date: dateTime,
                        notes: notesController.text.trim().isEmpty
                            ? null
                            : notesController.text.trim(),
                        userId: authService.userId!,
                      );
                      _addAppointment(newApp);
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryTeal,
                  ),
                  child: const Text(AppStrings.add),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/appointment.dart';
import '../utils/constants.dart';

class AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final VoidCallback? onTap;
  final VoidCallback? onComplete;
  final VoidCallback? onDelete;

  const AppointmentCard({
    Key? key,
    required this.appointment,
    this.onTap,
    this.onComplete,
    this.onDelete,
  }) : super(key: key);

  String _getDaysUntil() {
    final now = DateTime.now();
    final appointmentDate = DateTime(
      appointment.date.year,
      appointment.date.month,
      appointment.date.day,
    );
    final today = DateTime(now.year, now.month, now.day);
    final difference = appointmentDate
        .difference(today)
        .inDays;

    if (difference == 0) return "Aujourd'hui";
    if (difference == 1) return "Dans 1 jour";
    if (difference > 1) return "Dans $difference jours";
    if (difference == -1) return "Il y a 1 jour";
    return "Il y a ${-difference} jours";
  }

    @override
    Widget build(BuildContext context) {
      final dateFormat = DateFormat('dd/MM/yyyy');
      final timeFormat = DateFormat('HH:mm');
      final daysUntil = _getDaysUntil();
      final isPast = appointment.date.isBefore(DateTime.now());

      return Card(
        elevation: 2,
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        color: AppColors.thirdTeal,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Icône + Nom docteur + Bouton supprimer
                Row(
                  children: [
                    // Icône calendrier
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primaryTeal ,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.calendar_today,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Info docteur
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                             'Dr. ${appointment.doctorName}',
                              style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                                color: Color(0xFF004D40),
                              ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            appointment.speciality,
                            style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                          ),
                        ],
                      ),
                    ),

                    // Bouton supprimer
                    if (onDelete != null)
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: onDelete,
                      ),
                  ],
                ),

                const SizedBox(height: 12),
                const Divider(color: Colors.white70),
                const SizedBox(height: 8),

                // Type
                Row(
                  children: [
                    const Icon(Icons.medical_services, size: 16,
                        color: Color(0xFF00695C)),
                    const SizedBox(width: 8),
                    const Text(
                      'Type de maladie / Raison : ',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF004D40),
                      ),
                    ),
                    Text(
                      appointment.diseaseType,
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Date et heure
                Row(
                  children: [
                    const Icon(
                        Icons.access_time, size: 16, color: Color(0xFF00695C)),
                    const SizedBox(width: 8),
                    const Text(
                      'Date: ',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF004D40),
                      ),
                    ),
                    Text(
                      '${dateFormat.format(appointment.date)} à ${timeFormat
                          .format(appointment.date)}',
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                  ],
                ),

                // Notes
                if (appointment.notes != null &&
                    appointment.notes!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                          Icons.note, size: 16, color: Color(0xFF00695C)),
                      const SizedBox(width: 8),
                      const Text(
                        'Notes: ',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF004D40),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          appointment.notes!,
                          style: TextStyle(color: Colors.grey[700]),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 12),

                // Badge "Dans X jours"
                if (!isPast)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTeal,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.notifications_active, size: 16,
                            color: Colors.white),
                        const SizedBox(width: 6),
                        Text(
                          daysUntil,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                // Badge effectué
                if (appointment.isCompleted)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.accentGreen,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle, size: 16,
                              color: Colors.white),
                          SizedBox(width: 6),
                          Text(
                            'Effectué',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ]
                    ),
                  ),

                // Badge "Aujourd'hui"
                if (appointment.isToday && !appointment.isCompleted) ...[
                  const SizedBox(height: AppSizes.paddingSmall),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.paddingSmall,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryTeal,
                      borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                    ),
                    child: const Text(
                      '📅 Aujourd\'hui',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: AppSizes.fontSizeCaption,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }
  }

// Widget helper pour les chips d'information
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingSmall,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: AppSizes.fontSizeBody,
                color: color,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
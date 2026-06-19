import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/medicine.dart';
import '../utils/constants.dart';

class MedicineCard extends StatelessWidget {
  final Medicine medicine;
  final VoidCallback? onTap;
  final Function(String timeSlot)? onTakeDose;
  final VoidCallback? onDelete;

  const MedicineCard({
    Key? key,
    required this.medicine,
    this.onTap,
    this.onTakeDose,
    this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final shouldTake = medicine.shouldTakeToday();
    final todayDoses = medicine.getTodayDoses();

    return Card(
      elevation: AppSizes.cardElevation,
      color: AppColors.thirdTeal,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.cardRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  // Icône médicament
                  Container(
                    padding: const EdgeInsets.all(AppSizes.paddingSmall),
                    decoration: BoxDecoration(
                      gradient: medicine.isActive
                          ? AppColors.primaryGradient
                          : LinearGradient(
                        colors: [Colors.grey[400]!, Colors.grey[600]!],
                      ),
                      borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
                    ),
                    child: const Icon(
                      Icons.medication,
                      color: Colors.white,
                      size: AppSizes.iconSizeMedium,
                    ),
                  ),
                  const SizedBox(width: AppSizes.paddingMedium),

                  // Nom et dosage
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          medicine.name,
                          style: TextStyle(
                            fontSize: AppSizes.fontSizeTitle,
                            fontWeight: FontWeight.bold,
                            color: medicine.isActive
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          medicine.dosage,
                          style: const TextStyle(
                            fontSize: AppSizes.fontSizeBody,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Bouton supprimer
                  if (onDelete != null)
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      color: AppColors.errorRed,
                      iconSize: AppSizes.iconSizeSmall,
                      onPressed: onDelete,
                    ),
                ],
              ),

              const SizedBox(height: AppSizes.paddingMedium),

              // Fréquence
              _InfoRow(
                icon: Icons.calendar_today,
                label: 'Fréquence',
                value: medicine.frequencyDisplay,
                color: AppColors.accentBlue,
              ),

              const SizedBox(height: AppSizes.paddingSmall),

              // Horaires de prise
              _InfoRow(
                icon: Icons.access_time,
                label: 'Horaires',
                value: medicine.timeSlotsDisplay,
                color: AppColors.accentOrange,
              ),

              // Dates de traitement
              if (medicine.hasEndDate) ...[
                const SizedBox(height: AppSizes.paddingSmall),
                _InfoRow(
                  icon: Icons.event,
                  label: 'Période',
                  value: '${DateFormat('dd/MM').format(medicine.startDate)} - ${DateFormat('dd/MM').format(medicine.endDate!)}',
                  color: AppColors.primaryTeal,
                ),
              ],

              // Notes
              if (medicine.notes != null && medicine.notes!.isNotEmpty) ...[
                const SizedBox(height: AppSizes.paddingSmall),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSizes.paddingSmall),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.note_outlined,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          medicine.notes!,
                          style: const TextStyle(
                            fontSize: AppSizes.fontSizeBody,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Prises d'aujourd'hui
              if (shouldTake && todayDoses.isNotEmpty) ...[
                const SizedBox(height: AppSizes.paddingMedium),
                const Text(
                  'Prises d\'aujourd\'hui :',
                  style: TextStyle(
                    fontSize: AppSizes.fontSizeBody,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSizes.paddingSmall),
                Wrap(
                  spacing: AppSizes.paddingSmall,
                  runSpacing: AppSizes.paddingSmall,
                  children: medicine.timeSlots.map((timeSlot) {
                    final now = DateTime.now();
                    final parts = timeSlot.split(':');
                    final doseTime = DateTime(
                      now.year,
                      now.month,
                      now.day,
                      int.parse(parts[0]),
                      int.parse(parts[1]),
                    );
                    final isPast = doseTime.isBefore(now);

                    return _DoseChip(
                      timeSlot: timeSlot,
                      isPast: isPast,
                      onTap: onTakeDose != null
                          ? () => onTakeDose!(timeSlot)
                          : null,
                    );
                  }).toList(),
                ),
              ],

              // Status badges
              const SizedBox(height: AppSizes.paddingSmall),
              Row(
                children: [
                  if (!medicine.isActive)
                    _StatusBadge(
                      label: 'Inactif',
                      color: Colors.grey,
                      icon: Icons.pause_circle_outline,
                    ),
                  if (medicine.isExpired)
                    _StatusBadge(
                      label: 'Expiré',
                      color: AppColors.errorRed,
                      icon: Icons.event_busy,
                    ),
                  if (!shouldTake && medicine.isActive && !medicine.isExpired)
                    _StatusBadge(
                      label: 'Pas aujourd\'hui',
                      color: AppColors.textSecondary,
                      icon: Icons.event_available,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Widget helper pour les lignes d'information
class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            fontSize: AppSizes.fontSizeBody,
            color: AppColors.textSecondary,
          ),
        ),
        Expanded(
          child: Text(
            value,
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
    );
  }
}

// Widget pour les chips de dose
class _DoseChip extends StatelessWidget {
  final String timeSlot;
  final bool isPast;
  final VoidCallback? onTap;

  const _DoseChip({
    required this.timeSlot,
    required this.isPast,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.paddingSmall,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: isPast
              ? Colors.grey[300]
              : AppColors.primaryTeal.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
          border: Border.all(
            color: isPast ? Colors.grey : AppColors.primaryTeal,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isPast ? Icons.check_circle : Icons.alarm,
              size: 16,
              color: isPast ? Colors.grey : AppColors.primaryTeal,
            ),
            const SizedBox(width: 4),
            Text(
              timeSlot,
              style: TextStyle(
                fontSize: AppSizes.fontSizeBody,
                color: isPast ? Colors.grey : AppColors.primaryTeal,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Widget pour les badges de status
class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const _StatusBadge({
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingSmall,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: AppSizes.fontSizeCaption,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
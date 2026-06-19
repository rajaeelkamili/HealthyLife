import 'package:flutter/material.dart';
import '../utils/constants.dart';

// Widget principal pour afficher les statistiques du dashboard
class StatsWidget extends StatelessWidget {
  final int totalHabits;
  final int completedHabits;
  final int totalAppointments;
  final int todayAppointments;
  final int activeMedications;

  const StatsWidget({
    Key? key,
    required this.totalHabits,
    required this.completedHabits,
    required this.totalAppointments,
    required this.todayAppointments,
    required this.activeMedications,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final completionRate = totalHabits > 0
        ? (completedHabits / totalHabits * 100).round()
        : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Titre
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSizes.paddingMedium),
          child: Text(
            'Résumé du jour',
            style: TextStyle(
              fontSize: AppSizes.fontSizeTitleLarge,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: AppSizes.paddingMedium),

        // Carte principale de progression
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingMedium),
          child: Container(
            padding: const EdgeInsets.all(AppSizes.paddingLarge),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryTeal.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                // Cercle de progression
                SizedBox(
                  width: 120,
                  height: 120,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Progress circulaire
                      SizedBox(
                        width: 120,
                        height: 120,
                        child: CircularProgressIndicator(
                          value: totalHabits > 0 ? completedHabits / totalHabits : 0,
                          strokeWidth: 12,
                          backgroundColor: Colors.white.withOpacity(0.3),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      ),
                      // Pourcentage au centre
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$completionRate%',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const Text(
                            'Complété',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.paddingMedium),

                // Texte de progression
                Text(
                  '$completedHabits sur $totalHabits habitudes',
                  style: const TextStyle(
                    fontSize: AppSizes.fontSizeBodyLarge,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: AppSizes.paddingLarge),

        // Grille de statistiques
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingMedium),
          child: Row(
            children: [
              Expanded(
                child: StatCard(
                  icon: Icons.fitness_center,
                  title: 'Habitudes',
                  value: '$totalHabits',
                  subtitle: 'au total',
                  color: AppColors.accentGreen,
                ),
              ),
              const SizedBox(width: AppSizes.paddingSmall),
              Expanded(
                child: StatCard(
                  icon: Icons.calendar_today,
                  title: 'RDV',
                  value: '$todayAppointments',
                  subtitle: 'aujourd\'hui',
                  color: AppColors.accentBlue,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSizes.paddingSmall),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingMedium),
          child: StatCard(
            icon: Icons.medication,
            title: 'Médicaments actifs',
            value: '$activeMedications',
            subtitle: 'à prendre régulièrement',
            color: AppColors.accentOrange,
            isWide: true,
          ),
        ),
      ],
    );
  }
}

// Widget pour une carte de statistique individuelle
class StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final bool isWide;

  const StatCard({
    Key? key,
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    this.isWide = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: AppSizes.elevationMedium,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      ),
      child: Container(
        padding: EdgeInsets.all(
          isWide ? AppSizes.paddingMedium : AppSizes.paddingSmall,
        ),
        child: isWide ? _buildWideLayout() : _buildCompactLayout(),
      ),
    );
  }

  Widget _buildCompactLayout() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AppSizes.paddingSmall),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: AppSizes.paddingSmall),
        Text(
          value,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          title,
          style: const TextStyle(
            fontSize: AppSizes.fontSizeBody,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: AppSizes.fontSizeCaption,
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildWideLayout() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(AppSizes.paddingMedium),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
          ),
          child: Icon(icon, color: color, size: 32),
        ),
        const SizedBox(width: AppSizes.paddingMedium),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: AppSizes.fontSizeBody,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: AppSizes.fontSizeCaption,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

// Widget pour afficher une série (streak)
class StreakWidget extends StatelessWidget {
  final int streakDays;
  final String habitName;

  const StreakWidget({
    Key? key,
    required this.streakDays,
    required this.habitName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: AppSizes.elevationMedium,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      ),
      child: Container(
        padding: const EdgeInsets.all(AppSizes.paddingMedium),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.accentOrange,
              AppColors.accentOrange.withOpacity(0.7),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.local_fire_department,
              color: Colors.white,
              size: 48,
            ),
            const SizedBox(width: AppSizes.paddingMedium),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$streakDays',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Padding(
                        padding: EdgeInsets.only(bottom: 6),
                        child: Text(
                          'jours',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    habitName,
                    style: const TextStyle(
                      fontSize: AppSizes.fontSizeBody,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const Text(
                    'Continuez comme ça ! 🔥',
                    style: TextStyle(
                      fontSize: AppSizes.fontSizeCaption,
                      color: Colors.white70,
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
}

// Widget pour un indicateur de progression simple
class ProgressIndicator extends StatelessWidget {
  final String label;
  final int current;
  final int target;
  final Color color;

  const ProgressIndicator({
    Key? key,
    required this.label,
    required this.current,
    required this.target,
    required this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final progress = target > 0 ? (current / target).clamp(0.0, 1.0) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: AppSizes.fontSizeBody,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              '$current / $target',
              style: TextStyle(
                fontSize: AppSizes.fontSizeBody,
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.paddingSmall),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
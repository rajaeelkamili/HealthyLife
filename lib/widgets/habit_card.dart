import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../utils/constants.dart';

class HabitCard extends StatelessWidget {
  final Habit habit;
  final VoidCallback? onTap;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback? onDelete;

  const HabitCard({
    Key? key,
    required this.habit,
    this.onTap,
    this.onIncrement,
    this.onDecrement,
    this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
              // Header avec icône et actions
              Row(
                children: [
                  // Icône de l'habitude
                  Container(
                    padding: const EdgeInsets.all(AppSizes.paddingSmall),
                    decoration: BoxDecoration(
                      color: habit.isCompleted
                          ? AppColors.successColor.withOpacity(0.1)
                          : AppColors.primaryTeal,
                      borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                    ),
                    child: Icon(
                      AppConstants.habitIcons[habit.icon] ?? Icons.check_circle,
                      color: habit.isCompleted
                          ? AppColors.successColor
                          : AppColors.surfaceWhite,
                      size: AppSizes.iconSizeMedium,
                    ),
                  ),
                  const SizedBox(width: AppSizes.paddingMedium),

                  // Titre et description
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.name,
                          style: const TextStyle(
                            fontSize: AppSizes.fontSizeTitle,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (habit.description != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            habit.description!,
                            style: const TextStyle(
                              fontSize: AppSizes.fontSizeBody,
                              color: AppColors.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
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

              // Barre de progression
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                child: LinearProgressIndicator(
                  value: habit.progress,
                  minHeight: 8,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    habit.isCompleted
                        ? AppColors.successColor
                        : AppColors.primaryTeal,
                  ),
                ),
              ),

              const SizedBox(height: AppSizes.paddingSmall),

              // Footer avec progression et boutons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Texte de progression
                  Text(
                    habit.progressText,
                    style: TextStyle(
                      fontSize: AppSizes.fontSizeBody,
                      color: habit.isCompleted
                          ? AppColors.successColor
                          : AppColors.textSecondary,
                      fontWeight: habit.isCompleted
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),

                  // Boutons d'incrémentation
                  if (!habit.isCompleted && onIncrement != null) ...[
                    Row(
                      children: [
                        if (habit.currentValue > 0 && onDecrement != null)
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            color: AppColors.errorRed,
                            iconSize: AppSizes.iconSizeMedium,
                            onPressed: onDecrement,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        const SizedBox(width: AppSizes.paddingSmall),
                        IconButton(
                          icon: const Icon(Icons.add_circle),
                          color: AppColors.primaryTeal,
                          iconSize: AppSizes.iconSizeMedium,
                          onPressed: onIncrement,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ],

                  // Badge complété
                  if (habit.isCompleted)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.paddingSmall,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.successColor,
                        borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                      ),
                      child: Row(
                        children: const [
                          Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 14,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Complété',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: AppSizes.fontSizeCaption,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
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

// Version compacte pour le dashboard
class HabitCardCompact extends StatelessWidget {
  final Habit habit;
  final VoidCallback? onTap;

  const HabitCardCompact({
    Key? key,
    required this.habit,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: AppSizes.elevationLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingSmall),
          child: Row(
            children: [
              // Icône
              Icon(
                AppConstants.habitIcons[habit.icon] ?? Icons.check_circle,
                color: habit.isCompleted
                    ? AppColors.successColor
                    : AppColors.primaryTeal,
                size: AppSizes.iconSizeMedium,
              ),
              const SizedBox(width: AppSizes.paddingSmall),

              // Nom et progression
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: const TextStyle(
                        fontSize: AppSizes.fontSizeBody,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      habit.progressText,
                      style: const TextStyle(
                        fontSize: AppSizes.fontSizeCaption,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              // Pourcentage circulaire
              CircularProgressIndicator(
                value: habit.progress,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                  habit.isCompleted
                      ? AppColors.successColor
                      : AppColors.primaryTeal,
                ),
                strokeWidth: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
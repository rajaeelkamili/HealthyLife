import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/habit.dart';
import '../services/auth_service.dart';
import '../utils/database_helper.dart';
import '../utils/constants.dart';
import '../widgets/habit_card.dart';

class HabitsScreen extends StatefulWidget {
  const HabitsScreen({Key? key}) : super(key: key);

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> with TickerProviderStateMixin {
  List<Habit> _habits = [];
  bool _showTodayOnly = true;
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
    _loadHabits();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadHabits() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    if (authService.userId == null) return;

    setState(() => _isLoading = true);

    try {
      List<Habit> habits;
      if (_showTodayOnly) {
        habits = await DatabaseHelper.instance.getHabitsForDate(
          authService.userId!,
          DateTime.now(),
        );
      } else {
        habits = await DatabaseHelper.instance.getAllHabits(authService.userId!);
      }

      if (mounted) {
        setState(() {
          _habits = habits;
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

  Future<void> _addHabit(Habit newHabit) async {
    try {
      final createdHabit = await DatabaseHelper.instance.createHabit(newHabit);

      if (mounted) {
        setState(() => _habits.add(createdHabit));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.habitAdded),
            backgroundColor: AppColors.successColor,
          ),
        );
      }
    } catch (e) {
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

  Future<void> _incrementHabit(int index) async {
    final habit = _habits[index];
    final updatedHabit = habit.increment();

    try {
      await DatabaseHelper.instance.updateHabit(updatedHabit);

      if (mounted) {
        setState(() => _habits[index] = updatedHabit);

        if (updatedHabit.isCompleted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(AppStrings.habitCompleted),
              backgroundColor: AppColors.successColor,
              duration: Duration(seconds: 2),
            ),
          );
        }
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

  Future<void> _decrementHabit(int index) async {
    final habit = _habits[index];
    final updatedHabit = habit.decrement();

    try {
      await DatabaseHelper.instance.updateHabit(updatedHabit);

      if (mounted) {
        setState(() => _habits[index] = updatedHabit);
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

  Future<void> _deleteHabit(int index) async {
    final habit = _habits[index];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.deleteConfirm),
        content: Text('Supprimer "${habit.name}" ?'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(AppStrings.cancel),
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
        await DatabaseHelper.instance.deleteHabit(habit.id!);

        if (mounted) {
          setState(() => _habits.removeAt(index));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(AppStrings.habitDeleted),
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
      appBar: AppBar(
        title: const Text('Mes Habitudes'),
        backgroundColor: AppColors.primaryTeal,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadHabits,
            tooltip: 'Actualiser',
          ),
          PopupMenuButton<bool>(
            icon: Icon(
              _showTodayOnly ? Icons.today : Icons.calendar_month,
            ),
            tooltip: 'Filtrer',
            onSelected: (value) {
              setState(() => _showTodayOnly = value);
              _loadHabits();
            },
            itemBuilder: (context) => [
              CheckedPopupMenuItem(
                value: true,
                checked: _showTodayOnly,
                child: const Text(AppStrings.todayOnly),
              ),
              CheckedPopupMenuItem(
                value: false,
                checked: !_showTodayOnly,
                child: const Text(AppStrings.allHabits),
              ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : FadeTransition(
        opacity: _fadeAnimation,
        child: _habits.isEmpty
            ? _buildEmptyState()
            : _buildHabitsList(),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddHabitDialog(context),
        backgroundColor: AppColors.primaryTeal,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Ajouter'),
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
            Icon(
              Icons.checklist_rounded,
              size: AppSizes.iconSizeXLarge,
              color: Colors.grey[400],
            ),
            const SizedBox(height: AppSizes.paddingMedium),
            Text(
              AppStrings.noHabits,
              style: TextStyle(
                fontSize: AppSizes.fontSizeTitleLarge,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.paddingSmall),
            Text(
              'Créez votre première habitude !',
              style: TextStyle(
                fontSize: AppSizes.fontSizeBody,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.paddingLarge),
            ElevatedButton.icon(
              onPressed: () => _showAddHabitDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Créer une habitude'),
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

  Widget _buildHabitsList() {
    return RefreshIndicator(
      onRefresh: _loadHabits,
      color: AppColors.primaryTeal,
      child: ListView.separated(
        padding: const EdgeInsets.all(AppSizes.paddingMedium),
        itemCount: _habits.length,
        separatorBuilder: (context, index) => const SizedBox(
          height: AppSizes.paddingSmall,
        ),
        itemBuilder: (context, index) {
          final habit = _habits[index];
          return HabitCard(
            habit: habit,
            onIncrement: () => _incrementHabit(index),
            onDecrement: habit.currentValue > 0
                ? () => _decrementHabit(index)
                : null,
            onDelete: () => _deleteHabit(index),
          );
        },
      ),
    );
  }

  Future<void> _showAddHabitDialog(BuildContext context) async {
    final authService = Provider.of<AuthService>(context, listen: false);
    if (authService.userId == null) return;

    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final targetController = TextEditingController(text: '1');
    String selectedIcon = 'check_circle';
    String selectedUnit = 'fois';

    return showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
              ),
              title: Row(
                children: [
                  Icon(
                    AppConstants.habitIcons[selectedIcon],
                    color: AppColors.primaryTeal,
                  ),
                  const SizedBox(width: AppSizes.paddingSmall),
                  const Text(AppStrings.addHabit),
                ],
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nom
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: AppStrings.habitName,
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.label_outline),
                        ),
                        validator: (value) => AppValidation.validateRequired(value),
                      ),
                      const SizedBox(height: AppSizes.paddingMedium),

                      // Description
                      TextFormField(
                        controller: descriptionController,
                        decoration: const InputDecoration(
                          labelText: AppStrings.habitDescription,
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.description_outlined),
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: AppSizes.paddingMedium),

                      // Objectif et unité
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: targetController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: AppStrings.habitTarget,
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.flag_outlined),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Requis';
                                }
                                if (int.tryParse(value) == null) {
                                  return 'Nombre invalide';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: AppSizes.paddingSmall),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: selectedUnit,
                              decoration: const InputDecoration(
                                labelText: AppStrings.habitUnit,
                                border: OutlineInputBorder(),
                              ),
                              items: AppConstants.habitUnits.map((unit) {
                                return DropdownMenuItem(
                                  value: unit,
                                  child: Text(unit),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setDialogState(() => selectedUnit = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.paddingMedium),

                      // Sélection d'icône
                      const Text(
                        'Icône :',
                        style: TextStyle(
                          fontSize: AppSizes.fontSizeBody,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSizes.paddingSmall),
                      Wrap(
                        spacing: AppSizes.paddingSmall,
                        runSpacing: AppSizes.paddingSmall,
                        children: AppConstants.habitIcons.entries.map((entry) {
                          final isSelected = entry.key == selectedIcon;
                          return InkWell(
                            onTap: () {
                              setDialogState(() => selectedIcon = entry.key);
                            },
                            child: Container(
                              padding: const EdgeInsets.all(AppSizes.paddingSmall),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primaryTeal
                                    : Colors.grey[200],
                                borderRadius: BorderRadius.circular(
                                  AppSizes.radiusSmall,
                                ),
                              ),
                              child: Icon(
                                entry.value,
                                color: isSelected ? Colors.white : Colors.grey[600],
                                size: 24,
                              ),
                            ),
                          );
                        }).toList(),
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
                      final newHabit = Habit(
                        name: nameController.text.trim(),
                        description: descriptionController.text.trim().isEmpty
                            ? null
                            : descriptionController.text.trim(),
                        icon: selectedIcon,
                        targetValue: int.parse(targetController.text),
                        unit: selectedUnit,
                        date: DateTime.now(),
                        userId: authService.userId!,
                      );
                      _addHabit(newHabit);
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

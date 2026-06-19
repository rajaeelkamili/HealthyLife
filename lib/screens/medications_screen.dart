import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/medicine.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../utils/database_helper.dart';
import '../utils/constants.dart';
import '../widgets/medicine_card.dart';

class MedicationsScreen extends StatefulWidget {
  const MedicationsScreen({Key? key}) : super(key: key);

  @override
  State<MedicationsScreen> createState() => _MedicationsScreenState();
}

class _MedicationsScreenState extends State<MedicationsScreen>
    with TickerProviderStateMixin {
  List<Medicine> _medicines = [];
  bool _showActiveOnly = true;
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
    _loadMedicines();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadMedicines() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    if (authService.userId == null) return;

    setState(() => _isLoading = true);

    try {
      final meds = await DatabaseHelper.instance.getMedicines(
        authService.userId!,
        activeOnly: _showActiveOnly,
      );

      if (mounted) {
        setState(() {
          _medicines = meds;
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

  Future<void> _addMedicine(Medicine newMed) async {
    try {
      final createdMed = await DatabaseHelper.instance.createMedicine(newMed);
      await NotificationService.instance.scheduleMedicineNotifications(createdMed);
      if (mounted) {
        setState(() => _medicines.add(createdMed));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.medicineAdded),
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

  Future<void> _takeDose(Medicine medicine, String timeSlot) async {
    final authService = Provider.of<AuthService>(context, listen: false);
    if (authService.userId == null) return;

    try {
      final now = DateTime.now();
      final parts = timeSlot.split(':');
      final scheduledTime = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(parts[0]),
        int.parse(parts[1]),
      );

      await DatabaseHelper.instance.logMedicineTaken(
        medicine.id!,
        authService.userId!,
        scheduledTime,
      );

      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.medicineTaken),
            backgroundColor: AppColors.successColor,
            duration: Duration(seconds: 2),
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

  Future<void> _toggleActive(int index) async {
    final medicine = _medicines[index];
    final updatedMedicine = medicine.copyWith(
      isActive: !medicine.isActive,
    );

    try {
      await DatabaseHelper.instance.updateMedicine(updatedMedicine);

      if (mounted) {
        setState(() => _medicines[index] = updatedMedicine);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              updatedMedicine.isActive
                  ? 'Médicament réactivé'
                  : 'Médicament désactivé',
            ),
            backgroundColor: updatedMedicine.isActive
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

  Future<void> _deleteMedicine(int index) async {
    final medicine = _medicines[index];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.deleteConfirm),
        content: Text('Supprimer "${medicine.name}" ?'),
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
        await NotificationService.instance.cancelMedicineNotifications(medicine.id!);
        await DatabaseHelper.instance.deleteMedicine(medicine.id!);

        if (mounted) {
          setState(() => _medicines.removeAt(index));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(AppStrings.medicineDeleted),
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
        title: const Text('Mes Médicaments'),
        backgroundColor: AppColors.primaryTeal,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMedicines,
            tooltip: 'Actualiser',
          ),
          PopupMenuButton<bool>(
            icon: Icon(
              _showActiveOnly ? Icons.medication : Icons.medication_liquid,
            ),
            tooltip: 'Filtrer',
            onSelected: (value) {
              setState(() => _showActiveOnly = value);
              _loadMedicines();
            },
            itemBuilder: (context) => [
              CheckedPopupMenuItem(
                value: true,
                checked: _showActiveOnly,
                child: const Text(AppStrings.activeMedications),
              ),
              CheckedPopupMenuItem(
                value: false,
                checked: !_showActiveOnly,
                child: const Text(AppStrings.inactiveMedications),
              ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : FadeTransition(
        opacity: _fadeAnimation,
        child: _medicines.isEmpty
            ? _buildEmptyState()
            : _buildMedicinesList(),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddMedicineDialog(context),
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
              Icons.medication_outlined,
              size: AppSizes.iconSizeXLarge,
              color: Colors.grey[400],
            ),
            const SizedBox(height: AppSizes.paddingMedium),
            Text(
              AppStrings.noMedications,
              style: TextStyle(
                fontSize: AppSizes.fontSizeTitleLarge,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.paddingSmall),
            Text(
              'Ajoutez votre premier médicament',
              style: TextStyle(
                fontSize: AppSizes.fontSizeBody,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.paddingLarge),
            ElevatedButton.icon(
              onPressed: () => _showAddMedicineDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Créer un médicament'),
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

  Widget _buildMedicinesList() {
    return RefreshIndicator(
      onRefresh: _loadMedicines,
      color: AppColors.primaryTeal,
      child: ListView.separated(
        padding: const EdgeInsets.all(AppSizes.paddingMedium),
        itemCount: _medicines.length,
        separatorBuilder: (context, index) => const SizedBox(
          height: AppSizes.paddingSmall,
        ),
        itemBuilder: (context, index) {
          final medicine = _medicines[index];
          return MedicineCard(
            medicine: medicine,
            onTakeDose: (timeSlot) => _takeDose(medicine, timeSlot),
            onDelete: () => _deleteMedicine(index),
          );
        },
      ),
    );
  }

  Future<void> _showAddMedicineDialog(BuildContext context) async {
    final authService = Provider.of<AuthService>(context, listen: false);
    if (authService.userId == null) return;

    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final dosageController = TextEditingController();
    final notesController = TextEditingController();
    String selectedFrequency = AppConstants.medicationFrequencies[0];
    List<String> selectedTimeSlots = ['08:00'];
    DateTime startDate = DateTime.now();
    DateTime? endDate;

    return showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> pickStartDate() async {
              final picked = await showDatePicker(
                context: context,
                initialDate: startDate,
                firstDate: DateTime.now(),
                lastDate: DateTime(2030),
              );
              if (picked != null) {
                setDialogState(() => startDate = picked);
              }
            }

            Future<void> pickEndDate() async {
              final picked = await showDatePicker(
                context: context,
                initialDate: endDate ?? startDate.add(const Duration(days: 30)),
                firstDate: startDate,
                lastDate: DateTime(2030),
              );
              if (picked != null) {
                setDialogState(() => endDate = picked);
              }
            }

            Future<void> pickTimeSlot(int index) async {
              final picked = await showTimePicker(
                context: context,
                initialTime: TimeOfDay(
                  hour: int.parse(selectedTimeSlots[index].split(':')[0]),
                  minute: int.parse(selectedTimeSlots[index].split(':')[1]),
                ),
              );
              if (picked != null) {
                setDialogState(() {
                  selectedTimeSlots[index] =
                  '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                });
              }
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
              ),
              title: Row(
                children: const [
                  Icon(Icons.medication, color: AppColors.primaryTeal),
                  SizedBox(width: AppSizes.paddingSmall),
                  Text(AppStrings.addMedicine),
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
                          labelText: AppStrings.medicineName,
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.medication_outlined),
                        ),
                        validator: (value) =>
                            AppValidation.validateRequired(value),
                      ),
                      const SizedBox(height: AppSizes.paddingMedium),

                      // Dosage
                      TextFormField(
                        controller: dosageController,
                        decoration: const InputDecoration(
                          labelText: AppStrings.medicineDosage,
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.scale_outlined),
                          hintText: 'Ex: 500mg, 1 comprimé',
                        ),
                        validator: (value) =>
                            AppValidation.validateRequired(value),
                      ),
                      const SizedBox(height: AppSizes.paddingMedium),

                      // Fréquence
                      DropdownButtonFormField<String>(
                        value: selectedFrequency,
                        decoration: const InputDecoration(
                          labelText: AppStrings.medicineFrequency,
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.repeat),
                        ),
                        items: AppConstants.medicationFrequencies.map((freq) {
                          return DropdownMenuItem(
                            value: freq,
                            child: Text(freq),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => selectedFrequency = value);
                          }
                        },
                      ),
                      const SizedBox(height: AppSizes.paddingMedium),

                      // Horaires de prise
                      const Text(
                        AppStrings.medicineTimeSlots,
                        style: TextStyle(
                          fontSize: AppSizes.fontSizeBody,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppSizes.paddingSmall),
                      ...selectedTimeSlots.asMap().entries.map((entry) {
                        final index = entry.key;
                        final timeSlot = entry.value;
                        return Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppSizes.paddingSmall,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => pickTimeSlot(index),
                                  child: AbsorbPointer(
                                    child: TextFormField(
                                      decoration: InputDecoration(
                                        border: const OutlineInputBorder(),
                                        suffixIcon:
                                        const Icon(Icons.access_time),
                                        hintText: timeSlot,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (selectedTimeSlots.length > 1)
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  color: AppColors.errorRed,
                                  onPressed: () {
                                    setDialogState(() {
                                      selectedTimeSlots.removeAt(index);
                                    });
                                  },
                                ),
                            ],
                          ),
                        );
                      }).toList(),
                      TextButton.icon(
                        onPressed: () {
                          setDialogState(() {
                            selectedTimeSlots.add('12:00');
                          });
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Ajouter un horaire'),
                      ),
                      const SizedBox(height: AppSizes.paddingMedium),

                      // Dates
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: pickStartDate,
                              child: AbsorbPointer(
                                child: TextFormField(
                                  decoration: InputDecoration(
                                    labelText: AppStrings.medicineStartDate,
                                    border: const OutlineInputBorder(),
                                    suffixIcon:
                                    const Icon(Icons.calendar_today),
                                    hintText: DateFormat('dd/MM/yyyy')
                                        .format(startDate),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSizes.paddingSmall),
                          Expanded(
                            child: GestureDetector(
                              onTap: pickEndDate,
                              child: AbsorbPointer(
                                child: TextFormField(
                                  decoration: InputDecoration(
                                    labelText: AppStrings.medicineEndDate,
                                    border: const OutlineInputBorder(),
                                    suffixIcon: const Icon(Icons.event),
                                    hintText: endDate != null
                                        ? DateFormat('dd/MM/yyyy')
                                        .format(endDate!)
                                        : 'Optionnel',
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
                          labelText: AppStrings.medicineNotes,
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.note_outlined),
                        ),
                        maxLines: 2,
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
                      final newMed = Medicine(
                        name: nameController.text.trim(),
                        dosage: dosageController.text.trim(),
                        frequency: selectedFrequency,
                        timeSlots: selectedTimeSlots,
                        startDate: startDate,
                        endDate: endDate,
                        notes: notesController.text.trim().isEmpty
                            ? null
                            : notesController.text.trim(),
                        userId: authService.userId!,
                      );
                      _addMedicine(newMed);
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
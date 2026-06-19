import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../utils/database_helper.dart';
import '../utils/constants.dart';
import '../widgets/stats_widget.dart';
import '../widgets/habit_card.dart';
import 'appointments_screen.dart';
import 'habits_screen.dart';
import 'medications_screen.dart';
import 'settings_page.dart';


class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  int _totalHabits = 0;
  int _completedHabits = 0;
  int _totalAppointments = 0;
  int _todayAppointments = 0;
  int _activeMedications = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
    _loadDashboardData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboardData() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    if (authService.userId == null) return;

    setState(() => _isLoading = true);

    try {
      // Charger les statistiques des habitudes
      final habitsStats = await DatabaseHelper.instance.getHabitsStats(
        authService.userId!,
        DateTime.now(),
      );

      // Charger les rendez-vous
      final allAppointments = await DatabaseHelper.instance.getAppointments(
        authService.userId!,
      );
      final todayApps = await DatabaseHelper.instance.getTodayAppointments(
        authService.userId!,
      );

      // Charger les médicaments
      final medicines = await DatabaseHelper.instance.getMedicines(
        authService.userId!,
        activeOnly: true,
      );

      if (mounted) {
        setState(() {
          _totalHabits = habitsStats['total'] ?? 0;
          _completedHabits = habitsStats['completed'] ?? 0;
          _totalAppointments = allAppointments.length;
          _todayAppointments = todayApps.length;
          _activeMedications = medicines.length;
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

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Bonjour ${authService.userName?.split(' ').first ?? ''}'),
        backgroundColor: AppColors.primaryTeal,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDashboardData,
            tooltip: 'Actualiser',
          ),
          PopupMenuButton(
            icon: CircleAvatar(
              backgroundColor: Colors.white,
              child: Text(
                authService.userInitials,
                style: TextStyle(
                  color: AppColors.primaryTeal,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            itemBuilder: (context) => [
              PopupMenuItem(
                child: ListTile(
                  leading: const Icon(Icons.person),
                  title: const Text('Profil'),
                  contentPadding: EdgeInsets.zero,
                  onTap: () {
                    Navigator.pop(context);
                    // TODO: Navigate to profile screen
                  },
                ),
              ),
              PopupMenuItem(
                child: ListTile(
                  leading: const Icon(Icons.settings),
                  title: const Text('Paramètres'),
                  contentPadding: EdgeInsets.zero,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SettingsPage(email: authService.userEmail ?? ''),
                      ),
                    );
                  },
                ),
              ),
              PopupMenuItem(
                child: ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text(AppStrings.logout),
                  contentPadding: EdgeInsets.zero,
                  onTap: () async {
                    Navigator.pop(context);
                    await authService.logout();
                    if (context.mounted) {
                      Navigator.pushReplacementNamed(context, '/login');
                    }
                  },
                ),
              ),
            ],
          ),

        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : FadeTransition(
        opacity: _fadeAnimation,
        child: RefreshIndicator(
          onRefresh: _loadDashboardData,
          color: AppColors.primaryTeal,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header gradient
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(AppSizes.radiusLarge),
                      bottomRight: Radius.circular(AppSizes.radiusLarge),
                    ),
                  ),
                  padding: const EdgeInsets.all(AppSizes.paddingLarge),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.welcomeMessage,
                        style: const TextStyle(
                          fontSize: AppSizes.fontSizeTitleLarge,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: AppSizes.paddingSmall),
                      Text(
                        DateFormat('EEEE d MMMM yyyy', 'fr_FR')
                            .format(DateTime.now()),
                        style: const TextStyle(
                          fontSize: AppSizes.fontSizeBody,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.paddingLarge),

                // Stats Widget
                StatsWidget(
                  totalHabits: _totalHabits,
                  completedHabits: _completedHabits,
                  totalAppointments: _totalAppointments,
                  todayAppointments: _todayAppointments,
                  activeMedications: _activeMedications,
                ),

                const SizedBox(height: AppSizes.paddingLarge),

                // Navigation rapide
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.paddingMedium,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Accès rapide',
                        style: TextStyle(
                          fontSize: AppSizes.fontSizeTitleLarge,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSizes.paddingMedium),

                      // Grille de navigation
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: AppSizes.paddingMedium,
                        mainAxisSpacing: AppSizes.paddingMedium,
                        childAspectRatio: 1.2,
                        children: [
                          _buildQuickAccessCard(
                            context,
                            title: 'Habitudes',
                            subtitle: '$_totalHabits au total',
                            icon: Icons.favorite,
                            gradient: LinearGradient(
                              colors: [
                                AppColors.accentGreen,
                                AppColors.accentGreen.withOpacity(0.7),
                              ],
                            ),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const HabitsScreen(),
                              ),
                            ),
                          ),
                          _buildQuickAccessCard(
                            context,
                            title: 'Rendez-vous',
                            subtitle: '$_todayAppointments aujourd\'hui',
                            icon: Icons.calendar_today,
                            gradient: LinearGradient(
                              colors: [
                                AppColors.accentBlue,
                                AppColors.accentBlue.withOpacity(0.7),
                              ],
                            ),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AppointmentsScreen(),
                              ),
                            ),
                          ),
                          _buildQuickAccessCard(
                            context,
                            title: 'Médicaments',
                            subtitle: '$_activeMedications actifs',
                            icon: Icons.medication,
                            gradient: LinearGradient(
                              colors: [
                                AppColors.accentOrange,
                                AppColors.accentOrange.withOpacity(0.7),
                              ],
                            ),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const MedicationsScreen(),
                              ),
                            ),
                          ),
                          _buildQuickAccessCard(
                            context,
                            title: 'Statistiques',
                            subtitle: 'Voir plus',
                            icon: Icons.bar_chart,
                            gradient: LinearGradient(
                              colors: [
                                AppColors.primaryTeal,
                                AppColors.secondaryTeal,
                              ],
                            ),
                            onTap: () {
                              // TODO: Navigate to stats screen
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Fonctionnalité à venir'),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSizes.paddingLarge),

                // Actions rapides
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.paddingMedium,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Actions rapides',
                        style: TextStyle(
                          fontSize: AppSizes.fontSizeTitleLarge,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSizes.paddingMedium),
                      _buildActionButton(
                        context,
                        icon: Icons.add_circle_outline,
                        title: 'Ajouter une habitude',
                        color: AppColors.accentGreen,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const HabitsScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSizes.paddingSmall),
                      _buildActionButton(
                        context,
                        icon: Icons.event_available,
                        title: 'Planifier un rendez-vous',
                        color: AppColors.accentBlue,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AppointmentsScreen(),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSizes.paddingSmall),
                      _buildActionButton(
                        context,
                        icon: Icons.medication_liquid,
                        title: 'Ajouter un médicament',
                        color: AppColors.accentOrange,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MedicationsScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSizes.paddingLarge),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickAccessCard(
      BuildContext context, {
        required String title,
        required String subtitle,
        required IconData icon,
        required Gradient gradient,
        required VoidCallback onTap,
      }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(AppSizes.radiusLarge),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingMedium),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 40,
                color: Colors.white,
              ),
              const SizedBox(height: AppSizes.paddingSmall),
              Text(
                title,
                style: const TextStyle(
                  fontSize: AppSizes.fontSizeBodyLarge,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: AppSizes.fontSizeBody,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(
      BuildContext context, {
        required IconData icon,
        required String title,
        required Color color,
        required VoidCallback onTap,
      }) {
    return Card(
      elevation: AppSizes.elevationLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusMedium),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingMedium),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSizes.paddingSmall),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSmall),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: AppSizes.paddingMedium),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: AppSizes.fontSizeBodyLarge,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
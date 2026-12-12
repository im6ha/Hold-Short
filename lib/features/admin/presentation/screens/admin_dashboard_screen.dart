import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hold_short/core/widgets/app_language_selector.dart';
import 'package:hold_short/core/router/app_routes.dart';
import 'package:hold_short/features/admin/data/admin_repository.dart';
import 'package:hold_short/features/auth/logic/auth_cubit.dart';
import 'package:hold_short/features/incidents/data/incident_repository.dart';
import 'package:hold_short/l10n/app_strings.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late Future<AdminDashboardStats> _stats;

  @override
  void initState() {
    super.initState();
    _stats = _loadDashboard();
  }

  Future<AdminDashboardStats> _loadDashboard() async {
    final admin = context.read<AdminRepository>();
    final bundled = context.read<IncidentRepository>().bundledIncidents;
    await admin.bootstrapBundledIncidents(bundled);
    return admin.fetchDashboard();
  }

  void _refresh() => setState(() => _stats = _loadDashboard());

  Future<void> _refreshAndWait() async {
    final future = _loadDashboard();
    setState(() => _stats = future);
    try {
      await future;
    } catch (_) {
      // The FutureBuilder presents the error and a retry action.
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select((AuthCubit cubit) => cubit.state.user);
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.adminDashboard),
        actions: [
          const AppLanguageSelector(),
          IconButton(
            tooltip: AppStrings.adminSignOut,
            onPressed: () => context.read<AuthCubit>().signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshAndWait,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(AppStrings.adminWelcome(user?.nickname ?? AppStrings.adminAdministrator), style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(user?.email ?? '', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 24),
            FutureBuilder<AdminDashboardStats>(
              future: _stats,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppStrings.adminCouldNotLoadStats),
                          TextButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: Text(AppStrings.adminRetry)),
                        ],
                      ),
                    ),
                  );
                }
                if (!snapshot.hasData) return const Center(child: Padding(
                  padding: EdgeInsets.all(32), child: CircularProgressIndicator(),
                ));
                final stats = snapshot.data!;
                return LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth > 540 ? 2 : 1;
                    return GridView.count(
                      crossAxisCount: columns,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: columns == 2 ? 2.1 : 2.8,
                      children: [
                        _StatCard(title: AppStrings.adminTotalUsers, value: stats.usersTotal, icon: Icons.people_outline),
                        _StatCard(title: AppStrings.adminRegularUsers, value: stats.usersRegular, icon: Icons.person_outline),
                        _StatCard(title: AppStrings.adminProUsers, value: stats.usersPro, icon: Icons.workspace_premium_outlined),
                        _StatCard(title: AppStrings.adminAdmins, value: stats.usersAdmin, icon: Icons.admin_panel_settings_outlined),
                        _StatCard(title: AppStrings.adminManagedIncidents, value: stats.incidentsTotal, icon: Icons.flight_takeoff),
                      ],
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 24),
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                leading: const CircleAvatar(child: Icon(Icons.edit_note)),
                title: Text(AppStrings.adminManageIncidents, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(AppStrings.adminManageIncidentsSubtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.adminIncidents),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.title, required this.value, required this.icon});

  final String title;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Icon(icon, size: 28, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('$value', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                    Text(title, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

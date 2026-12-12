import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hold_short/features/admin/data/admin_repository.dart';
import 'package:hold_short/features/admin/presentation/screens/admin_incident_editor_screen.dart';
import 'package:hold_short/features/incidents/data/models/incident.dart';
import 'package:hold_short/features/incidents/data/incident_repository.dart';
import 'package:hold_short/l10n/app_strings.dart';

class AdminIncidentsScreen extends StatefulWidget {
  const AdminIncidentsScreen({super.key});

  @override
  State<AdminIncidentsScreen> createState() => _AdminIncidentsScreenState();
}

class _AdminIncidentsScreenState extends State<AdminIncidentsScreen> {
  late final AdminRepository _repository;
  late Future<List<Incident>> _incidents;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _repository = context.read<AdminRepository>();
    _incidents = _loadIncidents();
  }

  Future<List<Incident>> _loadIncidents() async {
    await _repository.bootstrapBundledIncidents(
      context.read<IncidentRepository>().bundledIncidents,
    );
    return _repository.fetchIncidents();
  }

  void _reload() => setState(() => _incidents = _loadIncidents());

  Future<void> _refreshAndWait() async {
    final future = _loadIncidents();
    setState(() => _incidents = future);
    try {
      await future;
    } catch (_) {
      // The FutureBuilder presents the error and a retry action.
    }
  }

  Future<void> _edit([Incident? incident]) async {
    final result = await showModalBottomSheet<Incident>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.96,
        child: AdminIncidentEditorScreen(incident: incident),
      ),
    );
    if (result == null || !mounted) return;
    setState(() => _busy = true);
    try {
      if (incident == null) {
        await _repository.createIncident(result);
      } else {
        await _repository.updateIncident(result);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(incident == null ? AppStrings.adminIncidentCreated : AppStrings.adminIncidentUpdated)));
      _reload();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.adminCouldNotSaveIncident(error.toString()))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(Incident incident) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppStrings.adminRemoveIncidentTitle),
        content: Text(AppStrings.adminRemoveIncidentBody(incident.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(AppStrings.cancelAction)),
          FilledButton.tonal(onPressed: () => Navigator.pop(context, true), child: Text(AppStrings.adminRemove)),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await _repository.deleteIncident(incident.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.adminIncidentRemoved)));
      _reload();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppStrings.adminCouldNotRemoveIncident(error.toString()))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back)),
        title: Text(AppStrings.adminManageIncidents),
        actions: [IconButton(onPressed: _reload, tooltip: AppStrings.adminRefresh, icon: const Icon(Icons.refresh))],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _busy ? null : () => _edit(),
        icon: const Icon(Icons.add),
        label: Text(AppStrings.adminAddIncident),
      ),
      body: Stack(
        children: [
          FutureBuilder<List<Incident>>(
            future: _incidents,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cloud_off_outlined, size: 44),
                        const SizedBox(height: 12),
                        Text(AppStrings.adminCouldNotLoadManagedIncidents),
                        TextButton(onPressed: _reload, child: Text(AppStrings.adminTryAgain)),
                      ],
                    ),
                  ),
                );
              }
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              final incidents = snapshot.data!;
              if (incidents.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.flight_takeoff_outlined, size: 48),
                        const SizedBox(height: 12),
                        Text(AppStrings.adminNoManagedIncidents, style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 6),
                        Text(AppStrings.adminCreateFirstIncident, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        FilledButton.icon(onPressed: _busy ? null : () => _edit(), icon: const Icon(Icons.add), label: Text(AppStrings.adminAddIncident)),
                      ],
                    ),
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: _refreshAndWait,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  itemCount: incidents.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final incident = incidents[index];
                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: CircleAvatar(child: Text(incident.year.toString().substring(2))),
                        title: Text(incident.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text('${incident.location} · ${AppStrings.incidentCategoryLabel(incident.category.name)}\n${AppStrings.incidentDecisionCount(incident.decisions.length)} · ${incident.isFree ? AppStrings.adminFree : AppStrings.adminPro}'),
                        isThreeLine: true,
                        trailing: PopupMenuButton<String>(
                          enabled: !_busy,
                          onSelected: (value) {
                            if (value == 'edit') _edit(incident);
                            if (value == 'delete') _delete(incident);
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(value: 'edit', child: ListTile(leading: Icon(Icons.edit_outlined), title: Text(AppStrings.adminEdit))),
                            PopupMenuItem(value: 'delete', child: ListTile(leading: Icon(Icons.delete_outline), title: Text(AppStrings.adminRemove))),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
          if (_busy) const Positioned.fill(child: ColoredBox(color: Color(0x33000000), child: Center(child: CircularProgressIndicator()))),
        ],
      ),
    );
  }
}

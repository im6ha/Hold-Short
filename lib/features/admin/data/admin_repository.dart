import 'package:hold_short/core/services/api_client.dart';
import 'package:hold_short/features/auth/data/auth_repository.dart';
import 'package:hold_short/features/incidents/data/models/incident.dart';
import 'package:hold_short/features/incidents/data/models/incident_serialization.dart';

class AdminDashboardStats {
  const AdminDashboardStats({
    required this.usersTotal,
    required this.usersAdmin,
    required this.usersPro,
    required this.usersRegular,
    required this.incidentsTotal,
  });

  factory AdminDashboardStats.fromJson(Map<String, dynamic> json) => AdminDashboardStats(
        usersTotal: (json['users_total'] as num? ?? 0).toInt(),
        usersAdmin: (json['users_admin'] as num? ?? 0).toInt(),
        usersPro: (json['users_pro'] as num? ?? 0).toInt(),
        usersRegular: (json['users_regular'] as num? ?? 0).toInt(),
        incidentsTotal: (json['incidents_total'] as num? ?? 0).toInt(),
      );

  final int usersTotal;
  final int usersAdmin;
  final int usersPro;
  final int usersRegular;
  final int incidentsTotal;
}

class AdminRepository {
  AdminRepository({required ApiClient api, required AuthRepository auth})
      : _api = api,
        _auth = auth;

  final ApiClient _api;
  final AuthRepository _auth;
  Future<void>? _bootstrapFuture;

  Future<AdminDashboardStats> fetchDashboard() async {
    final json = await _auth.withAccessToken((token) => _api.get('/api/admin/dashboard', token: token));
    return AdminDashboardStats.fromJson(json);
  }

  Future<void> bootstrapBundledIncidents(List<Incident> incidents) {
    final running = _bootstrapFuture;
    if (running != null) return running;
    final future = _auth.withAccessToken((token) => _api.post(
          '/api/admin/incidents/bootstrap',
          token: token,
          body: {'incidents': incidents.map(IncidentJson.toJson).toList()},
        )).then((_) {});
    _bootstrapFuture = future;
    return future.catchError((error) {
      _bootstrapFuture = null;
      throw error;
    });
  }

  Future<List<Incident>> fetchIncidents() async {
    final json = await _auth.withAccessToken((token) => _api.get('/api/admin/incidents', token: token));
    final raw = json['incidents'];
    if (raw is! List) throw const FormatException('Invalid incident response.');
    return raw.whereType<Map<String, dynamic>>().map(IncidentJson.fromJson).toList();
  }

  Future<void> createIncident(Incident incident) async {
    await _auth.withAccessToken((token) => _api.post(
          '/api/admin/incidents',
          token: token,
          body: incident.toJson(),
        ));
  }

  Future<void> updateIncident(Incident incident) async {
    await _auth.withAccessToken((token) => _api.put(
          '/api/admin/incidents/${Uri.encodeComponent(incident.id)}',
          token: token,
          body: incident.toJson(),
        ));
  }

  Future<void> deleteIncident(String id) async {
    await _auth.withAccessToken((token) => _api.delete(
          '/api/admin/incidents/${Uri.encodeComponent(id)}',
          token: token,
        ));
  }
}

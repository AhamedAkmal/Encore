import '../models/session_log_model.dart';
import '../services/session_api_service.dart';

class SessionRepository {
  final SessionApiService _apiService;
  SessionRepository({required SessionApiService apiService}) : _apiService = apiService;

  Future<List<SessionLogModel>> getSessions() => _apiService.getSessions();
  Future<List<SessionLogModel>> getSessionsByExperience(String experienceId) =>
      _apiService.getSessionsByExperience(experienceId);
  Future<SessionLogModel> createSession(SessionLogModel session) => _apiService.createSession(session);
  Future<SessionLogModel> updateSession(String id, SessionLogModel session) =>
      _apiService.updateSession(id, session);
  Future<void> deleteSession(String id) => _apiService.deleteSession(id);
}
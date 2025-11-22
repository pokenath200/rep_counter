import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/exercise.dart';
import '../models/session.dart';

class StorageService {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Custom Exercises
  static Future<void> saveCustomExercises(List<Exercise> exercises) async {
    final jsonList = exercises.map((e) => e.toJson()).toList();
    await _prefs.setString('custom_exercises', json.encode(jsonList));
  }

  static List<Exercise> getCustomExercises() {
    final jsonStr = _prefs.getString('custom_exercises');
    if (jsonStr == null) return [];
    
    final List<dynamic> jsonList = json.decode(jsonStr);
    return jsonList.map((j) => Exercise.fromJson(j)).toList();
  }

  // Session History
  static Future<void> saveSession(Session session) async {
    final sessions = getSessions();
    sessions.insert(0, session);
    
    final jsonList = sessions.map((s) => s.toJson()).toList();
    await _prefs.setString('sessions', json.encode(jsonList));
  }

  static List<Session> getSessions() {
    final jsonStr = _prefs.getString('sessions');
    if (jsonStr == null) return [];
    
    final List<dynamic> jsonList = json.decode(jsonStr);
    return jsonList.map((j) => Session.fromJson(j)).toList();
  }

  static Future<void> clearSessions() async {
    await _prefs.remove('sessions');
  }

  static Future<void> clearAllData() async {
    await _prefs.remove('sessions');
    await _prefs.remove('custom_exercises');
    await _prefs.remove('default_timer');
  }

  // Default Timer
  static Future<void> setDefaultTimer(int seconds) async {
    await _prefs.setInt('default_timer', seconds);
  }

  static int getDefaultTimer() {
    return _prefs.getInt('default_timer') ?? 1800; // 30 minutes default
  }
}
import 'package:flutter/material.dart';

import '../data/seed_data.dart';
import '../models/follow_up_item.dart';
import '../models/organizer.dart';
import '../models/workshop.dart';
import '../services/local_storage_service.dart';

class WorkivaStore extends ChangeNotifier {
  WorkivaStore({LocalStorageService? storage})
      : _storage = storage ?? const LocalStorageService(),
        _workshops = List<Workshop>.from(SeedData.initialWorkshops()),
        _organizers = List<Organizer>.from(SeedData.initialOrganizers()),
        _followUps = List<FollowUpItem>.from(SeedData.initialFollowUps());

  final LocalStorageService _storage;

  List<Workshop> _workshops;
  List<Organizer> _organizers;
  List<FollowUpItem> _followUps;
  ThemeMode _themeMode = ThemeMode.system;
  bool _initialized = false;

  List<Workshop> get workshops => List.unmodifiable(_workshops);
  List<Organizer> get organizers => List.unmodifiable(_organizers);
  List<FollowUpItem> get followUps => List.unmodifiable(_followUps);
  ThemeMode get themeMode => _themeMode;
  bool get isInitialized => _initialized;

  int countByStatus(WorkshopStatus status) =>
      _workshops.where((w) => w.status == status).length;

  int get pendingFollowUpsCount =>
      _followUps.where((f) => !f.isResolved).length;

  Organizer? organizerById(String id) {
    for (final org in _organizers) {
      if (org.id == id) return org;
    }
    return null;
  }

  Workshop? workshopById(String id) {
    for (final ws in _workshops) {
      if (ws.id == id) return ws;
    }
    return null;
  }

  List<Workshop> workshopsForOrganizer(String organizerId) =>
      _workshops.where((w) => w.organizerId == organizerId).toList();

  List<FollowUpItem> followUpsForWorkshop(String workshopId) =>
      _followUps.where((f) => f.workshopId == workshopId).toList();

  Future<void> init() async {
    final loaded = await _storage.loadAll();
    _workshops = loaded.workshops;
    _organizers = loaded.organizers;
    _followUps = loaded.followUps;
    _themeMode = loaded.themeMode;
    _initialized = true;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    await _storage.saveThemeMode(_themeMode);
  }

  Future<void> upsertWorkshop(Workshop workshop) async {
    final idx = _workshops.indexWhere((w) => w.id == workshop.id);
    if (idx >= 0) {
      _workshops[idx] = workshop.copyWith(updatedAt: DateTime.now());
    } else {
      _workshops.insert(0, workshop);
    }
    notifyListeners();
    await _storage.saveWorkshops(_workshops);
  }

  Future<void> updateWorkshopStatus(
    String workshopId,
    WorkshopStatus status,
  ) async {
    final idx = _workshops.indexWhere((w) => w.id == workshopId);
    if (idx < 0) return;
    _workshops[idx] = _workshops[idx].copyWith(
      status: status,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    await _storage.saveWorkshops(_workshops);
  }

  Future<void> upsertOrganizer(Organizer organizer) async {
    final idx = _organizers.indexWhere((o) => o.id == organizer.id);
    if (idx >= 0) {
      _organizers[idx] = organizer;
    } else {
      _organizers.insert(0, organizer);
    }
    notifyListeners();
    await _storage.saveOrganizers(_organizers);
  }

  Future<void> addFollowUp(FollowUpItem item) async {
    _followUps.insert(0, item);
    notifyListeners();
    await _storage.saveFollowUps(_followUps);
  }

  Future<void> toggleFollowUpResolved(String followUpId) async {
    final idx = _followUps.indexWhere((f) => f.id == followUpId);
    if (idx < 0) return;
    _followUps[idx] = _followUps[idx].copyWith(
      isResolved: !_followUps[idx].isResolved,
    );
    notifyListeners();
    await _storage.saveFollowUps(_followUps);
  }
}

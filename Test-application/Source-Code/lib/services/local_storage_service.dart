import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/seed_data.dart';
import '../models/follow_up_item.dart';
import '../models/organizer.dart';
import '../models/workshop.dart';

class LocalStorageService {
  const LocalStorageService();

  static const String _workshopsKey = 'workiva_workshops_v1';
  static const String _organizersKey = 'workiva_organizers_v1';
  static const String _followUpsKey = 'workiva_follow_ups_v1';
  static const String _themeModeKey = 'workiva_theme_mode_v1';

  Future<({
    List<Workshop> workshops,
    List<Organizer> organizers,
    List<FollowUpItem> followUps,
    ThemeMode themeMode,
  })> loadAll() async {
    final prefs = await SharedPreferences.getInstance();

    final organizersJson = prefs.getString(_organizersKey);
    final workshopsJson = prefs.getString(_workshopsKey);
    final followUpsJson = prefs.getString(_followUpsKey);
    final themeName = prefs.getString(_themeModeKey);

    final organizers = organizersJson != null
        ? (jsonDecode(organizersJson) as List<dynamic>)
            .map((e) => Organizer.fromJson(e as Map<String, dynamic>))
            .toList()
        : SeedData.initialOrganizers();

    final workshops = workshopsJson != null
        ? (jsonDecode(workshopsJson) as List<dynamic>)
            .map((e) => Workshop.fromJson(e as Map<String, dynamic>))
            .toList()
        : SeedData.initialWorkshops();

    final followUps = followUpsJson != null
        ? (jsonDecode(followUpsJson) as List<dynamic>)
            .map((e) => FollowUpItem.fromJson(e as Map<String, dynamic>))
            .toList()
        : SeedData.initialFollowUps();

    if (organizersJson == null) {
      await saveOrganizers(organizers);
    }
    if (workshopsJson == null) {
      await saveWorkshops(workshops);
    }
    if (followUpsJson == null) {
      await saveFollowUps(followUps);
    }

    final themeMode = switch (themeName) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    return (
      workshops: workshops,
      organizers: organizers,
      followUps: followUps,
      themeMode: themeMode,
    );
  }

  Future<void> saveWorkshops(List<Workshop> workshops) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _workshopsKey,
      jsonEncode(workshops.map((w) => w.toJson()).toList()),
    );
  }

  Future<void> saveOrganizers(List<Organizer> organizers) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _organizersKey,
      jsonEncode(organizers.map((o) => o.toJson()).toList()),
    );
  }

  Future<void> saveFollowUps(List<FollowUpItem> followUps) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _followUpsKey,
      jsonEncode(followUps.map((f) => f.toJson()).toList()),
    );
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode.name);
  }
}

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models.dart';
import '../seed_data.dart';

class UserPreferences {
  UserPreferences({
    this.gender = '不限',
    this.faceShape = '不限',
    this.headShape = '不限',
    this.hairTexture = '不限',
    this.hairLength = '不限',
    this.occasion = '不限',
  });

  final String gender;
  final String faceShape;
  final String headShape;
  final String hairTexture;
  final String hairLength;
  final String occasion;

  bool get hasShapeProfile =>
      faceShape != '不限' && faceShape != '不确定' ||
      headShape != '不限' && headShape != '不确定';

  int get completeCount {
    int count = 0;
    if (gender != '不限') count++;
    if (faceShape != '不限' && faceShape != '不确定') count++;
    if (headShape != '不限' && headShape != '不确定') count++;
    if (hairTexture != '不限' && hairTexture != '不确定') count++;
    if (hairLength != '不限') count++;
    if (occasion != '不限') count++;
    return count;
  }

  Map<String, String> toJson() => <String, String>{
        'gender': gender,
        'faceShape': faceShape,
        'headShape': headShape,
        'hairTexture': hairTexture,
        'hairLength': hairLength,
        'occasion': occasion,
      };

  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      UserPreferences(
        gender: json['gender'] as String? ?? '不限',
        faceShape: json['faceShape'] as String? ?? '不限',
        headShape: json['headShape'] as String? ?? '不限',
        hairTexture: json['hairTexture'] as String? ?? '不限',
        hairLength: json['hairLength'] as String? ?? '不限',
        occasion: json['occasion'] as String? ?? '不限',
      );

  UserPreferences copyWith({
    String? gender,
    String? faceShape,
    String? headShape,
    String? hairTexture,
    String? hairLength,
    String? occasion,
  }) {
    return UserPreferences(
      gender: gender ?? this.gender,
      faceShape: faceShape ?? this.faceShape,
      headShape: headShape ?? this.headShape,
      hairTexture: hairTexture ?? this.hairTexture,
      hairLength: hairLength ?? this.hairLength,
      occasion: occasion ?? this.occasion,
    );
  }
}

class AppState extends ChangeNotifier {
  AppState(this._prefs) {
    _load();
  }

  static const String _styleKey = 'styletrace.style';
  static const String _onboardedKey = 'styletrace.onboarded';
  static const String _preferencesKey = 'styletrace.preferences';
  static const String _favoritesKey = 'styletrace.favorites';
  static const String _favoriteTimesKey = 'styletrace.favoriteTimes';
  static const String _recentKey = 'styletrace.recent';
  static const String _checkInsKey = 'styletrace.checkins';

  final SharedPreferences _prefs;

  AppStyle _style = AppStyle.warm;
  bool _onboarded = false;
  UserPreferences _preferences = UserPreferences();
  List<String> _favoriteIds = <String>[];
  Map<String, DateTime> _favoriteTimes = <String, DateTime>{};
  List<String> _recentIds = <String>[];
  List<CheckIn> _checkIns = <CheckIn>[];
  bool _loaded = false;

  AppStyle get style => _style;
  bool get onboarded => _onboarded;
  bool get loaded => _loaded;
  UserPreferences get preferences => _preferences;
  List<CheckIn> get checkIns => List<CheckIn>.unmodifiable(_checkIns);
  List<Hairstyle> get hairstyles => hairstyleLibrary;

  bool _known(String value) => value.isNotEmpty && value != '不限' && value != '不确定';

  /// 综合脸型、头型、发质、长度与场景给出 55-99 的适配分。
  int fitScore(Hairstyle hairstyle) {
    double weight = 0;
    double matched = 0;
    void check(bool known, bool match, double score) {
      if (!known) return;
      weight += score;
      if (match) matched += score;
    }

    check(
      _known(_preferences.faceShape),
      hairstyle.faceShapes.contains(_preferences.faceShape),
      38,
    );
    check(
      _known(_preferences.headShape),
      hairstyle.headShapes.contains(_preferences.headShape),
      26,
    );
    check(
      _known(_preferences.hairTexture),
      hairstyle.textures.contains(_preferences.hairTexture),
      18,
    );
    check(
      _known(_preferences.hairLength),
      hairstyle.lengths.contains(_preferences.hairLength),
      10,
    );
    check(
      _known(_preferences.occasion),
      hairstyle.occasions.contains(_preferences.occasion),
      8,
    );
    if (weight == 0) return 86;
    final double ratio = matched / weight;
    return (55 + 44 * ratio).round().clamp(55, 99);
  }

  List<String> fitReasons(Hairstyle hairstyle) {
    final List<String> reasons = <String>[];
    if (_known(_preferences.faceShape) &&
        hairstyle.faceShapes.contains(_preferences.faceShape)) {
      reasons.add('${_preferences.faceShape}在这款的推荐脸型内，轮廓会被修饰');
    }
    if (_known(_preferences.headShape) &&
        hairstyle.headShapes.contains(_preferences.headShape)) {
      reasons.add('针对${_preferences.headShape}做过体积与后区处理');
    }
    if (_known(_preferences.hairTexture) &&
        hairstyle.textures.contains(_preferences.hairTexture)) {
      reasons.add('${_preferences.hairTexture}可以直接做，不需要额外改型');
    }
    if (_known(_preferences.hairLength) &&
        hairstyle.lengths.contains(_preferences.hairLength)) {
      reasons.add('和你现在的${_preferences.hairLength}长度匹配');
    }
    if (_known(_preferences.occasion) &&
        hairstyle.occasions.contains(_preferences.occasion)) {
      reasons.add('适合${_preferences.occasion}场景');
    }
    if (reasons.isEmpty) {
      reasons.add('风格与难度都适合第一次尝试');
    }
    return reasons;
  }

  List<String> fitWarnings(Hairstyle hairstyle) {
    final List<String> warnings = <String>[];
    if (_known(_preferences.faceShape) &&
        hairstyle.faceShapes.isNotEmpty &&
        !hairstyle.faceShapes.contains(_preferences.faceShape)) {
      warnings.add('${_preferences.faceShape}不是这款的强推荐脸型，注意两侧留量与刘海走向');
    }
    if (_known(_preferences.headShape) &&
        hairstyle.headShapes.isNotEmpty &&
        !hairstyle.headShapes.contains(_preferences.headShape)) {
      warnings.add('${_preferences.headShape}需要额外处理：重点看后区体积与顶部高度');
    }
    if (_known(_preferences.hairTexture) &&
        hairstyle.textures.isNotEmpty &&
        !hairstyle.textures.contains(_preferences.hairTexture)) {
      warnings.add('${_preferences.hairTexture}做这款需要先调整发质或改用替代工艺');
    }
    return warnings;
  }

  /// 按适配分排序的推荐列表，用于首页和诊断页。
  List<Hairstyle> fitRecommended({int limit = 12, String? gender}) {
    final List<Hairstyle> pool = hairstyleLibrary.where((Hairstyle item) {
      if (gender == null || gender == '不限') return true;
      return item.gender == gender || item.gender == '通用';
    }).toList();
    pool.sort((Hairstyle a, Hairstyle b) {
      final int byScore = fitScore(b).compareTo(fitScore(a));
      if (byScore != 0) return byScore;
      return a.difficulty.compareTo(b.difficulty);
    });
    return pool.take(limit).toList();
  }

  List<Hairstyle> shapesForFace(String faceShape, {int limit = 8}) {
    final List<Hairstyle> pool = hairstyleLibrary
        .where((Hairstyle item) => item.faceShapes.contains(faceShape))
        .toList();
    pool.sort((Hairstyle a, Hairstyle b) {
      final int byScore = fitScore(b).compareTo(fitScore(a));
      return byScore != 0 ? byScore : a.difficulty.compareTo(b.difficulty);
    });
    return pool.take(limit).toList();
  }

  List<Hairstyle> shapesForHead(String headShape, {int limit = 8}) {
    final List<Hairstyle> pool = hairstyleLibrary
        .where((Hairstyle item) => item.headShapes.contains(headShape))
        .toList();
    pool.sort((Hairstyle a, Hairstyle b) {
      final int byScore = fitScore(b).compareTo(fitScore(a));
      return byScore != 0 ? byScore : a.difficulty.compareTo(b.difficulty);
    });
    return pool.take(limit).toList();
  }

  List<Hairstyle> shapesForTexture(String texture, {int limit = 8}) {
    final List<Hairstyle> pool = hairstyleLibrary
        .where((Hairstyle item) => item.textures.contains(texture))
        .toList();
    pool.sort((Hairstyle a, Hairstyle b) {
      final int byScore = fitScore(b).compareTo(fitScore(a));
      return byScore != 0 ? byScore : a.difficulty.compareTo(b.difficulty);
    });
    return pool.take(limit).toList();
  }

  void _load() {
    final int styleIndex = _prefs.getInt(_styleKey) ?? AppStyle.warm.index;
    _style = AppStyle.values[styleIndex.clamp(0, AppStyle.values.length - 1)];
    _onboarded = _prefs.getBool(_onboardedKey) ?? false;
    final String rawPreferences = _prefs.getString(_preferencesKey) ?? '';
    if (rawPreferences.isNotEmpty) {
      _preferences = UserPreferences.fromJson(
        jsonDecode(rawPreferences) as Map<String, dynamic>,
      );
    }
    _favoriteIds = _prefs.getStringList(_favoritesKey) ?? <String>[];
    final String rawFavoriteTimes = _prefs.getString(_favoriteTimesKey) ?? '';
    if (rawFavoriteTimes.isNotEmpty) {
      final Map<String, dynamic> decoded =
          jsonDecode(rawFavoriteTimes) as Map<String, dynamic>;
      _favoriteTimes = decoded.map(
        (String key, dynamic value) =>
            MapEntry<String, DateTime>(key, DateTime.parse(value as String)),
      );
    }
    _recentIds = _prefs.getStringList(_recentKey) ?? <String>[];
    final String rawCheckIns = _prefs.getString(_checkInsKey) ?? '[]';
    final List<dynamic> decodedCheckIns =
        jsonDecode(rawCheckIns) as List<dynamic>;
    _checkIns = decodedCheckIns
        .map((dynamic item) => CheckIn.fromJson(item as Map<String, dynamic>))
        .toList();
    _loaded = true;
  }

  Future<void> setStyle(AppStyle style) async {
    if (_style == style) return;
    _style = style;
    await _prefs.setInt(_styleKey, style.index);
    notifyListeners();
  }

  Future<void> completeOnboarding(UserPreferences preferences) async {
    _preferences = preferences;
    _onboarded = true;
    await _prefs.setBool(_onboardedKey, true);
    await _prefs.setString(_preferencesKey, jsonEncode(preferences.toJson()));
    notifyListeners();
  }

  Future<void> updatePreferences(UserPreferences preferences) async {
    _preferences = preferences;
    await _prefs.setString(_preferencesKey, jsonEncode(preferences.toJson()));
    notifyListeners();
  }

  bool isFavorite(String hairstyleId) => _favoriteIds.contains(hairstyleId);

  DateTime? favoriteTime(String hairstyleId) => _favoriteTimes[hairstyleId];

  Future<void> toggleFavorite(String hairstyleId) async {
    if (_favoriteIds.contains(hairstyleId)) {
      _favoriteIds.remove(hairstyleId);
      _favoriteTimes.remove(hairstyleId);
    } else {
      _favoriteIds.insert(0, hairstyleId);
      _favoriteTimes[hairstyleId] = DateTime.now();
    }
    await _prefs.setStringList(_favoritesKey, _favoriteIds);
    await _persistFavoriteTimes();
    notifyListeners();
  }

  Future<void> _persistFavoriteTimes() async {
    await _prefs.setString(
      _favoriteTimesKey,
      jsonEncode(
        _favoriteTimes.map(
          (String key, DateTime value) =>
              MapEntry<String, String>(key, value.toIso8601String()),
        ),
      ),
    );
  }

  List<Hairstyle> get favoriteHairstyles => _favoriteIds
      .map(_findHairstyle)
      .whereType<Hairstyle>()
      .toList(growable: false);

  Future<void> addRecent(String hairstyleId) async {
    _recentIds
      ..remove(hairstyleId)
      ..insert(0, hairstyleId);
    if (_recentIds.length > 30) {
      _recentIds.removeLast();
    }
    await _prefs.setStringList(_recentKey, _recentIds);
    notifyListeners();
  }

  List<Hairstyle> get recentHairstyles => _recentIds
      .map(_findHairstyle)
      .whereType<Hairstyle>()
      .toList(growable: false);

  Hairstyle? hairstyleById(String id) => _findHairstyle(id);

  Hairstyle? _findHairstyle(String id) {
    for (final Hairstyle hairstyle in hairstyleLibrary) {
      if (hairstyle.id == id) return hairstyle;
    }
    return null;
  }

  List<CheckIn> checkInsFor(String hairstyleId) => _checkIns
      .where((CheckIn checkIn) => checkIn.hairstyleId == hairstyleId)
      .toList()
    ..sort((CheckIn a, CheckIn b) => b.createdAt.compareTo(a.createdAt));

  List<CheckIn> get checkInsNewestFirst => List<CheckIn>.from(_checkIns)
    ..sort((CheckIn a, CheckIn b) => b.createdAt.compareTo(a.createdAt));

  Future<void> addCheckIn(CheckIn checkIn, String? tempImagePath) async {
    CheckIn saved = checkIn;
    if (tempImagePath != null && tempImagePath.isNotEmpty) {
      saved = checkIn.copyWith(
        imagePath: await _copyImage(tempImagePath, checkIn.id),
      );
    }
    _checkIns.add(saved);
    await _persistCheckIns();
    notifyListeners();
  }

  Future<void> updateCheckIn(CheckIn checkIn, {String? newImagePath}) async {
    final int index =
        _checkIns.indexWhere((CheckIn item) => item.id == checkIn.id);
    if (index < 0) return;
    CheckIn saved = checkIn;
    if (newImagePath != null && newImagePath.isNotEmpty) {
      saved = checkIn.copyWith(
        imagePath: await _copyImage(newImagePath, checkIn.id),
      );
    }
    _checkIns[index] = saved;
    await _persistCheckIns();
    notifyListeners();
  }

  Future<void> toggleSignature(String checkInId) async {
    final int index =
        _checkIns.indexWhere((CheckIn item) => item.id == checkInId);
    if (index < 0) return;
    final CheckIn item = _checkIns[index];
    _checkIns[index] = item.copyWith(isSignature: !item.isSignature);
    await _persistCheckIns();
    notifyListeners();
  }

  Future<void> _persistCheckIns() async {
    await _prefs.setString(
      _checkInsKey,
      jsonEncode(_checkIns.map((CheckIn item) => item.toJson()).toList()),
    );
  }

  List<CheckIn> get signatureCheckIns => checkInsNewestFirst
      .where((CheckIn checkIn) => checkIn.isSignature)
      .toList(growable: false);

  List<Hairstyle> get signatureHairstyles {
    final Set<String> ids = <String>{};
    for (final CheckIn checkIn in signatureCheckIns) {
      ids.add(checkIn.hairstyleId);
    }
    return ids.map(_findHairstyle).whereType<Hairstyle>().toList();
  }

  bool isSignatureHairstyle(String hairstyleId) => _checkIns.any(
        (CheckIn checkIn) =>
            checkIn.hairstyleId == hairstyleId && checkIn.isSignature,
      );

  Future<String?> _copyImage(String sourcePath, String checkInId) async {
    try {
      final Directory base = await getApplicationSupportDirectory();
      final Directory folder = Directory('${base.path}/checkins');
      if (!folder.existsSync()) {
        folder.createSync(recursive: true);
      }
      final String extension = sourcePath.contains('.')
          ? sourcePath.substring(sourcePath.lastIndexOf('.'))
          : '.jpg';
      final String targetPath = '${folder.path}/$checkInId$extension';
      await File(sourcePath).copy(targetPath);
      return targetPath;
    } catch (_) {
      return null;
    }
  }

  Future<void> deleteCheckIn(String id) async {
    final CheckIn checkIn =
        _checkIns.firstWhere((CheckIn item) => item.id == id);
    final String? imagePath = checkIn.imagePath;
    if (imagePath != null) {
      final File imageFile = File(imagePath);
      if (imageFile.existsSync()) {
        await imageFile.delete();
      }
    }
    _checkIns.removeWhere((CheckIn item) => item.id == id);
    await _persistCheckIns();
    notifyListeners();
  }

  Future<void> clearUserData() async {
    for (final CheckIn checkIn in List<CheckIn>.from(_checkIns)) {
      await deleteCheckIn(checkIn.id);
    }
    _favoriteIds.clear();
    _favoriteTimes.clear();
    _recentIds.clear();
    await _prefs.setStringList(_favoritesKey, _favoriteIds);
    await _persistFavoriteTimes();
    await _prefs.setStringList(_recentKey, _recentIds);
    notifyListeners();
  }

  Future<void> resetAll() async {
    await clearUserData();
    await _prefs.remove(_preferencesKey);
    await _prefs.setBool(_onboardedKey, false);
    _preferences = UserPreferences();
    _onboarded = false;
    notifyListeners();
  }

  List<Hairstyle> search({
    String query = '',
    String gender = '全部',
    String length = '全部',
    String faceShape = '全部',
    String occasion = '全部',
  }) {
    final String normalizedQuery = query.trim().toLowerCase();
    return hairstyleLibrary.where((Hairstyle hairstyle) {
      final bool matchesQuery = normalizedQuery.isEmpty ||
          hairstyle.name.toLowerCase().contains(normalizedQuery) ||
          hairstyle.subtitle.toLowerCase().contains(normalizedQuery) ||
          hairstyle.tags
              .any((String tag) => tag.toLowerCase().contains(normalizedQuery));
      final bool matchesGender = gender == '全部' || hairstyle.gender == gender;
      final bool matchesLength =
          length == '全部' || hairstyle.lengths.contains(length);
      final bool matchesFace =
          faceShape == '全部' || hairstyle.faceShapes.contains(faceShape);
      final bool matchesOccasion =
          occasion == '全部' || hairstyle.occasions.contains(occasion);
      return matchesQuery &&
          matchesGender &&
          matchesLength &&
          matchesFace &&
          matchesOccasion;
    }).toList();
  }

  List<String> get styleTags {
    final Map<String, int> counts = <String, int>{};
    for (final Hairstyle hairstyle in hairstyleLibrary) {
      for (final String tag in hairstyle.tags) {
        counts[tag] = (counts[tag] ?? 0) + 1;
      }
    }
    final List<String> tags =
        counts.keys.where((String tag) => counts[tag]! >= 2).toList();
    tags.sort((String a, String b) {
      final int byCount = counts[b]!.compareTo(counts[a]!);
      return byCount == 0 ? a.compareTo(b) : byCount;
    });
    return tags.take(30).toList();
  }

  List<Hairstyle> searchFiltered({
    StyleFilter filter = const StyleFilter(),
    String query = '',
  }) {
    final String normalizedQuery = query.trim().toLowerCase();
    final List<Hairstyle> results =
        hairstyleLibrary.where((Hairstyle hairstyle) {
      final bool matchesQuery = normalizedQuery.isEmpty ||
          hairstyle.name.toLowerCase().contains(normalizedQuery) ||
          hairstyle.subtitle.toLowerCase().contains(normalizedQuery) ||
          hairstyle.summary.toLowerCase().contains(normalizedQuery) ||
          hairstyle.tags.any(
            (String tag) => tag.toLowerCase().contains(normalizedQuery),
          ) ||
          hairstyle.occasions.any(
            (String occasion) =>
                occasion.toLowerCase().contains(normalizedQuery),
          ) ||
          hairstyle.faceShapes.any(
            (String face) => face.toLowerCase().contains(normalizedQuery),
          ) ||
          hairstyle.headShapes.any(
            (String head) => head.toLowerCase().contains(normalizedQuery),
          ) ||
          hairstyle.textures.any(
            (String texture) => texture.toLowerCase().contains(normalizedQuery),
          );
      final bool matchesGender =
          filter.gender == '全部' || hairstyle.gender == filter.gender;
      final bool matchesLength = filter.lengths.isEmpty ||
          hairstyle.lengths.any(filter.lengths.contains);
      final bool matchesFace = filter.faceShapes.isEmpty ||
          hairstyle.faceShapes.any(filter.faceShapes.contains);
      final bool matchesHead = filter.headShapes.isEmpty ||
          hairstyle.headShapes.any(filter.headShapes.contains);
      final bool matchesTexture = filter.textures.isEmpty ||
          hairstyle.textures.any(filter.textures.contains);
      final bool matchesOccasion = filter.occasions.isEmpty ||
          hairstyle.occasions.any(filter.occasions.contains);
      final bool matchesTag =
          filter.tags.isEmpty || hairstyle.tags.any(filter.tags.contains);
      final bool matchesPermDye =
          filter.permDye == '全部' || hairstyle.permDye == filter.permDye;
      final bool matchesDifficulty;
      switch (filter.difficultyBand) {
        case '低':
          matchesDifficulty = hairstyle.difficulty <= 2;
          break;
        case '中':
          matchesDifficulty = hairstyle.difficulty == 3;
          break;
        case '高':
          matchesDifficulty = hairstyle.difficulty >= 4;
          break;
        default:
          matchesDifficulty = true;
      }
      return matchesQuery &&
          matchesGender &&
          matchesLength &&
          matchesFace &&
          matchesHead &&
          matchesTexture &&
          matchesOccasion &&
          matchesTag &&
          matchesPermDye &&
          matchesDifficulty;
    }).toList();

    switch (filter.sort) {
      case '难度低到高':
        results.sort(
          (Hairstyle a, Hairstyle b) => a.difficulty.compareTo(b.difficulty),
        );
        break;
      case '耗时短到长':
        results
            .sort((Hairstyle a, Hairstyle b) => a.minutes.compareTo(b.minutes));
        break;
      default:
        results.sort(
          (Hairstyle a, Hairstyle b) => fitScore(b).compareTo(fitScore(a)),
        );
    }
    return results;
  }
}

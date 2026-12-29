import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../compliance/legal_content.dart';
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

/// 本机个人资料：昵称、头像与签名，只保存在本机。
class UserProfile {
  const UserProfile({
    this.nickname = '',
    this.avatarPath,
    this.bio = '',
  });

  final String nickname;
  final String? avatarPath;
  final String bio;

  bool get hasAvatar => avatarPath != null && avatarPath!.isNotEmpty;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'nickname': nickname,
        'avatarPath': avatarPath,
        'bio': bio,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        nickname: json['nickname'] as String? ?? '',
        avatarPath: json['avatarPath'] as String?,
        bio: json['bio'] as String? ?? '',
      );
}

class AppState extends ChangeNotifier {
  /// 传入 [prefs] 时同步完成加载（测试与热启动路径）；
  /// 不传时由 [init] 异步读取，让首帧尽快显示启动页。
  AppState([SharedPreferences? prefs]) {
    if (prefs != null) {
      _prefs = prefs;
      _load();
    }
  }

  static const String _styleKey = 'styletrace.style';
  static const String _onboardedKey = 'styletrace.onboarded';
  static const String _preferencesKey = 'styletrace.preferences';
  static const String _favoritesKey = 'styletrace.favorites';
  static const String _favoriteTimesKey = 'styletrace.favoriteTimes';
  static const String _recentKey = 'styletrace.recent';
  static const String _checkInsKey = 'styletrace.checkins';
  static const String _profileKey = 'styletrace.profile';
  static const String _consentKey = 'styletrace.consentVersion';

  /// 发型库静态索引：按 id O(1) 查找，避免每次收藏/浏览都线性扫描整个库。
  static final Map<String, Hairstyle> _hairstyleIndex =
      <String, Hairstyle>{
    for (final Hairstyle item in hairstyleLibrary) item.id: item,
  };

  /// 风格标签只依赖静态发型库，进程内算一次即可。
  static final List<String> _allStyleTags = _computeStyleTags();

  late SharedPreferences _prefs;

  AppStyle _style = AppStyle.warm;
  bool _onboarded = false;
  UserPreferences _preferences = UserPreferences();
  List<String> _favoriteIds = <String>[];
  Map<String, DateTime> _favoriteTimes = <String, DateTime>{};
  List<String> _recentIds = <String>[];
  List<CheckIn> _checkIns = <CheckIn>[];
  UserProfile _profile = const UserProfile();
  bool _consentAccepted = false;
  bool _loaded = false;

  // ---- 派生数据缓存（偏好变化时统一失效）----
  Map<String, int>? _fitScores;
  final Map<String, List<Hairstyle>> _recommendCache =
      <String, List<Hairstyle>>{};
  final Map<String, List<Hairstyle>> _shapeCache = <String, List<Hairstyle>>{};
  List<Hairstyle>? _easyCache;
  List<Hairstyle>? _favoriteCache;
  List<Hairstyle>? _recentCache;
  String? _lastSearchKey;
  List<Hairstyle>? _lastSearchResults;

  AppStyle get style => _style;
  bool get onboarded => _onboarded;
  bool get loaded => _loaded;

  /// 是否已同意当前版本的《用户协议》与《隐私政策》。
  /// 未同意前不进入任何业务页面，也不触发相机、相册等系统能力。
  bool get consentAccepted => _consentAccepted;
  UserPreferences get preferences => _preferences;
  UserProfile get profile => _profile;
  List<CheckIn> get checkIns => UnmodifiableListView<CheckIn>(_checkIns);
  List<Hairstyle> get hairstyles => hairstyleLibrary;

  /// 异步初始化：先让 Flutter 画出启动页，再读取本地数据并通知界面。
  Future<void> init() async {
    if (_loaded) return;
    _prefs = await SharedPreferences.getInstance();
    _load();
    notifyListeners();
  }

  bool _known(String value) =>
      value.isNotEmpty && value != '不限' && value != '不确定';

  /// 综合脸型、头型、发质、长度与场景给出 55-99 的适配分。
  /// 结果按发型缓存，排序/列表重建时不再重复计算。
  int fitScore(Hairstyle hairstyle) {
    final Map<String, int> cache = _fitScores ??= <String, int>{};
    return cache[hairstyle.id] ??= _computeFitScore(hairstyle);
  }

  int _computeFitScore(Hairstyle hairstyle) {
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

  /// 偏好变化后清空所有依赖适配分的缓存。
  void _invalidateDerived() {
    _fitScores = null;
    _recommendCache.clear();
    _shapeCache.clear();
    _easyCache = null;
    _lastSearchKey = null;
    _lastSearchResults = null;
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
  /// 结果按 (性别, 数量) 缓存，首页重复 build 时直接命中。
  List<Hairstyle> fitRecommended({int limit = 12, String? gender}) {
    final String key = '${gender ?? '不限'}|$limit';
    final List<Hairstyle>? cached = _recommendCache[key];
    if (cached != null) return cached;
    final List<Hairstyle> pool = hairstyleLibrary.where((Hairstyle item) {
      if (gender == null || gender == '不限') return true;
      return item.gender == gender || item.gender == '通用';
    }).toList();
    pool.sort(_byFitThenDifficulty);
    final List<Hairstyle> result =
        List<Hairstyle>.unmodifiable(pool.take(limit));
    _recommendCache[key] = result;
    return result;
  }

  int _byFitThenDifficulty(Hairstyle a, Hairstyle b) {
    final int byScore = fitScore(b).compareTo(fitScore(a));
    if (byScore != 0) return byScore;
    return a.difficulty.compareTo(b.difficulty);
  }

  /// 新手友好列表（难度 ≤ 2，按适配分排序），首页直接复用缓存结果。
  List<Hairstyle> get easyHairstyles {
    return _easyCache ??= List<Hairstyle>.unmodifiable(
      hairstyleLibrary.where((Hairstyle item) => item.difficulty <= 2).toList()
        ..sort(_byFitThenDifficulty),
    );
  }

  List<Hairstyle> _shapesWhere(
    String kind,
    String value,
    bool Function(Hairstyle) test, {
    required int limit,
  }) {
    final String key = '$kind|$value|$limit';
    final List<Hairstyle>? cached = _shapeCache[key];
    if (cached != null) return cached;
    final List<Hairstyle> pool = hairstyleLibrary.where(test).toList()
      ..sort(_byFitThenDifficulty);
    final List<Hairstyle> result =
        List<Hairstyle>.unmodifiable(pool.take(limit));
    _shapeCache[key] = result;
    return result;
  }

  List<Hairstyle> shapesForFace(String faceShape, {int limit = 8}) =>
      _shapesWhere(
        'face',
        faceShape,
        (Hairstyle item) => item.faceShapes.contains(faceShape),
        limit: limit,
      );

  List<Hairstyle> shapesForHead(String headShape, {int limit = 8}) =>
      _shapesWhere(
        'head',
        headShape,
        (Hairstyle item) => item.headShapes.contains(headShape),
        limit: limit,
      );

  List<Hairstyle> shapesForTexture(String texture, {int limit = 8}) =>
      _shapesWhere(
        'texture',
        texture,
        (Hairstyle item) => item.textures.contains(texture),
        limit: limit,
      );

  void _load() {
    final int styleIndex = _prefs.getInt(_styleKey) ?? AppStyle.warm.index;
    _style = AppStyle.values[styleIndex.clamp(0, AppStyle.values.length - 1)];
    _onboarded = _prefs.getBool(_onboardedKey) ?? false;
    // 协议版本升级后需要重新征得同意：只认当前版本号。
    _consentAccepted = _prefs.getString(_consentKey) == kLegalVersion;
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
    final String rawProfile = _prefs.getString(_profileKey) ?? '';
    if (rawProfile.isNotEmpty) {
      try {
        _profile = UserProfile.fromJson(
          jsonDecode(rawProfile) as Map<String, dynamic>,
        );
      } catch (_) {
        _profile = const UserProfile();
      }
    }
    _invalidateDerived();
    _favoriteCache = null;
    _recentCache = null;
    _loaded = true;
  }

  /// 记录用户已同意当前版本的《用户协议》与《隐私政策》。
  /// 先更新内存并通知界面进入下一步，再异步落盘。
  Future<void> acceptConsent() async {
    if (_consentAccepted) return;
    _consentAccepted = true;
    notifyListeners();
    await _prefs.setString(_consentKey, kLegalVersion);
  }

  Future<void> setStyle(AppStyle style) async {
    if (_style == style) return;
    _style = style;
    // 先通知界面刷新主题，再异步落盘，避免等待磁盘造成点击延迟。
    notifyListeners();
    await _prefs.setInt(_styleKey, style.index);
  }

  Future<void> completeOnboarding(UserPreferences preferences) async {
    _preferences = preferences;
    _onboarded = true;
    _invalidateDerived();
    notifyListeners();
    await _prefs.setBool(_onboardedKey, true);
    await _prefs.setString(_preferencesKey, jsonEncode(preferences.toJson()));
  }

  Future<void> updatePreferences(UserPreferences preferences) async {
    _preferences = preferences;
    _invalidateDerived();
    notifyListeners();
    await _prefs.setString(_preferencesKey, jsonEncode(preferences.toJson()));
  }

  /// 保存昵称、签名与头像；[newAvatarPath] 是刚挑选的临时文件，
  /// 会被复制到应用目录并用时间戳命名，避免旧图缓存串图。
  Future<void> updateProfile(
    UserProfile profile, {
    String? newAvatarPath,
    bool removeAvatar = false,
  }) async {
    final String? previousAvatar = _profile.avatarPath;
    String? avatarPath = removeAvatar ? null : profile.avatarPath;
    if (newAvatarPath != null && newAvatarPath.isNotEmpty) {
      avatarPath = await _copyAvatar(newAvatarPath) ?? avatarPath;
    }
    final UserProfile next = UserProfile(
      nickname: profile.nickname.trim(),
      bio: profile.bio.trim(),
      avatarPath: avatarPath,
    );
    _profile = next;
    notifyListeners();
    await _prefs.setString(_profileKey, jsonEncode(next.toJson()));
    if (previousAvatar != null && previousAvatar != next.avatarPath) {
      await _deleteFileQuietly(previousAvatar);
    }
  }

  /// 个人资料签名：我的页据此精确订阅，头像/昵称/签名变化时才重建。
  String get profileSignature =>
      '${_profile.nickname}|${_profile.avatarPath ?? ''}|${_profile.bio}';

  /// 我的页依赖的数据签名：资料 + 偏好 + 各计数变化。
  String get profilePageSignature {
    int signatureCount = 0;
    for (final CheckIn checkIn in _checkIns) {
      if (checkIn.isSignature) signatureCount++;
    }
    return '$profileSignature|$preferenceSignature|'
        '${_favoriteIds.length}|${_recentIds.length}|'
        '${_checkIns.length}|$signatureCount';
  }

  Future<String?> _copyAvatar(String sourcePath) async {
    try {
      final Directory base = await getApplicationSupportDirectory();
      final Directory folder = Directory('${base.path}/profile');
      if (!folder.existsSync()) {
        folder.createSync(recursive: true);
      }
      final String rawExtension = sourcePath.contains('.')
          ? sourcePath.substring(sourcePath.lastIndexOf('.')).toLowerCase()
          : '.jpg';
      final String extension =
          rawExtension.length <= 5 ? rawExtension : '.jpg';
      final String targetPath =
          '${folder.path}/avatar_${DateTime.now().millisecondsSinceEpoch}$extension';
      await File(sourcePath).copy(targetPath);
      return targetPath;
    } catch (_) {
      return null;
    }
  }

  Future<void> _deleteFileQuietly(String path) async {
    try {
      final File file = File(path);
      if (file.existsSync()) {
        await file.delete();
      }
    } catch (_) {
      // 清理失败不影响资料保存。
    }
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
    _favoriteCache = null;
    // 乐观更新：先让收藏图标立刻响应，再写本地存储。
    notifyListeners();
    await _prefs.setStringList(_favoritesKey, _favoriteIds);
    await _persistFavoriteTimes();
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

  List<Hairstyle> get favoriteHairstyles => _favoriteCache ??= _favoriteIds
      .map(_findHairstyle)
      .whereType<Hairstyle>()
      .toList(growable: false);

  /// 收藏列表签名：供页面用 select 精确订阅，只有收藏变化时才重建。
  String get favoriteSignature => _favoriteIds.join(',');

  Future<void> addRecent(String hairstyleId) async {
    _recentIds
      ..remove(hairstyleId)
      ..insert(0, hairstyleId);
    if (_recentIds.length > 30) {
      _recentIds.removeLast();
    }
    _recentCache = null;
    notifyListeners();
    await _prefs.setStringList(_recentKey, _recentIds);
  }

  List<Hairstyle> get recentHairstyles => _recentCache ??= _recentIds
      .map(_findHairstyle)
      .whereType<Hairstyle>()
      .toList(growable: false);

  /// 最近浏览签名：首页/最近浏览页用 select 订阅，避免无关状态变化触发重建。
  String get recentSignature => _recentIds.join(',');

  /// 偏好签名：依赖适配分的页面（首页、发型库、搜索、筛选）用它精确订阅。
  String get preferenceSignature => <String>[
        _preferences.gender,
        _preferences.faceShape,
        _preferences.headShape,
        _preferences.hairTexture,
        _preferences.hairLength,
        _preferences.occasion,
      ].join('|');

  /// 首页依赖的数据签名：偏好 + 最近浏览。
  String get homeSignature => '$preferenceSignature|$recentSignature';

  Hairstyle? hairstyleById(String id) => _hairstyleIndex[id];

  Hairstyle? _findHairstyle(String id) => _hairstyleIndex[id];

  List<CheckIn> checkInsFor(String hairstyleId) => _checkIns
      .where((CheckIn checkIn) => checkIn.hairstyleId == hairstyleId)
      .toList()
    ..sort((CheckIn a, CheckIn b) => b.createdAt.compareTo(a.createdAt));

  /// 某款发型相关打卡的轻量签名：详情页用 select 精确订阅，
  /// 新增/编辑/删除/常剪切换会改变签名，其他发型或全局状态变化不会触发整页重建。
  String checkInsSignatureFor(String hairstyleId) {
    final StringBuffer buffer = StringBuffer();
    for (final CheckIn checkIn in _checkIns) {
      if (checkIn.hairstyleId != hairstyleId) continue;
      buffer
        ..write(checkIn.id)
        ..write(checkIn.isSignature ? '1' : '0')
        ..write(checkIn.rating)
        ..write(checkIn.note.hashCode)
        ..write(checkIn.barberShop.hashCode)
        ..write(checkIn.barberName.hashCode)
        ..write(checkIn.imagePath ?? '')
        ..write('|');
    }
    return buffer.toString();
  }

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
    notifyListeners();
    await _persistCheckIns();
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
    notifyListeners();
    await _persistCheckIns();
  }

  Future<void> toggleSignature(String checkInId) async {
    final int index =
        _checkIns.indexWhere((CheckIn item) => item.id == checkInId);
    if (index < 0) return;
    final CheckIn item = _checkIns[index];
    _checkIns[index] = item.copyWith(isSignature: !item.isSignature);
    notifyListeners();
    await _persistCheckIns();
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
    final int index = _checkIns.indexWhere((CheckIn item) => item.id == id);
    if (index < 0) return;
    final CheckIn checkIn = _checkIns.removeAt(index);
    notifyListeners();
    final String? imagePath = checkIn.imagePath;
    if (imagePath != null) {
      final File imageFile = File(imagePath);
      if (imageFile.existsSync()) {
        await imageFile.delete();
      }
    }
    await _persistCheckIns();
  }

  Future<void> clearUserData() async {
    final List<String> imagePaths = _checkIns
        .map((CheckIn item) => item.imagePath)
        .whereType<String>()
        .toList();
    _checkIns.clear();
    _favoriteIds.clear();
    _favoriteTimes.clear();
    _recentIds.clear();
    _favoriteCache = null;
    _recentCache = null;
    notifyListeners();
    for (final String path in imagePaths) {
      final File imageFile = File(path);
      if (imageFile.existsSync()) {
        await imageFile.delete();
      }
    }
    await _prefs.setStringList(_favoritesKey, _favoriteIds);
    await _persistFavoriteTimes();
    await _prefs.setStringList(_recentKey, _recentIds);
    await _persistCheckIns();
  }

  Future<void> resetAll() async {
    await clearUserData();
    final String? avatarPath = _profile.avatarPath;
    _profile = const UserProfile();
    await _prefs.remove(_profileKey);
    if (avatarPath != null) {
      await _deleteFileQuietly(avatarPath);
    }
    await _prefs.remove(_preferencesKey);
    await _prefs.setBool(_onboardedKey, false);
    _preferences = UserPreferences();
    _onboarded = false;
    _invalidateDerived();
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

  static List<String> _computeStyleTags() {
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
    return List<String>.unmodifiable(tags.take(30));
  }

  List<String> get styleTags => _allStyleTags;

  String _searchKeyOf(StyleFilter filter, String query) => <String>[
        query.trim().toLowerCase(),
        filter.gender,
        filter.lengths.join(','),
        filter.faceShapes.join(','),
        filter.headShapes.join(','),
        filter.textures.join(','),
        filter.occasions.join(','),
        filter.tags.join(','),
        filter.permDye,
        filter.difficultyBand,
        filter.sort,
      ].join('|');

  List<Hairstyle> searchFiltered({
    StyleFilter filter = const StyleFilter(),
    String query = '',
  }) {
    final String cacheKey = _searchKeyOf(filter, query);
    if (_lastSearchKey == cacheKey && _lastSearchResults != null) {
      return _lastSearchResults!;
    }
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
    _lastSearchKey = cacheKey;
    _lastSearchResults = results;
    return results;
  }
}

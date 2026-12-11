import 'package:flutter/material.dart';

enum AppStyle { editorial, warm, dark }

enum GenderFilter { all, male, female, unisex }

class TutorialStep {
  const TutorialStep({
    required this.title,
    required this.detail,
    required this.tip,
  });

  final String title;
  final String detail;
  final String tip;
}

class Hairstyle {
  const Hairstyle({
    required this.id,
    this.craftKey = 'texture_short',
    required this.name,
    required this.subtitle,
    required this.gender,
    required this.tags,
    required this.faceShapes,
    this.headShapes = const <String>[],
    this.textures = const <String>[],
    required this.lengths,
    required this.occasions,
    required this.difficulty,
    required this.minutes,
    required this.summary,
    required this.tools,
    required this.barberScript,
    required this.steps,
    required this.colors,
    this.permDye = '不烫染',
    this.tips = const <String>[],
  });

  final String id;
  final String craftKey;
  final String name;
  final String subtitle;
  final String gender;
  final List<String> tags;
  final List<String> faceShapes;
  final List<String> headShapes;
  final List<String> textures;
  final List<String> lengths;
  final List<String> occasions;
  final int difficulty;
  final int minutes;
  final String summary;
  final List<String> tools;
  final String barberScript;
  final List<TutorialStep> steps;
  final List<Color> colors;
  final String permDye;
  final List<String> tips;
}

class CheckIn {
  const CheckIn({
    required this.id,
    required this.hairstyleId,
    required this.note,
    required this.rating,
    required this.createdAt,
    this.imagePath,
    this.barberShop = '',
    this.barberName = '',
    this.isSignature = false,
  });

  final String id;
  final String hairstyleId;
  final String note;
  final int rating;
  final DateTime createdAt;
  final String? imagePath;
  final String barberShop;
  final String barberName;
  final bool isSignature;

  CheckIn copyWith({
    String? id,
    String? hairstyleId,
    String? note,
    int? rating,
    DateTime? createdAt,
    String? imagePath,
    String? barberShop,
    String? barberName,
    bool? isSignature,
  }) {
    return CheckIn(
      id: id ?? this.id,
      hairstyleId: hairstyleId ?? this.hairstyleId,
      note: note ?? this.note,
      rating: rating ?? this.rating,
      createdAt: createdAt ?? this.createdAt,
      imagePath: imagePath ?? this.imagePath,
      barberShop: barberShop ?? this.barberShop,
      barberName: barberName ?? this.barberName,
      isSignature: isSignature ?? this.isSignature,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'hairstyleId': hairstyleId,
        'note': note,
        'rating': rating,
        'createdAt': createdAt.toIso8601String(),
        'imagePath': imagePath,
        'barberShop': barberShop,
        'barberName': barberName,
        'isSignature': isSignature,
      };

  factory CheckIn.fromJson(Map<String, dynamic> json) => CheckIn(
        id: json['id'] as String,
        hairstyleId: json['hairstyleId'] as String,
        note: json['note'] as String? ?? '',
        rating: json['rating'] as int? ?? 5,
        createdAt: DateTime.parse(json['createdAt'] as String),
        imagePath: json['imagePath'] as String?,
        barberShop: json['barberShop'] as String? ?? '',
        barberName: json['barberName'] as String? ?? '',
        isSignature: json['isSignature'] as bool? ?? false,
      );
}

class StyleFilter {
  const StyleFilter({
    this.gender = '全部',
    this.lengths = const <String>[],
    this.faceShapes = const <String>[],
    this.headShapes = const <String>[],
    this.textures = const <String>[],
    this.occasions = const <String>[],
    this.tags = const <String>[],
    this.permDye = '全部',
    this.difficultyBand = '全部',
    this.sort = '推荐',
  });

  final String gender;
  final List<String> lengths;
  final List<String> faceShapes;
  final List<String> headShapes;
  final List<String> textures;
  final List<String> occasions;
  final List<String> tags;
  final String permDye;
  final String difficultyBand;
  final String sort;

  StyleFilter copyWith({
    String? gender,
    List<String>? lengths,
    List<String>? faceShapes,
    List<String>? headShapes,
    List<String>? textures,
    List<String>? occasions,
    List<String>? tags,
    String? permDye,
    String? difficultyBand,
    String? sort,
  }) {
    return StyleFilter(
      gender: gender ?? this.gender,
      lengths: lengths ?? this.lengths,
      faceShapes: faceShapes ?? this.faceShapes,
      headShapes: headShapes ?? this.headShapes,
      textures: textures ?? this.textures,
      occasions: occasions ?? this.occasions,
      tags: tags ?? this.tags,
      permDye: permDye ?? this.permDye,
      difficultyBand: difficultyBand ?? this.difficultyBand,
      sort: sort ?? this.sort,
    );
  }

  bool get isActive =>
      gender != '全部' ||
      lengths.isNotEmpty ||
      faceShapes.isNotEmpty ||
      headShapes.isNotEmpty ||
      textures.isNotEmpty ||
      occasions.isNotEmpty ||
      tags.isNotEmpty ||
      permDye != '全部' ||
      difficultyBand != '全部';

  int get activeCount {
    int count = 0;
    if (gender != '全部') count++;
    if (lengths.isNotEmpty) count++;
    if (faceShapes.isNotEmpty) count++;
    if (headShapes.isNotEmpty) count++;
    if (textures.isNotEmpty) count++;
    if (occasions.isNotEmpty) count++;
    if (tags.isNotEmpty) count++;
    if (permDye != '全部') count++;
    if (difficultyBand != '全部') count++;
    return count;
  }
}

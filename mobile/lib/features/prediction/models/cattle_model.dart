class CattleModel {
  final int? id;
  final String tagNumber;
  final String name;
  final double initialWeight; // kg
  final int entryAgeMonths; // bulan
  final String gender; // Jantan / Betina
  final String feedType;
  final double dailyFeedAmount; // kg/hari
  final int feedFrequency; // kali/hari
  final String healthCondition;
  final String vaccinationStatus;
  final double targetWeight; // kg
  final String category; // Sapi Karapan / Sapi Sonok / Sapi Penggemukan
  final double? chestGirth; // Lingkar dada (cm)
  final double? bodyLength; // Panjang badan (cm)
  final String? photoUrl; // Asset, URL, atau Data URL moncong/profil
  final double? predictedAdg; // kg/hari
  final int? daysToHarvest; // hari
  final String? notes;
  final bool hasConcentrate;
  final bool hasMolasses;
  final DateTime? estimatedHarvestDate;
  final String? modelUsed;
  final double? confidenceScore;
  final String? veterinaryRecommendation;
  final DateTime createdAt;

  CattleModel({
    this.id,
    required this.tagNumber,
    required this.name,
    required this.initialWeight,
    required this.entryAgeMonths,
    required this.gender,
    required this.feedType,
    required this.dailyFeedAmount,
    required this.feedFrequency,
    required this.healthCondition,
    required this.vaccinationStatus,
    required this.targetWeight,
    this.category = 'Sapi Penggemukan',
    this.chestGirth,
    this.bodyLength,
    this.photoUrl,
    this.predictedAdg,
    this.daysToHarvest,
    this.notes,
    this.hasConcentrate = false,
    this.hasMolasses = false,
    this.estimatedHarvestDate,
    this.modelUsed,
    this.confidenceScore,
    this.veterinaryRecommendation,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tag_number': tagNumber,
      'name': name,
      'initial_weight': initialWeight,
      'entry_age_months': entryAgeMonths,
      'gender': gender,
      'feed_type': feedType,
      'daily_feed_amount': dailyFeedAmount,
      'feed_frequency': feedFrequency,
      'health_condition': healthCondition,
      'vaccination_status': vaccinationStatus,
      'target_weight': targetWeight,
      'category': category,
      'chest_girth': chestGirth,
      'body_length': bodyLength,
      'photo_url': photoUrl,
      'predicted_adg': predictedAdg,
      'days_to_harvest': daysToHarvest,
      'notes': notes,
      'has_concentrate': hasConcentrate ? 1 : 0,
      'has_molasses': hasMolasses ? 1 : 0,
      'estimated_harvest_date': estimatedHarvestDate?.toIso8601String(),
      'model_used': modelUsed,
      'confidence_score': confidenceScore,
      'veterinary_recommendation': veterinaryRecommendation,
      'created_at': createdAt.toIso8601String(),
    };
  }

  static bool _parseBool(dynamic val) {
    if (val is bool) return val;
    if (val is num) return val != 0;
    if (val is String) return val.toLowerCase() == 'true' || val == '1';
    return false;
  }

  factory CattleModel.fromMap(Map<String, dynamic> map) {
    return CattleModel(
      id: map['id'] as int?,
      tagNumber: map['tag_number'] as String,
      name: map['name'] as String? ?? 'Sapi #${map['tag_number']}',
      initialWeight: (map['initial_weight'] as num).toDouble(),
      entryAgeMonths: (map['entry_age_months'] as num).toInt(),
      gender: map['gender'] as String,
      feedType: map['feed_type'] as String,
      dailyFeedAmount: (map['daily_feed_amount'] as num).toDouble(),
      feedFrequency: (map['feed_frequency'] as num).toInt(),
      healthCondition: map['health_condition'] as String,
      vaccinationStatus: map['vaccination_status'] as String,
      targetWeight: (map['target_weight'] as num).toDouble(),
      category: map['category'] as String? ?? 'Sapi Penggemukan',
      chestGirth: (map['chest_girth'] as num?)?.toDouble(),
      bodyLength: (map['body_length'] as num?)?.toDouble(),
      photoUrl: map['photo_url'] as String?,
      predictedAdg: (map['predicted_adg'] as num?)?.toDouble(),
      daysToHarvest: (map['days_to_harvest'] as num?)?.toInt(),
      notes: map['notes'] as String?,
      hasConcentrate: _parseBool(map['has_concentrate']),
      hasMolasses: _parseBool(map['has_molasses']),
      estimatedHarvestDate: map['estimated_harvest_date'] != null
          ? DateTime.tryParse(map['estimated_harvest_date'].toString())
          : null,
      modelUsed: map['model_used'] as String?,
      confidenceScore: (map['confidence_score'] as num?)?.toDouble(),
      veterinaryRecommendation: map['veterinary_recommendation'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  CattleModel copyWith({
    int? id,
    String? tagNumber,
    String? name,
    double? initialWeight,
    int? entryAgeMonths,
    String? gender,
    String? feedType,
    double? dailyFeedAmount,
    int? feedFrequency,
    String? healthCondition,
    String? vaccinationStatus,
    double? targetWeight,
    String? category,
    double? chestGirth,
    double? bodyLength,
    String? photoUrl,
    double? predictedAdg,
    int? daysToHarvest,
    String? notes,
    bool? hasConcentrate,
    bool? hasMolasses,
    DateTime? estimatedHarvestDate,
    String? modelUsed,
    double? confidenceScore,
    String? veterinaryRecommendation,
  }) {
    return CattleModel(
      id: id ?? this.id,
      tagNumber: tagNumber ?? this.tagNumber,
      name: name ?? this.name,
      initialWeight: initialWeight ?? this.initialWeight,
      entryAgeMonths: entryAgeMonths ?? this.entryAgeMonths,
      gender: gender ?? this.gender,
      feedType: feedType ?? this.feedType,
      dailyFeedAmount: dailyFeedAmount ?? this.dailyFeedAmount,
      feedFrequency: feedFrequency ?? this.feedFrequency,
      healthCondition: healthCondition ?? this.healthCondition,
      vaccinationStatus: vaccinationStatus ?? this.vaccinationStatus,
      targetWeight: targetWeight ?? this.targetWeight,
      category: category ?? this.category,
      chestGirth: chestGirth ?? this.chestGirth,
      bodyLength: bodyLength ?? this.bodyLength,
      photoUrl: photoUrl ?? this.photoUrl,
      predictedAdg: predictedAdg ?? this.predictedAdg,
      daysToHarvest: daysToHarvest ?? this.daysToHarvest,
      notes: notes ?? this.notes,
      hasConcentrate: hasConcentrate ?? this.hasConcentrate,
      hasMolasses: hasMolasses ?? this.hasMolasses,
      estimatedHarvestDate: estimatedHarvestDate ?? this.estimatedHarvestDate,
      modelUsed: modelUsed ?? this.modelUsed,
      confidenceScore: confidenceScore ?? this.confidenceScore,
      veterinaryRecommendation:
          veterinaryRecommendation ?? this.veterinaryRecommendation,
      createdAt: createdAt,
    );
  }
}


import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/constants/app_constants.dart';
import 'package:mobile/core/constants/cattle_test_data.dart';
import 'package:mobile/core/utils/madura_cattle_science.dart';
import 'package:mobile/features/dashboard/presentation/widgets/cattle_detail_modal.dart';
import 'package:mobile/features/prediction/models/cattle_model.dart';
import 'package:mobile/features/prediction/models/prediction_result_model.dart';
import 'package:mobile/features/prediction/providers/cattle_provider.dart';

void main() {
  group('Cattle Model & Constants Tests', () {
    test('AppConstants has required values', () {
      expect(AppConstants.appName, equals('SapiMadura AI'));
      expect(AppConstants.feedTypes, isNotEmpty);
      expect(AppConstants.genders, contains('Jantan'));
    });

    test('CattleModel serialization and deserialization', () {
      final cattle = CattleModel(
        id: 1,
        tagNumber: 'MDR-001',
        name: 'Sapi Madura Super',
        initialWeight: 220.0,
        entryAgeMonths: 18,
        gender: 'Jantan',
        feedType: 'Konsentrat + Hijauan (Rumput Gajah)',
        dailyFeedAmount: 20.0,
        feedFrequency: 3,
        healthCondition: 'Sehat & Aktif',
        vaccinationStatus: 'Sudah Vaksin Lengkap (PMK + Antraks)',
        targetWeight: 380.0,
      );

      final map = cattle.toMap();
      expect(map['tag_number'], equals('MDR-001'));
      expect(map['initial_weight'], equals(220.0));

      final fromMap = CattleModel.fromMap(map);
      expect(fromMap.tagNumber, equals('MDR-001'));
      expect(fromMap.initialWeight, equals(220.0));
      expect(fromMap.gender, equals('Jantan'));
    });

    test('PredictionResultModel properties', () {
      final result = PredictionResultModel(
        cattleTag: 'MDR-001',
        initialWeight: 220.0,
        targetWeight: 380.0,
        predictedADG: 0.85,
        daysToHarvest: 189,
        estimatedHarvestDate: DateTime.now().add(const Duration(days: 189)),
        totalWeightGain: 160.0,
        growthCurve: [
          GrowthPoint(day: 0, weight: 220.0),
          GrowthPoint(day: 189, weight: 380.0),
        ],
        recommendation: 'Kondisi sangat baik.',
      );

      expect(result.daysToHarvest, equals(189));
      expect(result.totalWeightGain, equals(160.0));
      expect(result.growthCurve.length, equals(2));
    });

    test('CattleTestData.fromCattleModel & withPrediction convert dynamic cattle', () {
      final cattle = CattleModel(
        id: 55,
        tagNumber: 'MD-055',
        name: 'Sapi Sakera',
        initialWeight: 265.0,
        entryAgeMonths: 18,
        gender: 'Jantan',
        feedType: AppConstants.feedTypes.first,
        dailyFeedAmount: 19.5,
        feedFrequency: 3,
        healthCondition: 'Sehat & Aktif',
        vaccinationStatus: AppConstants.vaccinationStatus.first,
        targetWeight: 380.0,
      );

      final pred = PredictionResultModel(
        cattleTag: '#MD-055',
        initialWeight: 265.0,
        targetWeight: 380.0,
        predictedADG: 0.85,
        daysToHarvest: 136,
        estimatedHarvestDate: DateTime(2027, 3, 25),
        totalWeightGain: 115.0,
        growthCurve: [
          GrowthPoint(day: 0, weight: 265.0),
          GrowthPoint(day: 136, weight: 380.0),
        ],
        recommendation: 'Optimal',
        xgboostDays: 132,
        xgboostAdg: 0.88,
        lightgbmDays: 136,
        lightgbmAdg: 0.85,
        rfDays: 144,
        rfAdg: 0.80,
      );

      final viewData = CattleTestData.fromCattleModel(cattle, prediction: pred);
      expect(viewData.tag, equals('#MD-055'));
      expect(viewData.fullName, equals('MD-055 (Sakera)'));
      expect(viewData.predictedDays, equals(136));
      expect(viewData.xgboostDays, equals(132));
      expect(viewData.lightgbmAdg, equals(0.85));
      expect(viewData.rfDays, equals(144));
    });

    test('Certainty Factor forward chaining formula verification', () {
      // Rule R-042: s1 (0.60), s2 (0.50), s3 (0.40)
      const cf1 = 0.60;
      const cf2 = 0.50;
      const cf3 = 0.40;

      // Combine cf1 & cf2: 0.60 + 0.50 * (1 - 0.60) = 0.80
      final cfComb12 = cf1 + cf2 * (1.0 - cf1);
      expect(cfComb12, closeTo(0.80, 0.001));

      // Combine with cf3: 0.80 + 0.40 * (1 - 0.80) = 0.88
      final cfFinal = cfComb12 + cf3 * (1.0 - cfComb12);
      expect(cfFinal, closeTo(0.88, 0.001));
    });

    test('MaduraCattleScience morphometrics, SNI 7651-2:2020, Gompertz & IOFC economics', () {
      final est = MaduraCattleScience.estimateWeightFromMorphometrics(
        chestGirthCm: 170.0,
        bodyLengthCm: 145.0,
        ageMonths: 22,
        gender: 'Jantan',
        category: 'Sapi Karapan',
      );
      expect(est.winterWeightKg, greaterThan(350.0));
      expect(est.calibratedWeightKg, lessThanOrEqualTo(est.winterWeightKg));
      expect(est.calibratedWeightKg, greaterThan(320.0));

      final sniK1 = MaduraCattleScience.evaluateSni7651Grade(
        chestGirthCm: 170.0,
        ageMonths: 20,
        gender: 'Jantan',
      );
      expect(sniK1.sniGrade, contains('Kelas I'));
      expect(sniK1.isQualified, isTrue);

      final curve = MaduraCattleScience.generateGompertzCurve(
        initialWeight: 320.0,
        targetWeight: 420.0,
        daysToHarvest: 90,
        gender: 'Jantan',
        category: 'Sapi Penggemukan',
      );
      expect(curve.length, equals(7));
      expect(curve.first.day, equals(0.0));
      expect(curve.first.weight, equals(320.0));
      expect(curve.last.weight, equals(420.0));
      // Verify monotonic Gompertz trajectory
      for (int i = 1; i < curve.length; i++) {
        expect(curve[i].weight, greaterThan(curve[i - 1].weight));
      }

      final econ = MaduraCattleScience.calculateEconomicProjection(
        initialWeight: 320.0,
        targetWeight: 420.0,
        daysToHarvest: 90,
        feedType: 'Konsentrat + Hijauan (Rumput Gajah)',
        dailyFeedAmount: 18.0,
        hasConcentrate: true,
      );
      expect(econ.feedCostPerDayRp, greaterThan(45000.0));
      expect(econ.fcrScore, greaterThanOrEqualTo(4.0));
      expect(econ.estimatedSellingMaxRp, greaterThan(econ.estimatedSellingMinRp));
    });

    test('CattleModel extended category, morphometrics, and notes persistence', () {
      final cattle = CattleModel(
        tagNumber: 'MDR-909',
        name: 'Si Sakera',
        category: 'Sapi Karapan',
        initialWeight: 340.0,
        chestGirth: 170.0,
        bodyLength: 145.0,
        entryAgeMonths: 22,
        gender: 'Jantan',
        feedType: AppConstants.feedTypes.first,
        dailyFeedAmount: 20.0,
        feedFrequency: 3,
        healthCondition: 'Sehat & Aktif',
        vaccinationStatus: AppConstants.vaccinationStatus.first,
        targetWeight: 440.0,
        predictedAdg: 0.86,
        daysToHarvest: 117,
        hasConcentrate: true,
        hasMolasses: true,
        modelUsed: 'Weighted Ensemble Offline',
        confidenceScore: 93.0,
        veterinaryRecommendation: 'Optimal',
        notes: 'SNI Kelas I',
      );

      final restored = CattleModel.fromMap(cattle.toMap());
      expect(restored.category, equals('Sapi Karapan'));
      expect(restored.chestGirth, equals(170.0));
      expect(restored.bodyLength, equals(145.0));
      expect(restored.predictedAdg, equals(0.86));
      expect(restored.daysToHarvest, equals(117));
      expect(restored.hasConcentrate, isTrue);
      expect(restored.hasMolasses, isTrue);
      expect(restored.modelUsed, equals('Weighted Ensemble Offline'));
      expect(restored.veterinaryRecommendation, equals('Optimal'));
      expect(restored.notes, equals('SNI Kelas I'));
    });

    test('CattleDetailRecord merges all 5 starter cattle plus custom entries without loss', () {
      final baseList = CattleDetailRecord.buildMergedList(const []);
      expect(baseList.length, equals(5));
      expect(baseList.map((e) => e.name), containsAll(['Sapi Bima', 'Sapi Arjuna', 'Sapi Karapan Jalu']));

      final custom = CattleModel(
        tagNumber: 'MDR-991',
        name: 'Sapi Jokotole',
        category: 'Sapi Karapan',
        initialWeight: 350,
        chestGirth: 171,
        bodyLength: 146,
        entryAgeMonths: 24,
        gender: 'Jantan',
        feedType: AppConstants.feedTypes.first,
        dailyFeedAmount: 20,
        feedFrequency: 3,
        healthCondition: 'Sehat & Aktif',
        vaccinationStatus: AppConstants.vaccinationStatus.first,
        targetWeight: 460,
        hasConcentrate: true,
        hasMolasses: false,
      );

      final merged = CattleDetailRecord.buildMergedList([custom]);
      expect(merged.length, equals(6));
      expect(merged.first.name, equals('Sapi Jokotole'));
      expect(merged.first.isCustomSaved, isTrue);
      expect(merged.first.hasConcentrate, isTrue);
      expect(merged.first.hasMolasses, isFalse);
    });

    test('CattleDetailRecord overrides starter cattle cleanly on updates & CattleProvider cross-tab routing works', () {
      final updatedBima = CattleModel(
        tagNumber: '#MD-042',
        name: 'Sapi Bima',
        category: 'Sapi Sonok',
        initialWeight: 362.0,
        chestGirth: 174.0,
        bodyLength: 147.0,
        entryAgeMonths: 23,
        gender: 'Jantan',
        feedType: AppConstants.feedTypes.first,
        dailyFeedAmount: 19.0,
        feedFrequency: 3,
        healthCondition: 'Perlu Perhatian: Timpani / Bloat',
        vaccinationStatus: AppConstants.vaccinationStatus.first,
        targetWeight: 420.0,
        predictedAdg: 0.92,
        daysToHarvest: 63,
      );

      final merged = CattleDetailRecord.buildMergedList([updatedBima]);
      expect(merged.length, equals(5)); // Tidak menduplikasi Sapi Bima
      final bima = merged.firstWhere((e) => e.tag == '#MD-042');
      expect(bima.currentWeightKg, equals(362.0));
      expect(bima.needsAttention, isTrue);
      expect(bima.daysToHarvest, equals(63));

      final prov = CattleProvider();
      prov.setPendingPrefillPredictionTag('MDR-2024-001');
      expect(prov.consumePrefillPredictionTag(), equals('MDR-2024-001'));
      expect(prov.consumePrefillPredictionTag(), isNull);

      prov.setPendingTriageTag('#MD-042');
      expect(prov.consumePendingTriageTag(), equals('#MD-042'));
      expect(prov.consumePendingTriageTag(), isNull);

      prov.setConsultationContext(
        name: 'Sapi Bima',
        tag: '#MD-042',
        topic: 'Timpani / Bloat (CF: 0.65)',
      );
      expect(prov.activeConsultName, equals('Sapi Bima'));
      expect(prov.activeConsultTag, equals('#MD-042'));
      expect(prov.activeConsultTopic, contains('Timpani'));
    });

    test('All 5 cattle tags normalize consistently without # duplication & starter sync', () {
      final prov = CattleProvider();
      expect(prov.activeConsultName, equals('Sapi Sonok Melati'));
      expect(prov.activeConsultTag, equals('MDR-2024-004'));

      final dupeBima = CattleModel(
        tagNumber: 'MD-042',
        name: 'Sapi Bima Updated',
        category: 'Sapi Sonok',
        initialWeight: 375.0,
        entryAgeMonths: 23,
        gender: 'Jantan',
        feedType: AppConstants.feedTypes.first,
        dailyFeedAmount: 20.0,
        feedFrequency: 3,
        healthCondition: 'Sehat & Aktif',
        vaccinationStatus: AppConstants.vaccinationStatus.first,
        targetWeight: 430.0,
      );
      final merged = CattleDetailRecord.buildMergedList([dupeBima]);
      expect(merged.length, equals(5));
      final updated = merged.firstWhere(
        (r) => r.tag.replaceAll('#', '') == 'MD-042',
      );
      expect(updated.name, equals('Sapi Bima Updated'));
      expect(updated.currentWeightKg, equals(375.0));
    });
  });
}

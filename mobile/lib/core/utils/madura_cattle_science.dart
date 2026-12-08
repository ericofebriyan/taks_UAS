import 'dart:math';
import '../../features/prediction/models/prediction_result_model.dart';

class MaduraWeightEstimate {
  final double calibratedWeightKg;
  final double winterWeightKg;
  final double schoorlWeightKg;
  final double differenceKg;

  const MaduraWeightEstimate({
    required this.calibratedWeightKg,
    required this.winterWeightKg,
    required this.schoorlWeightKg,
    required this.differenceKg,
  });
}

class SniGradeResult {
  final String poelLabel;
  final String sniGrade;
  final String summary;
  final bool isQualified;

  const SniGradeResult({
    required this.poelLabel,
    required this.sniGrade,
    required this.summary,
    required this.isQualified,
  });
}

class EconomicProjection {
  final double feedCostPerDayRp;
  final double totalFeedCostRp;
  final double fcrScore;
  final String fcrLabel;
  final double estimatedSellingMinRp;
  final double estimatedSellingMaxRp;
  final double iofcEstimateRp;
  final double marginOverFeedGainRp;

  const EconomicProjection({
    required this.feedCostPerDayRp,
    required this.totalFeedCostRp,
    required this.fcrScore,
    required this.fcrLabel,
    required this.estimatedSellingMinRp,
    required this.estimatedSellingMaxRp,
    required this.iofcEstimateRp,
    required this.marginOverFeedGainRp,
  });
}

class MaduraCattleScience {
  /// Metrik resmi sesuai ml_pipeline/exported_models/model_metadata.json
  static const String maeLabel = '10.36 Hari';
  static const String rmseLabel = '14.90 Hari';
  static const String mapeLabel = '5.03%';
  static const String r2EnsembleLabel = '0.92';
  static const String cvR2Label = '0.86 (5-Fold CV)';
  static const String xgbBestR2Label = '0.93 (XGBoost)';

  /// Estimasi bobot badan terkalibrasi Sapi Madura dibanding Winter & Schoorl
  /// Mengacu temuan Rida'i & Umar (2022) & korelasi LD Shamad et al. (2023).
  static MaduraWeightEstimate estimateWeightFromMorphometrics({
    required double chestGirthCm,
    required double bodyLengthCm,
    int ageMonths = 20,
    String gender = 'Jantan',
    String category = 'Sapi Penggemukan',
  }) {
    final winter = (chestGirthCm * chestGirthCm * bodyLengthCm) / 10815.15;
    final schoorl = pow(chestGirthCm + 22.0, 2) / 100.0;

    // Faktor kalibrasi tubuh lokal Sapi Madura (mengoreksi bias rumus Eropa/Winter)
    double factor = gender == 'Betina' ? 0.90 : 0.94;
    if (category.contains('Karapan')) {
      factor += 0.03; // Otot punggung & dada lebih padat
    } else if (category.contains('Sonok')) {
      factor -= 0.01;
    }
    if (ageMonths >= 24) {
      factor += 0.02;
    }

    final calibrated = (winter * factor).clamp(80.0, 650.0);
    return MaduraWeightEstimate(
      calibratedWeightKg: double.parse(calibrated.toStringAsFixed(1)),
      winterWeightKg: double.parse(winter.toStringAsFixed(1)),
      schoorlWeightKg: double.parse(schoorl.toStringAsFixed(1)),
      differenceKg: double.parse((winter - calibrated).toStringAsFixed(1)),
    );
  }

  /// Evaluasi standar mutu bibit Sapi Madura berdasarkan SNI 7651-2:2020
  static SniGradeResult evaluateSni7651Grade({
    required double chestGirthCm,
    required int ageMonths,
    String gender = 'Jantan',
  }) {
    String poel;
    double minK3;
    double minK2;
    double minK1;

    if (ageMonths < 18) {
      poel = 'Belum Poel (Poel 0 • <18 Bln)';
      minK3 = 126.0;
      minK2 = 135.0;
      minK1 = 144.0;
    } else if (ageMonths < 24) {
      poel = 'Poel 1 Pasang (18–23 Bln)';
      minK3 = 145.0;
      minK2 = 157.0;
      minK1 = 169.0;
    } else {
      poel = ageMonths < 36
          ? 'Poel 2 Pasang (24–35 Bln)'
          : 'Poel 3+ Dewasa (>=36 Bln)';
      minK3 = 170.0;
      minK2 = 180.0;
      minK1 = 191.0;
    }

    if (gender == 'Betina') {
      minK3 *= 0.93;
      minK2 *= 0.93;
      minK1 *= 0.93;
    }

    if (chestGirthCm >= minK1) {
      return SniGradeResult(
        poelLabel: poel,
        sniGrade: 'SNI 7651-2:2020 Kelas I (Unggul)',
        summary: 'Lingkar dada ${chestGirthCm.toStringAsFixed(0)} cm melampaui syarat minimal Kelas I.',
        isQualified: true,
      );
    } else if (chestGirthCm >= minK2) {
      return SniGradeResult(
        poelLabel: poel,
        sniGrade: 'SNI 7651-2:2020 Kelas II',
        summary: 'Lingkar dada memenuhi standar mutu bibit Kelas II untuk kelompok umur ini.',
        isQualified: true,
      );
    } else if (chestGirthCm >= minK3) {
      return SniGradeResult(
        poelLabel: poel,
        sniGrade: 'SNI 7651-2:2020 Kelas III',
        summary: 'Lingkar dada memenuhi ambang dasar bibit Sapi Madura Kelas III.',
        isQualified: true,
      );
    }

    return SniGradeResult(
      poelLabel: poel,
      sniGrade: 'Di Bawah Standar Bibit SNI',
      summary: 'Lingkar dada < ${minK3.toStringAsFixed(0)} cm untuk $poel; cocok untuk penggemukan intensif.',
      isQualified: false,
    );
  }

  /// Menghasilkan kurva pertumbuhan non-linear Sigmoid Gompertz:
  /// W(t) = A * exp(-B * exp(-k * t))
  static List<GrowthPoint> generateGompertzCurve({
    required double initialWeight,
    required double targetWeight,
    required int daysToHarvest,
    String gender = 'Jantan',
    String category = 'Sapi Penggemukan',
    int steps = 6,
  }) {
    final safeDays = max(7, daysToHarvest);
    double baseAsymptote = gender == 'Jantan' ? 520.0 : 440.0;
    if (category.contains('Karapan')) {
      baseAsymptote = max(baseAsymptote, 540.0);
    }
    final asymptoteA = max(targetWeight + 55.0, baseAsymptote);

    final w0Clamped = min(initialWeight, asymptoteA - 20.0).clamp(1.0, asymptoteA);
    final wtClamped = min(targetWeight, asymptoteA - 5.0).clamp(1.0, asymptoteA);

    final ratio0 = log(asymptoteA / w0Clamped);
    final ratiot = log(asymptoteA / wtClamped);
    final kRate = (ratio0 > 0 && ratiot > 0)
        ? (log(ratio0 / max(1e-6, ratiot)) / safeDays)
        : 0.006;

    final List<GrowthPoint> points = [];
    for (int i = 0; i <= steps; i++) {
      final day = ((safeDays * i) / steps).round().toDouble();
      double projected;
      if (i == 0) {
        projected = initialWeight;
      } else if (i == steps) {
        projected = targetWeight;
      } else {
        projected = asymptoteA * exp(-ratio0 * exp(-kRate * day));
      }
      points.add(GrowthPoint(
        day: day,
        weight: double.parse(projected.toStringAsFixed(1)),
      ));
    }
    return points;
  }

  /// Menghitung analisis ekonomi feedlot: Biaya Pakan, FCR, Harga Jual, dan IOFC
  static EconomicProjection calculateEconomicProjection({
    required double initialWeight,
    required double targetWeight,
    required int daysToHarvest,
    required String feedType,
    required double dailyFeedAmount,
    bool hasConcentrate = false,
    bool hasMolasses = false,
    String category = 'Sapi Penggemukan',
  }) {
    double pricePerKgFeed = 2200.0;
    double dmRatio = 0.35; // Rasio bahan kering pakan basah + konsentrat

    if (feedType.contains('Konsentrat Komersial')) {
      pricePerKgFeed = 3800.0;
      dmRatio = 0.55;
    } else if (feedType.contains('Konsentrat + Hijauan')) {
      pricePerKgFeed = 2650.0;
      dmRatio = 0.42;
    } else if (feedType.contains('Silase Jagung')) {
      pricePerKgFeed = 2300.0;
      dmRatio = 0.38;
    } else if (feedType.contains('Jerami Padi')) {
      pricePerKgFeed = 1900.0;
      dmRatio = 0.36;
    }

    double supplementCostPerDay = 0.0;
    if (hasConcentrate) supplementCostPerDay += 4500.0;
    if (hasMolasses) supplementCostPerDay += 1500.0;

    final dailyFeedCost = (dailyFeedAmount * pricePerKgFeed) + supplementCostPerDay;
    final totalFeedCost = dailyFeedCost * max(1, daysToHarvest);

    final gainKg = max(5.0, targetWeight - initialWeight);
    final totalDryMatterKg = (dailyFeedAmount * dmRatio) * max(1, daysToHarvest);
    final fcr = (totalDryMatterKg / gainKg).clamp(4.0, 15.0);

    String fcrLabel;
    if (fcr <= 7.2) {
      fcrLabel = 'Sangat Efisien';
    } else if (fcr <= 9.0) {
      fcrLabel = 'Efisien (Ideal)';
    } else {
      fcrLabel = 'Boros (Perlu Evaluasi Pakan)';
    }

    // Harga pasar Madura per kg hidup
    double minPricePerKg = 64000.0;
    double maxPricePerKg = 69000.0;
    if (category.contains('Karapan') || category.contains('Sonok')) {
      minPricePerKg = 68000.0;
      maxPricePerKg = 74000.0;
    }

    final minRevenue = (targetWeight * minPricePerKg / 100000).round() * 100000.0;
    final maxRevenue = (targetWeight * maxPricePerKg / 100000).round() * 100000.0;

    // Nilai pertambahan daging - total biaya pakan (IOFC Pertambahan)
    final midPricePerKg = (minPricePerKg + maxPricePerKg) / 2.0;
    final initialValueRp = initialWeight * (midPricePerKg - 4000.0);
    final harvestMidRp = (minRevenue + maxRevenue) / 2.0;
    final iofc = harvestMidRp - initialValueRp - totalFeedCost;
    final marginOverFeedGain = (gainKg * midPricePerKg) - totalFeedCost;

    return EconomicProjection(
      feedCostPerDayRp: dailyFeedCost,
      totalFeedCostRp: totalFeedCost,
      fcrScore: double.parse(fcr.toStringAsFixed(1)),
      fcrLabel: fcrLabel,
      estimatedSellingMinRp: minRevenue,
      estimatedSellingMaxRp: maxRevenue,
      iofcEstimateRp: iofc,
      marginOverFeedGainRp: marginOverFeedGain,
    );
  }
}

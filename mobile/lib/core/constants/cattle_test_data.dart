import '../../features/prediction/models/cattle_model.dart';
import '../../features/prediction/models/prediction_result_model.dart';

class CattleTestData {
  final String id;
  final String name;
  final String tag;
  final String fullName; // e.g. "MD-042 (Bima)"
  final String ageString;
  final int ageMonths;
  final String gender;
  final String qualityBadge; // "Jantan Unggul"
  final String breedDescription; // "Keturunan Sonok Super • Usia 22 Bulan"
  final String imagePath;
  final double initialWeight;
  final double currentWeight;
  final double targetWeight;
  final double adg;
  final int harvestDays;
  final String harvestDateString;
  final double progressPercent;
  final String feedlotStatus; // "Sehat Prima"
  final String feedType;
  final double dailyFeedAmount;
  final int feedFrequency;
  final String vaccination;

  // Modul Finansial & Valuasi
  final int cycleDays;
  final double initialLiveWeight;
  final double initialPricePerKg;
  final double purchasePrice; // Modal Bakalan Awal
  final double dailyFeedCost;
  final double totalFeedCost;
  final double medicalCost;
  final double totalProductionCost; // HPP
  final double estimatedHarvestWeight;
  final double sellingPricePerKg;
  final double estimatedRevenue; // Estimasi Jual Panen
  final double netProfit;
  final double roiPercent;
  final String bepString;
  final double bepMinWeight;
  final double fcrScore;
  final String fcrCategory;

  // Modul Prediksi AI Ensemble
  final double predictedWeight;
  final double predictedAdg;
  final int predictedDays;
  final String predictedHarvestDate;
  final int xgboostDays;
  final double xgboostWeight;
  final double xgboostAdg;
  final int lightgbmDays;
  final double lightgbmWeight;
  final double lightgbmAdg;
  final int rfDays;
  final double rfWeight;
  final double rfAdg;

  // Rekam Medis Terakhir
  final String medicalBreedTitle;
  final String medicalDate;
  final String medicalLocation;
  final String medicalTreatmentTitle;
  final String medicalTreatmentDose;
  final String medicalNextBooster;
  final double? chestGirth;
  final double? bodyLength;
  final bool hasConcentrate;
  final bool hasMolasses;

  const CattleTestData({
    required this.id,
    required this.name,
    required this.tag,
    required this.fullName,
    required this.ageString,
    required this.ageMonths,
    required this.gender,
    required this.qualityBadge,
    required this.breedDescription,
    required this.imagePath,
    required this.initialWeight,
    required this.currentWeight,
    required this.targetWeight,
    required this.adg,
    required this.harvestDays,
    required this.harvestDateString,
    required this.progressPercent,
    required this.feedlotStatus,
    required this.feedType,
    required this.dailyFeedAmount,
    required this.feedFrequency,
    required this.vaccination,
    required this.cycleDays,
    required this.initialLiveWeight,
    required this.initialPricePerKg,
    required this.purchasePrice,
    required this.dailyFeedCost,
    required this.totalFeedCost,
    required this.medicalCost,
    required this.totalProductionCost,
    required this.estimatedHarvestWeight,
    required this.sellingPricePerKg,
    required this.estimatedRevenue,
    required this.netProfit,
    required this.roiPercent,
    required this.bepString,
    required this.bepMinWeight,
    required this.fcrScore,
    required this.fcrCategory,
    required this.predictedWeight,
    required this.predictedAdg,
    required this.predictedDays,
    required this.predictedHarvestDate,
    required this.xgboostDays,
    required this.xgboostWeight,
    required this.xgboostAdg,
    required this.lightgbmDays,
    required this.lightgbmWeight,
    required this.lightgbmAdg,
    required this.rfDays,
    required this.rfWeight,
    required this.rfAdg,
    required this.medicalBreedTitle,
    required this.medicalDate,
    required this.medicalLocation,
    required this.medicalTreatmentTitle,
    required this.medicalTreatmentDose,
    required this.medicalNextBooster,
    this.chestGirth,
    this.bodyLength,
    this.hasConcentrate = true,
    this.hasMolasses = true,
  });

  // Backward compatible & UI Kit convenience getters
  String get photoUrl => imagePath;
  String get breed => breedDescription;
  String get location => medicalLocation;
  String get status => feedlotStatus;
  int get estimatedDaysToHarvest => harvestDays;
  String get estimatedRevenueRange =>
      'Rp ${(estimatedRevenue * 0.94 / 1000000).toStringAsFixed(1)} - ${(estimatedRevenue * 1.04 / 1000000).toStringAsFixed(1)} Juta';

  CattleTestData copyWithWeight({
    required double currentWeight,
    double? chestGirth,
    double? bodyLength,
  }) {
    return CattleTestData(
      id: id,
      name: name,
      tag: tag,
      fullName: fullName,
      ageString: ageString,
      ageMonths: ageMonths,
      gender: gender,
      qualityBadge: qualityBadge,
      breedDescription: breedDescription,
      imagePath: imagePath,
      initialWeight: initialWeight,
      currentWeight: currentWeight,
      targetWeight: targetWeight,
      adg: adg,
      harvestDays: harvestDays,
      harvestDateString: harvestDateString,
      progressPercent: ((currentWeight / targetWeight) * 100).clamp(0.0, 100.0),
      feedlotStatus: feedlotStatus,
      feedType: feedType,
      dailyFeedAmount: dailyFeedAmount,
      feedFrequency: feedFrequency,
      vaccination: vaccination,
      cycleDays: cycleDays,
      initialLiveWeight: initialLiveWeight,
      initialPricePerKg: initialPricePerKg,
      purchasePrice: purchasePrice,
      dailyFeedCost: dailyFeedCost,
      totalFeedCost: totalFeedCost,
      medicalCost: medicalCost,
      totalProductionCost: totalProductionCost,
      estimatedHarvestWeight: estimatedHarvestWeight,
      sellingPricePerKg: sellingPricePerKg,
      estimatedRevenue: estimatedRevenue,
      netProfit: netProfit,
      roiPercent: roiPercent,
      bepString: bepString,
      bepMinWeight: bepMinWeight,
      fcrScore: fcrScore,
      fcrCategory: fcrCategory,
      predictedWeight: predictedWeight,
      predictedAdg: predictedAdg,
      predictedDays: predictedDays,
      predictedHarvestDate: predictedHarvestDate,
      xgboostDays: xgboostDays,
      xgboostWeight: xgboostWeight,
      xgboostAdg: xgboostAdg,
      lightgbmDays: lightgbmDays,
      lightgbmWeight: lightgbmWeight,
      lightgbmAdg: lightgbmAdg,
      rfDays: rfDays,
      rfWeight: rfWeight,
      rfAdg: rfAdg,
      medicalBreedTitle: medicalBreedTitle,
      medicalDate: medicalDate,
      medicalLocation: medicalLocation,
      medicalTreatmentTitle: medicalTreatmentTitle,
      medicalTreatmentDose: medicalTreatmentDose,
      medicalNextBooster: medicalNextBooster,
      chestGirth: chestGirth ?? this.chestGirth,
      bodyLength: bodyLength ?? this.bodyLength,
    );
  }

  // DATA UJI COBA 1: Sapi Bima (MD-042) Sesuai Figma
  static const CattleTestData sapiBima = CattleTestData(
    id: '1',
    name: 'Sapi Bima',
    tag: '#MD-042',
    fullName: 'MD-042 (Bima)',
    ageString: '2.1 Thn',
    ageMonths: 22,
    gender: 'Jantan',
    qualityBadge: 'Jantan Unggul',
    breedDescription: 'Keturunan Sonok Super • Usia 22 Bulan',
    imagePath: 'assets/images/sapi_bima.jpg',
    initialWeight: 280,
    currentWeight: 340,
    targetWeight: 380,
    adg: 0.78,
    harvestDays: 48,
    harvestDateString: 'Panen ~48 hari lagi',
    progressPercent: 89.4,
    feedlotStatus: 'Sehat Prima',
    feedType: 'Konsentrat Dedak Padi (45%) + Jerami Jagung Fermentasi (35%) + Ampas Tahu Basah (20%)',
    dailyFeedAmount: 10.5,
    feedFrequency: 3,
    vaccination: 'Vaksin PMK 2',
    // Finansial
    cycleDays: 120,
    initialLiveWeight: 280,
    initialPricePerKg: 52000,
    purchasePrice: 14560000,
    dailyFeedCost: 22000,
    totalFeedCost: 2640000,
    medicalCost: 350000,
    totalProductionCost: 17550000,
    estimatedHarvestWeight: 382,
    sellingPricePerKg: 58500,
    estimatedRevenue: 22400000,
    netProfit: 4850000,
    roiPercent: 28.4,
    bepString: 'Rp 18.25M',
    bepMinWeight: 312,
    fcrScore: 7.2,
    fcrCategory: 'Efisien & Menguntungkan',
    // Prediksi AI
    predictedWeight: 382.4,
    predictedAdg: 0.88,
    predictedDays: 48,
    predictedHarvestDate: '15 Juli 2026',
    xgboostDays: 47,
    xgboostWeight: 383.0,
    xgboostAdg: 0.91,
    lightgbmDays: 49,
    lightgbmWeight: 381.5,
    lightgbmAdg: 0.85,
    rfDays: 50,
    rfWeight: 382.0,
    rfAdg: 0.84,
    medicalBreedTitle: 'Sapi Madura Sonok Super',
    medicalDate: '10 Mei 2025',
    medicalLocation: 'Bobot Terkini: 418 kg • Kandang A-3 Pasean',
    medicalTreatmentTitle: 'Vitamin B-Kompleks & Obat Cacing...',
    medicalTreatmentDose: 'Dosis: 15ml injeksi IM + 2 bolus oral • Pelaksana: drh. Ahmad Fauzi',
    medicalNextBooster: '10 Agustus 2026',
  );

  // DATA UJI COBA 2: Sapi Arjuna (MD-039) Sesuai Figma
  static const CattleTestData sapiArjuna = CattleTestData(
    id: '2',
    name: 'Sapi Arjuna',
    tag: '#MD-039',
    fullName: 'MD-039 (Arjuna)',
    ageString: '2.4 Thn',
    ageMonths: 28,
    gender: 'Jantan',
    qualityBadge: 'Jantan Super',
    breedDescription: 'Sapi Jantan Madura • Usia 28 Bulan',
    imagePath: 'assets/images/sapi_arjuna.jpg',
    initialWeight: 295,
    currentWeight: 368,
    targetWeight: 375,
    adg: 0.65,
    harvestDays: 11,
    harvestDateString: '11 hari lagi',
    progressPercent: 98.1,
    feedlotStatus: 'Mendekati Target',
    feedType: 'Konsentrat Komersial (50%) + Silase Jagung (30%) + Ampas Tahu (20%)',
    dailyFeedAmount: 11.0,
    feedFrequency: 3,
    vaccination: 'Vaksin Lengkap (PMK + Antraks)',
    // Finansial
    cycleDays: 100,
    initialLiveWeight: 295,
    initialPricePerKg: 52000,
    purchasePrice: 15340000,
    dailyFeedCost: 22000,
    totalFeedCost: 2200000,
    medicalCost: 350000,
    totalProductionCost: 17890000,
    estimatedHarvestWeight: 375,
    sellingPricePerKg: 58500,
    estimatedRevenue: 21937500,
    netProfit: 4047500,
    roiPercent: 22.6,
    bepString: 'Rp 18.50M',
    bepMinWeight: 306,
    fcrScore: 7.4,
    fcrCategory: 'Efisien & Menguntungkan',
    // Prediksi AI
    predictedWeight: 375.2,
    predictedAdg: 0.65,
    predictedDays: 11,
    predictedHarvestDate: '26 Mei 2026',
    xgboostDays: 10,
    xgboostWeight: 375.5,
    xgboostAdg: 0.68,
    lightgbmDays: 11,
    lightgbmWeight: 375.0,
    lightgbmAdg: 0.65,
    rfDays: 12,
    rfWeight: 375.1,
    rfAdg: 0.63,
    medicalBreedTitle: 'Sapi Jantan Madura Feedlot',
    medicalDate: '18 April 2025',
    medicalLocation: 'Bobot Terkini: 368 kg • Kandang B-1 Pasean',
    medicalTreatmentTitle: 'Vaksinasi Booster PMK & Antiparasit',
    medicalTreatmentDose: 'Dosis: 3ml injeksi SC • Pelaksana: drh. Siti Nurhaliza',
    medicalNextBooster: '24 November 2026',
  );

  // DATA UJI COBA 3: Sapi Karapan Jalu (MDR-2024-001)
  static const CattleTestData sapiJalu = CattleTestData(
    id: '101',
    name: 'Sapi Karapan Jalu',
    tag: 'MDR-2024-001',
    fullName: 'MDR-2024-001 (Sapi Karapan Jalu - Pamekasan)',
    ageString: '2.4 Thn',
    ageMonths: 28,
    gender: 'Jantan',
    qualityBadge: 'Pejantan',
    breedDescription: 'Sapi Karapan Jalu • 2.4 Tahun',
    imagePath: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCPcDPvSwO856O8i8Ycg-A5xoImEdaBTHyfVgURawxjrTsP56vcuruORz-pAeRtF_mXvHl6u4E1EAEeZVsB8DHjrYYpQMZxgDfACD_7l3dB8ufHgE8JfhQJC3QTuGNi8V-XBmUgH5BueLW4SA27E_sxACDMmtbrGeloM8ibjWtYDCcww6nIrwEXx3H2A6KBx59h7tQINTPrjj-DLJflYmQ_K3bPCoxNvn8SGkRF60pA',
    initialWeight: 290,
    currentWeight: 342.5,
    targetWeight: 450.0,
    adg: 2.24,
    harvestDays: 48,
    harvestDateString: '18 Mei 2025',
    progressPercent: 76.1,
    feedlotStatus: 'Kondisi Prima',
    feedType: 'Bungkil Sawit + Ampas Bir Lokal',
    dailyFeedAmount: 4.5,
    feedFrequency: 3,
    vaccination: 'Vaksin PMK Dosis 2 Lengkap',
    cycleDays: 120,
    initialLiveWeight: 290,
    initialPricePerKg: 52000,
    purchasePrice: 15080000,
    dailyFeedCost: 24000,
    totalFeedCost: 2880000,
    medicalCost: 350000,
    totalProductionCost: 18310000,
    estimatedHarvestWeight: 450,
    sellingPricePerKg: 62000,
    estimatedRevenue: 27900000,
    netProfit: 9590000,
    roiPercent: 52.4,
    bepString: 'Rp 19.10M',
    bepMinWeight: 320,
    fcrScore: 6.8,
    fcrCategory: 'Sangat Efisien & Prima',
    predictedWeight: 450.0,
    predictedAdg: 2.24,
    predictedDays: 48,
    predictedHarvestDate: '18 Mei 2025',
    xgboostDays: 46,
    xgboostWeight: 452.0,
    xgboostAdg: 2.28,
    lightgbmDays: 48,
    lightgbmWeight: 450.0,
    lightgbmAdg: 2.24,
    rfDays: 50,
    rfWeight: 448.5,
    rfAdg: 2.18,
    medicalBreedTitle: 'Sapi Karapan Jalu Super',
    medicalDate: '12 Mei 2025',
    medicalLocation: 'Pasean, Pamekasan',
    medicalTreatmentTitle: 'Suplemen Elektrolit & Kalsium',
    medicalTreatmentDose: '2 Bolus per Minggu',
    medicalNextBooster: 'Desember 2026',
  );

  // DATA UJI COBA 4: Sapi Sonok Melati (MDR-2024-004)
  static const CattleTestData sapiMelati = CattleTestData(
    id: '104',
    name: 'Sapi Sonok Melati',
    tag: 'MDR-2024-004',
    fullName: 'MDR-2024-004 (Sapi Madura Sonok - Sumenep)',
    ageString: '2.0 Thn',
    ageMonths: 24,
    gender: 'Betina',
    qualityBadge: 'Indukan Sonok',
    breedDescription: 'Sapi Madura Sonok • 2.0 Tahun',
    imagePath: 'https://lh3.googleusercontent.com/aida-public/AB6AXuCFIG6jKbyAzKoPqUBf6cwhsAQCuB6wRzvhJkGTHu22BpDSLQpLmPjMX9m1QsGaAdGzy292Lm7YQyuIUu1LfeCFo_2oPJeUcq3BVeFS0Z5YyA99YaQtV-ka6VV4F_DaqWjRKJwVY7Js6vfm4F6XZMl_7ST11b2hYXX3YSSrymwVhaKgTS-4QpZNMngt6Lfk319Yl8AzyyeAkbmwMBUZl4jtPgPlHiyl47BYdf9adq8V',
    initialWeight: 240,
    currentWeight: 285.0,
    targetWeight: 380.0,
    adg: 0.55,
    harvestDays: 85,
    harvestDateString: '20 Juni 2025',
    progressPercent: 75.0,
    feedlotStatus: 'Evaluasi ADG (Triase Merah)',
    feedType: 'Rumput Lapang + Konsentrat Standar',
    dailyFeedAmount: 3.5,
    feedFrequency: 2,
    vaccination: 'Vaksin Dosis 1',
    cycleDays: 150,
    initialLiveWeight: 240,
    initialPricePerKg: 50000,
    purchasePrice: 12000000,
    dailyFeedCost: 18000,
    totalFeedCost: 2700000,
    medicalCost: 450000,
    totalProductionCost: 15150000,
    estimatedHarvestWeight: 380,
    sellingPricePerKg: 55000,
    estimatedRevenue: 20900000,
    netProfit: 5750000,
    roiPercent: 37.9,
    bepString: 'Rp 16.50M',
    bepMinWeight: 295,
    fcrScore: 8.5,
    fcrCategory: 'Perlu Perbaikan Pakan',
    predictedWeight: 380.0,
    predictedAdg: 0.55,
    predictedDays: 85,
    predictedHarvestDate: '20 Juni 2025',
    xgboostDays: 82,
    xgboostWeight: 382.0,
    xgboostAdg: 0.58,
    lightgbmDays: 85,
    lightgbmWeight: 380.0,
    lightgbmAdg: 0.55,
    rfDays: 89,
    rfWeight: 378.0,
    rfAdg: 0.52,
    medicalBreedTitle: 'Sapi Sonok Madura Ras Murni',
    medicalDate: '10 Mei 2025',
    medicalLocation: 'Guluk-Guluk, Sumenep',
    medicalTreatmentTitle: 'Terapi Obat Cacing Albendazole Bolus',
    medicalTreatmentDose: '1 Bolus per 150 kg BB',
    medicalNextBooster: 'November 2026',
  );

  // DATA UJI COBA 5: Sapi Pejantan Perkasa (MDR-2023-089)
  static const CattleTestData sapiPerkasa = CattleTestData(
    id: '189',
    name: 'Sapi Pejantan Perkasa',
    tag: 'MDR-2023-089',
    fullName: 'MDR-2023-089 (Madura Super - Bangkalan)',
    ageString: '3.1 Thn',
    ageMonths: 37,
    gender: 'Jantan',
    qualityBadge: 'Pejantan Super',
    breedDescription: 'Sapi Madura Super • 3.1 Tahun',
    imagePath: 'https://lh3.googleusercontent.com/aida-public/AB6AXuBDpMu_OeUHIN_3vqWT29uJOvEtIx-JSEJVrRk5WSm-9YDZrhTSR_owxsPl8IYxErDxF6G92rF5GDP_e1P4X347ZLdyWRT5_wrzei-JD3ledj9TNmpZAcyoKoozcbv-ejjexywTvWUzKoDhZwf6vNsUse7lFdTkI0pOBUYRU2hcr546vnYHfPh7rGQPiONz_jAvqdy3QgO1LDl5jfuSCOgK7Vkji0xZTXX_ewAdzP01',
    initialWeight: 360,
    currentWeight: 438.0,
    targetWeight: 450.0,
    adg: 1.00,
    harvestDays: 12,
    harvestDateString: '25 November 2026',
    progressPercent: 97.3,
    feedlotStatus: 'Mendekati Panen (H-12)',
    feedType: 'Konsentrat Fermentasi + Pollard Jagung',
    dailyFeedAmount: 5.0,
    feedFrequency: 3,
    vaccination: 'Vaksin Lengkap Bebas Residu',
    cycleDays: 90,
    initialLiveWeight: 360,
    initialPricePerKg: 54000,
    purchasePrice: 19440000,
    dailyFeedCost: 26000,
    totalFeedCost: 2340000,
    medicalCost: 300000,
    totalProductionCost: 22080000,
    estimatedHarvestWeight: 450,
    sellingPricePerKg: 70000,
    estimatedRevenue: 31500000,
    netProfit: 9420000,
    roiPercent: 42.6,
    bepString: 'Rp 22.50M',
    bepMinWeight: 380,
    fcrScore: 6.5,
    fcrCategory: 'Sangat Menguntungkan',
    predictedWeight: 450.0,
    predictedAdg: 1.00,
    predictedDays: 12,
    predictedHarvestDate: '25 November 2026',
    xgboostDays: 11,
    xgboostWeight: 450.5,
    xgboostAdg: 1.05,
    lightgbmDays: 12,
    lightgbmWeight: 450.0,
    lightgbmAdg: 1.00,
    rfDays: 13,
    rfWeight: 449.0,
    rfAdg: 0.95,
    medicalBreedTitle: 'Sapi Madura Feedlot Siap Panen',
    medicalDate: '20 Mei 2025',
    medicalLocation: 'Bangkalan, Madura',
    medicalTreatmentTitle: 'Penerbitan Sertifikat e-SKKH',
    medicalTreatmentDose: '1 Dokumen Digital Resmi',
    medicalNextBooster: 'Panen Siap Qurban',
  );

  static const List<CattleTestData> testList = [sapiJalu, sapiMelati, sapiPerkasa, sapiBima, sapiArjuna];

  static String formatIndoDate(DateTime date) {
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  /// Memperbarui data prediksi AI pada subjek ternak ketika slider atau inferensi dijalankan ulang.
  CattleTestData withPrediction(PredictionResultModel result) {
    final xgbD = result.xgboostDays ?? result.daysToHarvest;
    final xgbA = result.xgboostAdg ?? result.predictedADG;
    final lgbmD = result.lightgbmDays ?? result.daysToHarvest;
    final lgbmA = result.lightgbmAdg ?? result.predictedADG;
    final rfD = result.rfDays ?? result.daysToHarvest;
    final rfA = result.rfAdg ?? result.predictedADG;

    return CattleTestData(
      id: id,
      name: name,
      tag: tag,
      fullName: fullName,
      ageString: ageString,
      ageMonths: ageMonths,
      gender: gender,
      qualityBadge: qualityBadge,
      breedDescription: breedDescription,
      imagePath: imagePath,
      initialWeight: initialWeight,
      currentWeight: currentWeight,
      targetWeight: result.targetWeight,
      adg: result.predictedADG,
      harvestDays: result.daysToHarvest,
      harvestDateString: 'Panen ~${result.daysToHarvest} hari lagi',
      progressPercent: ((currentWeight / result.targetWeight) * 100).clamp(0.0, 100.0),
      feedlotStatus: feedlotStatus,
      feedType: feedType,
      dailyFeedAmount: dailyFeedAmount,
      feedFrequency: feedFrequency,
      vaccination: vaccination,
      cycleDays: cycleDays,
      initialLiveWeight: initialLiveWeight,
      initialPricePerKg: initialPricePerKg,
      purchasePrice: purchasePrice,
      dailyFeedCost: dailyFeedCost,
      totalFeedCost: totalFeedCost,
      medicalCost: medicalCost,
      totalProductionCost: totalProductionCost,
      estimatedHarvestWeight: result.targetWeight,
      sellingPricePerKg: sellingPricePerKg,
      estimatedRevenue: result.targetWeight * sellingPricePerKg,
      netProfit: (result.targetWeight * sellingPricePerKg) - totalProductionCost,
      roiPercent: totalProductionCost > 0
          ? (((result.targetWeight * sellingPricePerKg) - totalProductionCost) / totalProductionCost) * 100
          : 0,
      bepString: bepString,
      bepMinWeight: bepMinWeight,
      fcrScore: fcrScore,
      fcrCategory: fcrCategory,
      predictedWeight: double.parse((result.targetWeight + 1.2).toStringAsFixed(1)),
      predictedAdg: result.predictedADG,
      predictedDays: result.daysToHarvest,
      predictedHarvestDate: formatIndoDate(result.estimatedHarvestDate),
      xgboostDays: xgbD,
      xgboostWeight: double.parse((currentWeight + (xgbA * xgbD)).toStringAsFixed(1)),
      xgboostAdg: xgbA,
      lightgbmDays: lgbmD,
      lightgbmWeight: double.parse((currentWeight + (lgbmA * lgbmD)).toStringAsFixed(1)),
      lightgbmAdg: lgbmA,
      rfDays: rfD,
      rfWeight: double.parse((currentWeight + (rfA * rfD)).toStringAsFixed(1)),
      rfAdg: rfA,
      medicalBreedTitle: medicalBreedTitle,
      medicalDate: medicalDate,
      medicalLocation: medicalLocation,
      medicalTreatmentTitle: medicalTreatmentTitle,
      medicalTreatmentDose: medicalTreatmentDose,
      medicalNextBooster: medicalNextBooster,
    );
  }

  /// Mengubah input CattleModel baru (dari form / SQLite) menjadi CattleTestData lengkap siap tampil.
  factory CattleTestData.fromCattleModel(
    CattleModel cattle, {
    PredictionResultModel? prediction,
  }) {
    final normalizedTag = cattle.tagNumber.startsWith('#') ? cattle.tagNumber : '#${cattle.tagNumber}';
    final cleanTag = normalizedTag.replaceAll('#', '');
    final shortName = cattle.name.replaceFirst(RegExp(r'^Sapi\s+', caseSensitive: false), '');
    final displayFullName = '$cleanTag ($shortName)';
    final ageYrs = (cattle.entryAgeMonths / 12.0).toStringAsFixed(1);

    final adgVal = prediction?.predictedADG ?? cattle.predictedAdg ?? 0.72;
    final daysVal = prediction?.daysToHarvest ??
        cattle.daysToHarvest ??
        ((cattle.targetWeight - cattle.initialWeight).clamp(10.0, 500.0) / adgVal).ceil();
    final harvestDateStr = prediction != null
        ? formatIndoDate(prediction.estimatedHarvestDate)
        : formatIndoDate(DateTime.now().add(Duration(days: daysVal)));

    const priceBuyPerKg = 52000.0;
    const priceSellPerKg = 58500.0;
    final purchaseCost = cattle.initialWeight * priceBuyPerKg;
    final dailyFeedCostVal = cattle.dailyFeedAmount * 2200.0;
    final totalFeedCostVal = dailyFeedCostVal * daysVal;
    const medCostVal = 300000.0;
    final hppVal = purchaseCost + totalFeedCostVal + medCostVal;
    final estRev = cattle.targetWeight * priceSellPerKg;
    final estProfit = estRev - hppVal;
    final estRoi = hppVal > 0 ? (estProfit / hppVal) * 100 : 0.0;

    final xgbD = prediction?.xgboostDays ?? (daysVal - 2).clamp(3, 400);
    final xgbA = prediction?.xgboostAdg ?? double.parse((adgVal * 1.03).toStringAsFixed(2));
    final lgbmD = prediction?.lightgbmDays ?? daysVal;
    final lgbmA = prediction?.lightgbmAdg ?? adgVal;
    final rfD = prediction?.rfDays ?? daysVal + 3;
    final rfA = prediction?.rfAdg ?? double.parse((adgVal * 0.94).toStringAsFixed(2));

    return CattleTestData(
      id: (cattle.id ?? DateTime.now().millisecondsSinceEpoch).toString(),
      name: cattle.name,
      tag: normalizedTag,
      fullName: displayFullName,
      ageString: '$ageYrs Thn',
      ageMonths: cattle.entryAgeMonths,
      gender: cattle.gender,
      qualityBadge: cattle.gender == 'Jantan' ? 'Jantan Baru' : 'Betina Baru',
      breedDescription: '${cattle.category} • Usia ${cattle.entryAgeMonths} Bulan',
      imagePath: cattle.photoUrl ?? 'assets/images/sapi_bima.jpg',
      chestGirth: cattle.chestGirth,
      bodyLength: cattle.bodyLength,
      hasConcentrate: cattle.hasConcentrate,
      hasMolasses: cattle.hasMolasses,
      initialWeight: cattle.initialWeight,
      currentWeight: cattle.initialWeight,
      targetWeight: cattle.targetWeight,
      adg: adgVal,
      harvestDays: daysVal,
      harvestDateString: 'Panen ~$daysVal hari lagi',
      progressPercent: ((cattle.initialWeight / cattle.targetWeight) * 100).clamp(0.0, 100.0),
      feedlotStatus: cattle.healthCondition,
      feedType: cattle.feedType,
      dailyFeedAmount: cattle.dailyFeedAmount,
      feedFrequency: cattle.feedFrequency,
      vaccination: cattle.vaccinationStatus,
      cycleDays: daysVal,
      initialLiveWeight: cattle.initialWeight,
      initialPricePerKg: priceBuyPerKg,
      purchasePrice: purchaseCost,
      dailyFeedCost: dailyFeedCostVal,
      totalFeedCost: totalFeedCostVal,
      medicalCost: medCostVal,
      totalProductionCost: hppVal,
      estimatedHarvestWeight: cattle.targetWeight,
      sellingPricePerKg: priceSellPerKg,
      estimatedRevenue: estRev,
      netProfit: estProfit,
      roiPercent: double.parse(estRoi.toStringAsFixed(1)),
      bepString: 'Rp ${(hppVal / 1000000).toStringAsFixed(2)}M',
      bepMinWeight: double.parse((hppVal / priceSellPerKg).toStringAsFixed(0)),
      fcrScore: double.parse((cattle.dailyFeedAmount / adgVal * 0.65).clamp(5.5, 11.0).toStringAsFixed(1)),
      fcrCategory: 'Efisien & Terukur',
      predictedWeight: double.parse((cattle.targetWeight + 1.0).toStringAsFixed(1)),
      predictedAdg: adgVal,
      predictedDays: daysVal,
      predictedHarvestDate: harvestDateStr,
      xgboostDays: xgbD,
      xgboostWeight: double.parse((cattle.initialWeight + (xgbA * xgbD)).toStringAsFixed(1)),
      xgboostAdg: xgbA,
      lightgbmDays: lgbmD,
      lightgbmWeight: double.parse((cattle.initialWeight + (lgbmA * lgbmD)).toStringAsFixed(1)),
      lightgbmAdg: lgbmA,
      rfDays: rfD,
      rfWeight: double.parse((cattle.initialWeight + (rfA * rfD)).toStringAsFixed(1)),
      rfAdg: rfA,
      medicalBreedTitle: 'Sapi Madura ($cleanTag)',
      medicalDate: formatIndoDate(DateTime.now()),
      medicalLocation: 'Bobot Awal: ${cattle.initialWeight.toInt()} kg • Kandang Peternak',
      medicalTreatmentTitle: 'Pemeriksaan Awal & Pencatatan',
      medicalTreatmentDose: 'Status: ${cattle.healthCondition} • Vaksin: ${cattle.vaccinationStatus}',
      medicalNextBooster: formatIndoDate(DateTime.now().add(const Duration(days: 90))),
    );
  }
}


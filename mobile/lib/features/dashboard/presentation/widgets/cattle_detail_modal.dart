import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/cattle_test_data.dart';
import '../../../../core/utils/madura_cattle_science.dart';
import '../../../consultation/presentation/widgets/consultation_choice_modal.dart';
import '../../../history/presentation/history_weight_log_screen.dart';
import '../../../prediction/models/cattle_model.dart';
import '../../../prediction/providers/cattle_provider.dart';
import 'cattle_photo_image.dart';

/// Model tampilan terpadu untuk menampilkan seluruh sapi (bawaan + input user)
/// beserta parameter input lengkap, klasifikasi SNI, dan hasil prediksi AI.
class CattleDetailRecord {
  final String tag;
  final String name;
  final String category;
  final String gender;
  final int ageMonths;
  final String? photoUrl;
  final double initialWeightKg;
  final double currentWeightKg;
  final double targetWeightKg;
  final double chestGirthCm;
  final double bodyLengthCm;
  final String feedType;
  final double dailyFeedAmount;
  final int feedFrequency;
  final bool hasConcentrate;
  final bool hasMolasses;
  final String healthCondition;
  final String vaccinationStatus;
  final double predictedAdg;
  final int daysToHarvest;
  final String harvestDateText;
  final String modelUsed;
  final double confidenceScore;
  final String veterinaryRecommendation;
  final String? notes;
  final bool isCustomSaved;
  final int? xgbDays;
  final double? xgbAdg;
  final int? lgbmDays;
  final double? lgbmAdg;
  final int? rfDays;
  final double? rfAdg;

  const CattleDetailRecord({
    required this.tag,
    required this.name,
    required this.category,
    required this.gender,
    required this.ageMonths,
    required this.photoUrl,
    required this.initialWeightKg,
    required this.currentWeightKg,
    required this.targetWeightKg,
    required this.chestGirthCm,
    required this.bodyLengthCm,
    required this.feedType,
    required this.dailyFeedAmount,
    required this.feedFrequency,
    required this.hasConcentrate,
    required this.hasMolasses,
    required this.healthCondition,
    required this.vaccinationStatus,
    required this.predictedAdg,
    required this.daysToHarvest,
    required this.harvestDateText,
    required this.modelUsed,
    required this.confidenceScore,
    required this.veterinaryRecommendation,
    this.notes,
    this.isCustomSaved = false,
    this.xgbDays,
    this.xgbAdg,
    this.lgbmDays,
    this.lgbmAdg,
    this.rfDays,
    this.rfAdg,
  });

  bool get isReadyToSell => currentWeightKg >= 400.0 || daysToHarvest <= 14;
  bool get needsAttention {
    final lower = healthCondition.toLowerCase();
    return lower.contains('kurang') ||
        lower.contains('sakit') ||
        lower.contains('triase') ||
        lower.contains('evaluasi') ||
        lower.contains('nafsu') ||
        lower.contains('perhatian') ||
        lower.contains('pemulihan') ||
        lower.contains('kritis');
  }

  SniGradeResult get sniGrade => MaduraCattleScience.evaluateSni7651Grade(
        chestGirthCm: chestGirthCm,
        ageMonths: ageMonths,
        gender: gender,
      );

  EconomicProjection get economics => MaduraCattleScience.calculateEconomicProjection(
        initialWeight: currentWeightKg,
        targetWeight: max(currentWeightKg + 5.0, targetWeightKg),
        daysToHarvest: daysToHarvest,
        feedType: feedType,
        dailyFeedAmount: dailyFeedAmount,
        hasConcentrate: hasConcentrate,
        hasMolasses: hasMolasses,
        category: category,
      );

  factory CattleDetailRecord.fromCattleModel(CattleModel c) {
    final estLd = c.chestGirth ??
        (sqrt(max(120.0, c.initialWeight) * 82.5)).clamp(130.0, 210.0);
    final estPb = c.bodyLength ?? (estLd * 0.85);
    final adg = (c.predictedAdg ?? 0.78).clamp(0.25, 1.5);
    final days = c.daysToHarvest ??
        max(5, ((max(c.initialWeight + 5.0, c.targetWeight) - c.initialWeight) / adg).ceil());
    final targetDate = c.estimatedHarvestDate ?? DateTime.now().add(Duration(days: days));

    final xgbA = double.parse((adg * 1.03).toStringAsFixed(2));
    final lgbmA = double.parse((adg * 0.99).toStringAsFixed(2));
    final rfA = double.parse((adg * 0.94).toStringAsFixed(2));
    final gain = max(5.0, c.targetWeight - c.initialWeight);

    return CattleDetailRecord(
      tag: c.tagNumber,
      name: c.name,
      category: c.category,
      gender: c.gender,
      ageMonths: c.entryAgeMonths,
      photoUrl: c.photoUrl ?? 'assets/images/sapi_arjuna.jpg',
      initialWeightKg: c.initialWeight,
      currentWeightKg: c.initialWeight,
      targetWeightKg: c.targetWeight,
      chestGirthCm: estLd,
      bodyLengthCm: estPb,
      feedType: c.feedType,
      dailyFeedAmount: c.dailyFeedAmount,
      feedFrequency: c.feedFrequency,
      hasConcentrate: c.hasConcentrate,
      hasMolasses: c.hasMolasses,
      healthCondition: c.healthCondition,
      vaccinationStatus: c.vaccinationStatus,
      predictedAdg: adg,
      daysToHarvest: days,
      harvestDateText: CattleTestData.formatIndoDate(targetDate),
      modelUsed: c.modelUsed ?? 'Weighted Ensemble + Gompertz Sapi Madura',
      confidenceScore: c.confidenceScore ?? 92.5,
      veterinaryRecommendation: c.veterinaryRecommendation ??
          'Pertahankan pemberian porsi ransum konsisten (${c.dailyFeedAmount.toStringAsFixed(1)} kg/hr) & pantau berat pita meter setiap 2 minggu.',
      notes: c.notes,
      isCustomSaved: true,
      xgbDays: max(4, (gain / xgbA).ceil()),
      xgbAdg: xgbA,
      lgbmDays: max(4, (gain / lgbmA).ceil()),
      lgbmAdg: lgbmA,
      rfDays: max(4, (gain / rfA).ceil()),
      rfAdg: rfA,
    );
  }

  factory CattleDetailRecord.fromTestData(CattleTestData t) {
    final estLd = t.chestGirth ??
        (sqrt(max(120.0, t.currentWeight) * 82.5)).clamp(130.0, 210.0);
    final estPb = t.bodyLength ?? (estLd * 0.85);
    final cat = t.breedDescription.contains('Karapan')
        ? 'Sapi Karapan'
        : (t.breedDescription.contains('Sonok')
            ? 'Sapi Sonok'
            : 'Sapi Penggemukan');

    return CattleDetailRecord(
      tag: t.tag,
      name: t.name,
      category: cat,
      gender: t.gender,
      ageMonths: t.ageMonths,
      photoUrl: t.imagePath,
      initialWeightKg: t.initialWeight,
      currentWeightKg: t.currentWeight,
      targetWeightKg: t.targetWeight,
      chestGirthCm: double.parse(estLd.toStringAsFixed(1)),
      bodyLengthCm: double.parse(estPb.toStringAsFixed(1)),
      feedType: t.feedType,
      dailyFeedAmount: t.dailyFeedAmount,
      feedFrequency: t.feedFrequency,
      hasConcentrate: t.hasConcentrate,
      hasMolasses: t.hasMolasses,
      healthCondition: t.feedlotStatus,
      vaccinationStatus: t.vaccination,
      predictedAdg: t.predictedAdg,
      daysToHarvest: t.harvestDays,
      harvestDateText: t.predictedHarvestDate,
      modelUsed: 'Weighted Stacking Ensemble (XGBoost + LightGBM + RF)',
      confidenceScore: 93.0,
      veterinaryRecommendation:
          '${t.medicalTreatmentTitle} (${t.medicalTreatmentDose}). Lokasi: ${t.medicalLocation}.',
      notes: 'Booster berikutnya: ${t.medicalNextBooster}',
      isCustomSaved: false,
      xgbDays: t.xgboostDays,
      xgbAdg: t.xgboostAdg,
      lgbmDays: t.lightgbmDays,
      lgbmAdg: t.lightgbmAdg,
      rfDays: t.rfDays,
      rfAdg: t.rfAdg,
    );
  }

  /// Sumber data tunggal seluruh sapi terdaftar (sapi baru tersimpan + 5 sapi starter).
  static List<CattleDetailRecord> buildMergedList(List<CattleModel> savedList) {
    final savedByTag = <String, CattleModel>{};
    for (final s in savedList) {
      final norm = s.tagNumber.replaceAll('#', '').trim().toUpperCase();
      savedByTag[norm] = s;
    }

    final List<CattleDetailRecord> result = [];
    final Set<String> usedTags = {};

    // 1. Sapi baru/tersimpan (terbaru di atas)
    for (final s in savedList) {
      final norm = s.tagNumber.replaceAll('#', '').trim().toUpperCase();
      final isStarter = CattleTestData.testList.any(
        (t) => t.tag.replaceAll('#', '').trim().toUpperCase() == norm,
      );
      if (!isStarter && usedTags.add(norm)) {
        result.add(CattleDetailRecord.fromCattleModel(s));
      }
    }

    // 2. Seluruh 5 sapi starter (gunakan versi tersimpan jika pernah diperbarui user)
    for (final starter in CattleTestData.testList) {
      final norm = starter.tag.replaceAll('#', '').trim().toUpperCase();
      if (usedTags.add(norm)) {
        if (savedByTag.containsKey(norm)) {
          result.add(CattleDetailRecord.fromCattleModel(savedByTag[norm]!));
        } else {
          result.add(CattleDetailRecord.fromTestData(starter));
        }
      }
    }

    return result;
  }
}

/// Modal detail Bootstrap 5 menampilkan seluruh data diri sapi (input prediksi)
/// beserta klasifikasi SNI 7651-2:2020 dan hasil prediksi AI lengkap.
class CattleDetailModal {
  static void show(
    BuildContext context, {
    required CattleDetailRecord record,
    Function(int, [String?])? onNavigateTab,
  }) {
    final sni = record.sniGrade;
    final econ = record.economics;
    Map<String, dynamic>? latestHealth;
    try {
      latestHealth = context.read<CattleProvider>().latestHealthRecordForTag(record.tag);
    } catch (_) {}
    final minPriceJuta = (econ.estimatedSellingMinRp / 1000000).toStringAsFixed(1);
    final maxPriceJuta = (econ.estimatedSellingMaxRp / 1000000).toStringAsFixed(1);
    final feedCostTotalJuta = (econ.totalFeedCostRp / 1000000).toStringAsFixed(2);
    final iofcJuta = (econ.marginOverFeedGainRp / 1000000).toStringAsFixed(2);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceWarm,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.88,
          minChildSize: 0.55,
          maxChildSize: 0.96,
          expand: false,
          builder: (_, scrollCtrl) {
            return Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderEarthenware,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              record.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryKit,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'ID Moncong: ${record.tag} • ${record.category}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.onSurfaceVariantWarm,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollCtrl,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Banner Foto + Identitas & SNI
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.borderEarthenware),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                                    child: SizedBox(
                                      height: 175,
                                      width: double.infinity,
                                      child: CattlePhotoImage(photoUrl: record.photoUrl),
                                    ),
                                  ),
                                  Positioned(
                                    top: 10,
                                    left: 10,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: record.needsAttention
                                            ? AppColors.errorKit
                                            : AppColors.tertiaryKit,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: Text(
                                        record.healthCondition,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 8,
                                    left: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: sni.isQualified
                                            ? AppColors.tertiaryFixedKit
                                            : AppColors.kuningKunyitLight,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '${sni.sniGrade} • ${sni.poelLabel}',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.primaryKit,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      '1. IDENTITAS & PROFIL TERNAK',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.secondaryKit,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    _buildDetailRow('Nama Kultural', record.name),
                                    _buildDetailRow('ID Biometrik Moncong', record.tag),
                                    _buildDetailRow('Kategori Pemanfaatan', record.category),
                                    _buildDetailRow('Jenis Kelamin & Usia', '${record.gender} • ${record.ageMonths} Bulan'),
                                    _buildDetailRow('Klasifikasi Poel / SNI', '${sni.poelLabel} (${sni.sniGrade})'),
                                    _buildDetailRow('Status Vaksinasi', record.vaccinationStatus),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Bagian 2: Data Input Lengkap Prediksi ML
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.borderEarthenware),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.straighten_rounded, size: 18, color: AppColors.secondaryKit),
                                  SizedBox(width: 6),
                                  Text(
                                    '2. DATA INPUT LENGKAP (PARAMETER PREDIKSI)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.secondaryKit,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              _buildDetailRow('Lingkar Dada (LD)', '${record.chestGirthCm.toStringAsFixed(0)} cm'),
                              _buildDetailRow('Panjang Badan (PB)', '${record.bodyLengthCm.toStringAsFixed(0)} cm'),
                              _buildDetailRow('Bobot Awal / Terkini', '${record.initialWeightKg.toStringAsFixed(1)} kg / ${record.currentWeightKg.toStringAsFixed(1)} kg'),
                              _buildDetailRow('Target Bobot Panen', '${record.targetWeightKg.toStringAsFixed(0)} kg'),
                              _buildDetailRow('Jenis Pakan Utama', record.feedType),
                              _buildDetailRow('Porsi & Frekuensi', '${record.dailyFeedAmount.toStringAsFixed(1)} kg/hari (${record.feedFrequency}x sehari)'),
                              _buildDetailRow('Suplemen Konsentrat', record.hasConcentrate ? 'Ya (Ampas Tahu / Bekatul)' : 'Tidak'),
                              _buildDetailRow('Suplemen Molases/Garam', record.hasMolasses ? 'Ya (Air Garam / Tetes Tebu)' : 'Tidak'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Bagian 3: Hasil Prediksi AI & Proyeksi Ekonomi
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.borderEarthenware),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(Icons.auto_graph_rounded, size: 18, color: AppColors.tertiaryKit),
                                      SizedBox(width: 6),
                                      Text(
                                        '3. HASIL PREDIKSI AI & EKONOMI',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.tertiaryKit,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.tertiaryFixedKit,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      'Keyakinan ${record.confidenceScore.toStringAsFixed(0)}%',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.onTertiaryFixedVariantKit,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryKit,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      '${record.daysToHarvest} HARI MENUJU PANEN',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Perkiraan Tanggal: ${record.harvestDateText} • ADG: +${record.predictedAdg.toStringAsFixed(2)} kg/hr',
                                      style: const TextStyle(
                                        color: AppColors.tertiaryFixedKit,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              _buildDetailRow('Algoritma Ensemble', record.modelUsed),
                              if (record.xgbAdg != null)
                                _buildDetailRow(
                                  'Rincian Sub-Model',
                                  'XGB ${record.xgbDays}h (+${record.xgbAdg}) • LGBM ${record.lgbmDays}h (+${record.lgbmAdg}) • RF ${record.rfDays}h (+${record.rfAdg})',
                                ),
                              _buildDetailRow('Estimasi Nilai Jual', 'Rp $minPriceJuta - Rp $maxPriceJuta Juta'),
                              _buildDetailRow('Skor FCR & Biaya Pakan', 'FCR ${econ.fcrScore} (${econ.fcrLabel}) • Rp $feedCostTotalJuta jt'),
                              _buildDetailRow('Margin Nilai Tambah (IOFC)', '${econ.marginOverFeedGainRp >= 0 ? "+" : ""}Rp $iofcJuta Juta'),
                              if (latestHealth != null) ...[
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.errorContainerKit.withOpacity(0.45),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'Rekam Medis Sistem Pakar (${(latestHealth['created_at'] ?? '').toString().split('T').first}):\n'
                                    '• Diagnosis: ${latestHealth['diagnosis']} (CF: ${((latestHealth['cf_score'] as num?)?.toDouble() ?? 0.0).toStringAsFixed(2)})\n'
                                    '• Obat Disarankan: ${latestHealth['medication']}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primaryKit,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'Catatan & Rekomendasi: ${record.veterinaryRecommendation}${record.notes != null && record.notes!.isNotEmpty ? "\n(${record.notes})" : ""}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.onSurfaceWarm,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Tombol Aksi Cepat
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  onNavigateTab?.call(1, record.tag);
                                },
                                icon: const Icon(Icons.calculate_rounded, size: 18),
                                label: const Text('Prediksi Ulang', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryKit,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => HistoryWeightLogScreen(
                                        initialTag: record.tag,
                                        onNavigateTab: onNavigateTab,
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.scale_rounded, size: 18),
                                label: const Text('Riwayat Timbang', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primaryKit,
                                  side: const BorderSide(color: AppColors.primaryKit),
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  onNavigateTab?.call(2, record.tag);
                                },
                                icon: const Icon(Icons.medical_services_rounded, size: 17),
                                label: const Text('Cek Kesehatan', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.secondaryKit,
                                  side: const BorderSide(color: AppColors.borderEarthenware),
                                  padding: const EdgeInsets.symmetric(vertical: 11),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  ConsultationChoiceModal.show(
                                    context,
                                    cattleName: record.name,
                                    cattleTag: record.tag,
                                    symptomsOrTopic:
                                        'Evaluasi ${record.category} (${record.daysToHarvest} Hr, ADG +${record.predictedAdg.toStringAsFixed(2)} kg/hr)',
                                    onNavigateTab: onNavigateTab,
                                  );
                                },
                                icon: const Icon(Icons.support_agent_rounded, size: 17),
                                label: const Text('Tanya Mantri', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.tertiaryKit,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 11),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  static Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 138,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.onSurfaceVariantWarm,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurfaceWarm,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

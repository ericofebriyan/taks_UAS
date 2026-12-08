import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../history/presentation/history_weight_log_screen.dart';
import '../../consultation/presentation/widgets/consultation_choice_modal.dart';
import '../../prediction/providers/cattle_provider.dart';
import 'all_cattle_list_screen.dart';
import 'widgets/add_cattle_full_modal.dart';
import 'widgets/cattle_detail_modal.dart';
import 'widgets/cattle_photo_image.dart';
import 'widgets/tele_vet_top_header.dart';

/// Screen 1: Kandang Sapi Saya (Dashboard Monitoring Tele-Vet Madura)
/// Sesuai dengan desain Stitch Bootstrap Figma UI Kit (kandang_sapi_saya/code.html)
class DashboardScreen extends StatefulWidget {
  final Function(int, [String?])? onNavigateTab;

  const DashboardScreen({super.key, this.onNavigateTab});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  void _openAllCattleDirectory(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AllCattleListScreen(
          onNavigateTab: widget.onNavigateTab,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final savedCattle = context.watch<CattleProvider>().cattleList;
    final allRecords = CattleDetailRecord.buildMergedList(savedCattle);
    // Di Beranda hanya tampilkan maksimal 3 sapi sorotan agar ringkas;
    // seluruh populasi (5 bawaan + input baru) dapat dilihat di halaman Semua Daftar Sapi.
    final highlightRecords = allRecords.take(3).toList();

    return Scaffold(
      backgroundColor: AppColors.surfaceWarm,
      body: SafeArea(
        child: Column(
          children: [
            // Fixed Header Top Bar bersama (Semua Sapi + Profil Pak Salam)
            TeleVetTopHeader(onNavigateTab: widget.onNavigateTab),

            // Main Scrollable Area
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Salam Hangat & Lokasi Kandang
                    _buildGreetingCard(),
                    const SizedBox(height: 12),

                    // 2. Tombol Utama: Tambah Sapi Lengkap dengan Foto Moncong AI
                    _buildAddCattleMuzzleCard(context),
                    const SizedBox(height: 14),

                    // 3. Ringkasan Populasi Lengkap (5 Starter + Sapi Baru)
                    _buildSummaryMetricsGrid(allRecords),
                    const SizedBox(height: 16),

                    // 4. Judul Daftar Sapi Sorotan + Tautan ke Semua Sapi
                    _buildCattleListHeader(context, allRecords.length),
                    const SizedBox(height: 12),

                    // 5. Kartu Sorotan Kandang (Maksimal 3 sapi di beranda)
                    for (final item in highlightRecords) ...[
                      _buildDashboardHighlightCard(context, item),
                      const SizedBox(height: 14),
                    ],

                    // Tombol Lihat Semua Daftar Sapi
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _openAllCattleDirectory(context),
                        icon: const Icon(Icons.format_list_bulleted_rounded, size: 18),
                        label: Text(
                          'Lihat Semua Daftar Sapi (${allRecords.length} Ekor) & Identitas Lengkap',
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primaryKit,
                          side: const BorderSide(color: AppColors.borderEarthenware),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 8. Panduan Mudah Peternak Desa (Tips Cepat Gemuk Desa)
                    _buildVillageTipsCard(),
                    const SizedBox(height: 14),

                    // 9. Bantuan Cepat Mantri Hewan Desa
                    _buildEmergencyCallBanner(context),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // 1. SALAM HANGAT & LOKASI KANDANG
  // ==========================================================================
  Widget _buildGreetingCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderEarthenware),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A2A170F),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  color: AppColors.secondaryContainerKit,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.waving_hand_rounded,
                  color: AppColors.onSecondaryContainerKit,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Halo, Pak Salam!',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryKit,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: const [
                      Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: AppColors.secondaryKit,
                      ),
                      SizedBox(width: 3),
                      Text(
                        'Kandang Desa Guluk-Guluk, Sumenep',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.onSurfaceVariantWarm,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.tertiaryFixedKit,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'Cuaca Cerah',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.onTertiaryFixedVariantKit,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // 2. TOMBOL UTAMA: TAMBAH SAPI DENGAN FOTO MUKA & INPUT LENGKAP
  // ==========================================================================
  Widget _buildAddCattleMuzzleCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderEarthenware),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A2A170F),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryKit,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
              icon: const Icon(Icons.photo_camera_rounded, size: 26),
              label: const Text(
                'Foto & Tambah Sapi Baru',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
              ),
              onPressed: () => AddCattleFullModal.show(
                context,
                onNavigateTab: widget.onNavigateTab,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Icon(
                Icons.verified_rounded,
                size: 17,
                color: AppColors.secondaryKit,
              ),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Foto moncong AI + isi identitas lengkap, ukuran pita meteran, & pakan untuk prediksi panen langsung.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.onSurfaceVariantWarm,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // 3. RINGKASAN JUMLAH SAPI DI KANDANG (3 KARTU RINGKAS DINAMIS)
  // ==========================================================================
  Widget _buildSummaryMetricsGrid(List<CattleDetailRecord> allRecords) {
    final totalCount = allRecords.length;
    final readyCount = allRecords.where((r) => r.isReadyToSell).length;
    final attentionCount = allRecords.where((r) => r.needsAttention).length;
    final customAddedCount = allRecords.where((r) => r.isCustomSaved).length;

    return Row(
      children: [
        // 1. Total Sapi
        Expanded(
          child: InkWell(
            onTap: () => _openAllCattleDirectory(context),
            borderRadius: BorderRadius.circular(12),
            child: _buildMetricTile(
              title: 'Isi Kandang',
              count: '$totalCount',
              unit: 'Ekor',
              tagLabel: customAddedCount == 0
                  ? 'Tap Lihat Semua'
                  : '+$customAddedCount Sapi Baru',
              tagBg: AppColors.tertiaryFixedKit,
              tagColor: AppColors.onTertiaryFixedVariantKit,
              accentWidget: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppColors.tertiaryKit,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),

        // 2. Siap Jual
        Expanded(
          child: _buildMetricTile(
            title: 'Siap Jual',
            count: '$readyCount',
            unit: 'Ekor',
            tagLabel: 'Bobot ≥ 400 kg',
            tagBg: AppColors.surfaceContainerHigh,
            tagColor: AppColors.secondaryKit,
            accentWidget: const Icon(
              Icons.payments_rounded,
              size: 17,
              color: AppColors.secondaryKit,
            ),
          ),
        ),
        const SizedBox(width: 8),

        // 3. Butuh Perhatian
        Expanded(
          child: _buildMetricTile(
            title: 'Perhatian',
            count: '$attentionCount',
            unit: 'Ekor',
            tagLabel: 'Pantau Kesehatan',
            tagBg: AppColors.errorContainerKit,
            tagColor: AppColors.onErrorContainerKit,
            accentWidget: const Icon(
              Icons.priority_high_rounded,
              size: 17,
              color: AppColors.errorKit,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricTile({
    required String title,
    required String count,
    required String unit,
    required String tagLabel,
    required Color tagBg,
    required Color tagColor,
    required Widget accentWidget,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderEarthenware),
        boxShadow: const [
          BoxShadow(
            color: Color(0x082A170F),
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.onSurfaceVariantWarm,
                ),
              ),
              accentWidget,
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                count,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurfaceWarm,
                ),
              ),
              const SizedBox(width: 3),
              Text(
                unit,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.onSurfaceVariantWarm,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 2.5),
            decoration: BoxDecoration(
              color: tagBg,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              tagLabel,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: tagColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // 4. JUDUL DAFTAR SAPI SOROTAN BERANDA
  // ==========================================================================
  Widget _buildCattleListHeader(BuildContext context, int totalCount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: const [
            Icon(Icons.pets_rounded, size: 20, color: AppColors.secondaryKit),
            SizedBox(width: 6),
            Text(
              'Sorotan Kandang Pak Salam',
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurfaceWarm,
              ),
            ),
          ],
        ),
        InkWell(
          onTap: () => _openAllCattleDirectory(context),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: Text(
              'Lihat Semua ($totalCount) ->',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryKit,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================================
  // 5. KARTU SAPI TERPADU DI BERANDA (Dengan Fitur Detail Lengkap & Prediksi)
  // ==========================================================================
  Widget _buildDashboardHighlightCard(
    BuildContext context,
    CattleDetailRecord item,
  ) {
    final sni = item.sniGrade;
    final econ = item.economics;
    final minVal = (econ.estimatedSellingMinRp / 1000000).toStringAsFixed(1).replaceAll('.', ',');
    final maxVal = (econ.estimatedSellingMaxRp / 1000000).toStringAsFixed(1).replaceAll('.', ',');

    Color badgeBg = AppColors.tertiaryKit;
    Color badgeFg = Colors.white;
    IconData badgeIcon = Icons.check_circle_rounded;
    String badgeText = 'Gemuk & Sehat';

    if (item.needsAttention) {
      badgeBg = AppColors.secondaryContainerKit;
      badgeFg = AppColors.onSecondaryContainerKit;
      badgeIcon = Icons.info_rounded;
      badgeText = 'Perlu Dicek';
    } else if (item.isReadyToSell) {
      badgeBg = AppColors.tertiaryContainerKit;
      badgeFg = Colors.white;
      badgeIcon = Icons.stars_rounded;
      badgeText = 'SIAP PANEN / JUAL!';
    }

    return InkWell(
      onTap: () => CattleDetailModal.show(
        context,
        record: item,
        onNavigateTab: widget.onNavigateTab,
      ),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderEarthenware),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0C2A170F),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Foto Sapi & Floating Badges
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(13)),
                  child: SizedBox(
                    width: double.infinity,
                    height: 175,
                    child: CattlePhotoImage(photoUrl: item.photoUrl),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(color: Color(0x33000000), blurRadius: 4),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(badgeIcon, size: 14, color: badgeFg),
                        const SizedBox(width: 4),
                        Text(
                          badgeText,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: badgeFg,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Badge SNI 7651-2:2020
                Positioned(
                  bottom: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: sni.isQualified
                          ? AppColors.tertiaryFixedKit
                          : AppColors.kuningKunyitLight,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      sni.isQualified ? sni.sniGrade : item.category,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryKit,
                      ),
                    ),
                  ),
                ),
                // Bottom Right Badge: ID Muka
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xCC2A170F),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.photo_camera_rounded, size: 12, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          'ID Muka: ${item.tag}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.name,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryKit,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 1),
                            Text(
                              '${item.category} • ${item.gender} (${item.ageMonths} Bln)',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.onSurfaceVariantWarm,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${item.currentWeightKg.toStringAsFixed(0)} kg',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.onSurfaceWarm,
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.trending_up_rounded, size: 14, color: AppColors.tertiaryKit),
                              const SizedBox(width: 2),
                              Text(
                                '+${item.predictedAdg.toStringAsFixed(2)} kg / hari',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.tertiaryKit,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Kotak Taksiran Panen / Peringatan Kesehatan
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: item.needsAttention
                          ? AppColors.surfaceContainerHigh
                          : AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: item.needsAttention
                        ? Row(
                            children: [
                              const Icon(Icons.warning_rounded, size: 20, color: AppColors.secondaryKit),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '${item.healthCondition}: Periksa di Sistem Pakar & pantau pakan (${item.dailyFeedAmount.toStringAsFixed(1)} kg/hr).',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.onSurfaceWarm,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Siap Dijual Sekitar:',
                                    style: TextStyle(fontSize: 11, color: AppColors.onSurfaceVariantWarm),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    '${item.daysToHarvest} Hari Lagi (${item.harvestDateText})',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.secondaryKit,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text(
                                    'Taksiran Nilai:',
                                    style: TextStyle(fontSize: 11, color: AppColors.onSurfaceVariantWarm),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    'Rp $minVal - $maxVal Juta',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryKit,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 10),

                  // Tombol Aksi Utama per Sapi
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryKit,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          icon: const Icon(Icons.assignment_ind_rounded, size: 17),
                          label: const Text(
                            'Data Lengkap & Prediksi',
                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                          ),
                          onPressed: () => CattleDetailModal.show(
                            context,
                            record: item,
                            onNavigateTab: widget.onNavigateTab,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: item.needsAttention
                                ? AppColors.secondaryContainerKit
                                : AppColors.surfaceContainer,
                            foregroundColor: item.needsAttention
                                ? AppColors.onSecondaryContainerKit
                                : AppColors.primaryKit,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          icon: Icon(
                            item.needsAttention
                                ? Icons.health_and_safety_rounded
                                : Icons.calculate_rounded,
                            size: 17,
                          ),
                          label: Text(
                            item.needsAttention ? 'Cek Sakit Apa?' : 'Hitung Panen',
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                          ),
                          onPressed: () {
                            widget.onNavigateTab?.call(
                              item.needsAttention ? 2 : 1,
                              item.tag,
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryContainerKit,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          icon: Icon(
                            item.needsAttention ? Icons.phone_in_talk_rounded : Icons.scale_rounded,
                            size: 17,
                          ),
                          label: Text(
                            item.needsAttention ? 'Tanya Dokter' : 'Catat Berat Baru',
                            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                          ),
                          onPressed: () {
                            if (item.needsAttention) {
                              ConsultationChoiceModal.show(
                                context,
                                cattleName: item.name,
                                cattleTag: item.tag,
                                symptomsOrTopic: item.healthCondition,
                                onNavigateTab: widget.onNavigateTab,
                              );
                            } else {
                              _openHistoryScreen(context, item.tag);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // 8. PANDUAN MUDAH PETERNAK DESA (TIPS CEPAT GEMUK DESA)
  // ==========================================================================
  Widget _buildVillageTipsCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderEarthenware),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A2A170F),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.lightbulb_rounded, size: 22, color: AppColors.secondaryKit),
              SizedBox(width: 6),
              Text(
                'Tips Cepat Gemuk Desa',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurfaceWarm,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Tip 1
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: AppColors.secondaryKit,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        '1',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Campuran Rumput Gajah + Ampas Tahu',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryKit,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Padding(
                  padding: EdgeInsets.only(left: 30),
                  child: Text(
                    'Beri cacahan rumput gajah segar yang dicampur 2 ember ampas tahu basah setiap jam 9 pagi dan 4 sore. Jangan lupa taburi sedikit garam dapur agar nafsu makan sapi makin lahap.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.onSurfaceVariantWarm,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Tip 2
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: AppColors.secondaryKit,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        '2',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Jaga Air Minum Bersih',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryKit,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Padding(
                  padding: EdgeInsets.only(left: 30),
                  child: Text(
                    'Sapi gemuk butuh minum 30-40 liter per hari. Pastikan bak minum dikuras 2 hari sekali agar tidak berlumut.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.onSurfaceVariantWarm,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // 9. BANTUAN CEPAT MANTRI HEWAN DESA
  // ==========================================================================
  Widget _buildEmergencyCallBanner(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.secondaryContainerKit,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x122A170F),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Ada Sapi Sakit Mendadak?',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSecondaryContainerKit,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Mantri hewan Sumenep siap meluncur ke kandang.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.onSecondaryContainerKit,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primaryKit,
              elevation: 1,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.call_rounded, size: 17),
            label: const Text(
              'Panggil Mantri',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
            onPressed: () {
              ConsultationChoiceModal.show(
                context,
                cattleName: 'Sapi Melati',
                cattleTag: 'MDR-2024-004',
                symptomsOrTopic: 'Kondisi Darurat Triase Merah Kandang',
                onNavigateTab: widget.onNavigateTab,
              );
            },
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // INTERACTIVE MODALS
  // ==========================================================================

  void _openHistoryScreen(BuildContext context, String tag) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HistoryWeightLogScreen(
          initialTag: tag,
          onNavigateTab: widget.onNavigateTab,
        ),
      ),
    );
  }
}

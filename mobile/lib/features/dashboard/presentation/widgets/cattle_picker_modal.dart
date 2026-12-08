import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../prediction/providers/cattle_provider.dart';
import 'add_cattle_full_modal.dart';
import 'cattle_detail_modal.dart';
import 'cattle_photo_image.dart';

/// Modal pemilih sapi terpadu yang menampilkan daftar reaktif yang 100% sama dengan
/// halaman Kandang & Semua Daftar Sapi (pencarian, filter, SNI, ADG, foto, dan detail lengkap).
class CattlePickerModal {
  static void show(
    BuildContext context, {
    required String title,
    String? selectedTag,
    required ValueChanged<CattleDetailRecord> onSelected,
    Function(int, [String?])? onNavigateTab,
  }) {
    final searchCtrl = TextEditingController();
    String query = '';
    String filterMode = 'Semua';
    final normSelected = (selectedTag ?? '').replaceAll('#', '').trim().toUpperCase();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceWarm,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (modalCtx, setModalState) {
          return DraggableScrollableSheet(
            initialChildSize: 0.78,
            minChildSize: 0.50,
            maxChildSize: 0.94,
            expand: false,
            builder: (_, scrollCtrl) {
              return Consumer<CattleProvider>(
                builder: (_, prov, _) {
                  final allRecords = CattleDetailRecord.buildMergedList(prov.cattleList);
                  final filtered = allRecords.where((r) {
                    if (filterMode == 'Siap Jual' && !r.isReadyToSell) return false;
                    if (filterMode == 'Perlu Perhatian' && !r.needsAttention) return false;
                    if (filterMode == 'Input Baru' && !r.isCustomSaved) return false;
                    if (query.trim().isNotEmpty) {
                      final q = query.trim().toLowerCase();
                      return r.name.toLowerCase().contains(q) ||
                          r.tag.toLowerCase().contains(q) ||
                          r.category.toLowerCase().contains(q);
                    }
                    return true;
                  }).toList();

                  return SafeArea(
                    child: Column(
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
                                      '$title (${allRecords.length} Ekor)',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.onSurfaceWarm,
                                      ),
                                    ),
                                    const Text(
                                      'Tersinkron langsung dengan data Kandang & Semua Sapi',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.onSurfaceVariantWarm,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: () => AddCattleFullModal.show(
                                  context,
                                  onNavigateTab: onNavigateTab,
                                ),
                                icon: const Icon(Icons.add_a_photo_rounded, size: 15),
                                label: const Text(
                                  'Tambah',
                                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryKit,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () => Navigator.pop(ctx),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            children: [
                              TextField(
                                controller: searchCtrl,
                                onChanged: (v) => setModalState(() => query = v),
                                decoration: InputDecoration(
                                  hintText: 'Cari nama sapi, ID moncong, atau kategori...',
                                  hintStyle: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.onSurfaceVariantWarm,
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.search_rounded,
                                    color: AppColors.secondaryKit,
                                    size: 20,
                                  ),
                                  suffixIcon: query.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(Icons.clear_rounded, size: 18),
                                          onPressed: () {
                                            searchCtrl.clear();
                                            setModalState(() => query = '');
                                          },
                                        )
                                      : null,
                                  filled: true,
                                  fillColor: Colors.white,
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: AppColors.borderEarthenware),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(color: AppColors.borderEarthenware),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                height: 32,
                                child: ListView(
                                  scrollDirection: Axis.horizontal,
                                  children: [
                                    for (final f in [
                                      'Semua',
                                      'Siap Jual',
                                      'Perlu Perhatian',
                                      'Input Baru',
                                    ]) ...[
                                      _buildFilterChip(
                                        label: f,
                                        count: _countForFilter(allRecords, f),
                                        selected: filterMode == f,
                                        onTap: () => setModalState(() => filterMode = f),
                                      ),
                                      const SizedBox(width: 6),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: filtered.isEmpty
                              ? Center(
                                  child: Text(
                                    'Tidak ada sapi sesuai filter "$filterMode".',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.onSurfaceVariantWarm,
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  controller: scrollCtrl,
                                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                                  itemBuilder: (_, idx) {
                                    final r = filtered[idx];
                                    final isSelected = normSelected.isNotEmpty &&
                                        r.tag.replaceAll('#', '').trim().toUpperCase() == normSelected;
                                    final latestHr = prov.latestHealthRecordForTag(r.tag);
                                    return _buildPickerCard(
                                      context: context,
                                      modalCtx: ctx,
                                      record: r,
                                      isSelected: isSelected,
                                      latestHealth: latestHr,
                                      onSelected: onSelected,
                                      onNavigateTab: onNavigateTab,
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  static int _countForFilter(List<CattleDetailRecord> all, String mode) {
    if (mode == 'Siap Jual') return all.where((r) => r.isReadyToSell).length;
    if (mode == 'Perlu Perhatian') return all.where((r) => r.needsAttention).length;
    if (mode == 'Input Baru') return all.where((r) => r.isCustomSaved).length;
    return all.length;
  }

  static Widget _buildFilterChip({
    required String label,
    required int count,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryKit : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primaryKit : AppColors.borderEarthenware,
          ),
        ),
        child: Text(
          '$label ($count)',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: selected ? Colors.white : AppColors.onSurfaceWarm,
          ),
        ),
      ),
    );
  }

  static Widget _buildPickerCard({
    required BuildContext context,
    required BuildContext modalCtx,
    required CattleDetailRecord record,
    required bool isSelected,
    required Map<String, dynamic>? latestHealth,
    required ValueChanged<CattleDetailRecord> onSelected,
    Function(int, [String?])? onNavigateTab,
  }) {
    final sni = record.sniGrade;
    final statusBg = record.needsAttention
        ? AppColors.errorContainerKit
        : (record.isReadyToSell ? AppColors.tertiaryKit : AppColors.tertiaryFixedKit);
    final statusFg = record.needsAttention
        ? AppColors.onErrorContainerKit
        : (record.isReadyToSell ? Colors.white : AppColors.onTertiaryFixedVariantKit);
    final statusText = record.needsAttention
        ? 'Perlu Perhatian'
        : (record.isReadyToSell ? 'Siap Panen' : 'Sehat');

    return InkWell(
      onTap: () {
        onSelected(record);
        Navigator.pop(modalCtx);
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.surfaceContainerHigh : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primaryKit : AppColors.borderEarthenware,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 60,
                    height: 60,
                    child: CattlePhotoImage(photoUrl: record.photoUrl, fallbackIconSize: 24),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              record.name,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryKit,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: statusBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              statusText,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: statusFg,
                              ),
                            ),
                          ),
                          if (isSelected) ...[
                            const SizedBox(width: 5),
                            const Icon(Icons.check_circle_rounded, color: AppColors.primaryKit, size: 18),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'ID Muka: ${record.tag} • ${record.category} (${record.gender}, ${record.ageMonths} Bln)',
                        style: const TextStyle(fontSize: 11, color: AppColors.onSurfaceVariantWarm),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 5,
                        runSpacing: 4,
                        children: [
                          _badge(
                            'BB: ${record.currentWeightKg.toStringAsFixed(0)}/${record.targetWeightKg.toStringAsFixed(0)} kg',
                            AppColors.surfaceContainerLow,
                            AppColors.onSurfaceWarm,
                          ),
                          _badge(
                            'Panen ${record.daysToHarvest} Hr (+${record.predictedAdg.toStringAsFixed(2)}/h)',
                            AppColors.surfaceContainer,
                            AppColors.primaryKit,
                          ),
                          _badge(
                            sni.isQualified ? sni.sniGrade : record.category,
                            AppColors.tertiaryFixedKit,
                            AppColors.onTertiaryFixedVariantKit,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (latestHealth != null) ...[
              const SizedBox(height: 7),
              Text(
                'Rekam Medis: ${latestHealth['diagnosis']} (${latestHealth['medication']})',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondaryKit,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    CattleDetailModal.show(
                      context,
                      record: record,
                      onNavigateTab: onNavigateTab,
                    );
                  },
                  icon: const Icon(Icons.assignment_ind_rounded, size: 14),
                  label: const Text('Data Lengkap', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryKit,
                    side: const BorderSide(color: AppColors.borderEarthenware),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    onSelected(record);
                    Navigator.pop(modalCtx);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryKit,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text(
                    'Pilih Sapi Ini',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Widget _badge(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}

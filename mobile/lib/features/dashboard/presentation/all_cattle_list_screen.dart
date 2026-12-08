import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../prediction/providers/cattle_provider.dart';
import 'widgets/add_cattle_full_modal.dart';
import 'widgets/cattle_detail_modal.dart';
import 'widgets/cattle_photo_image.dart';
import '../../history/presentation/history_weight_log_screen.dart';

/// Halaman lengkap menampilkan seluruh populasi sapi terdaftar
/// (5 sapi starter + seluruh sapi baru yang disimpan pengguna) beserta pencarian & filter.
class AllCattleListScreen extends StatefulWidget {
  final Function(int, [String?])? onNavigateTab;

  const AllCattleListScreen({
    super.key,
    this.onNavigateTab,
  });

  @override
  State<AllCattleListScreen> createState() => _AllCattleListScreenState();
}

class _AllCattleListScreenState extends State<AllCattleListScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  String _filterMode = 'Semua';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<CattleDetailRecord> _applyFilter(List<CattleDetailRecord> all) {
    return all.where((r) {
      if (_filterMode == 'Siap Jual' && !r.isReadyToSell) return false;
      if (_filterMode == 'Perlu Perhatian' && !r.needsAttention) return false;
      if (_filterMode == 'Input Baru' && !r.isCustomSaved) return false;
      if (_query.trim().isNotEmpty) {
        final q = _query.trim().toLowerCase();
        final matchName = r.name.toLowerCase().contains(q);
        final matchTag = r.tag.toLowerCase().contains(q);
        final matchCat = r.category.toLowerCase().contains(q);
        return matchName || matchTag || matchCat;
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final savedCattle = context.watch<CattleProvider>().cattleList;
    final allRecords = CattleDetailRecord.buildMergedList(savedCattle);
    final filtered = _applyFilter(allRecords);

    return Scaffold(
      backgroundColor: AppColors.surfaceWarm,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, allRecords.length),
            Expanded(
              child: Column(
                children: [
                  _buildSearchAndFilters(allRecords),
                  Expanded(
                    child: filtered.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.search_off_rounded,
                                  size: 48,
                                  color: AppColors.onSurfaceVariantWarm,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tidak ada sapi yang cocok dengan filter "$_filterMode".',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.onSurfaceVariantWarm,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (_, idx) => _buildCattleDirectoryCard(context, filtered[idx]),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, int totalCount) {
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        border: Border(
          bottom: BorderSide(color: AppColors.borderEarthenware, width: 1.0),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: AppColors.onSurfaceWarm),
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(width: 4),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Semua Daftar Sapi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryKit,
                    ),
                  ),
                  Text(
                    'Total $totalCount Ekor Terdaftar di Kandang',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.onSurfaceVariantWarm,
                    ),
                  ),
                ],
              ),
            ],
          ),
          ElevatedButton.icon(
            onPressed: () => AddCattleFullModal.show(
              context,
              onNavigateTab: widget.onNavigateTab,
            ),
            icon: const Icon(Icons.add_a_photo_rounded, size: 16),
            label: const Text('Tambah', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryKit,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilters(List<CattleDetailRecord> allRecords) {
    final filters = [
      'Semua',
      'Siap Jual',
      'Perlu Perhatian',
      'Input Baru',
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      color: AppColors.surfaceWarm,
      child: Column(
        children: [
          TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Cari nama sapi, ID moncong, atau kategori...',
              hintStyle: const TextStyle(fontSize: 13, color: AppColors.onSurfaceVariantWarm),
              prefixIcon: const Icon(Icons.search_rounded, color: AppColors.secondaryKit),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
          const SizedBox(height: 10),
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final f = filters[idx];
                final selected = _filterMode == f;
                int count = allRecords.length;
                if (f == 'Siap Jual') {
                  count = allRecords.where((r) => r.isReadyToSell).length;
                } else if (f == 'Perlu Perhatian') {
                  count = allRecords.where((r) => r.needsAttention).length;
                } else if (f == 'Input Baru') {
                  count = allRecords.where((r) => r.isCustomSaved).length;
                }
                return InkWell(
                  onTap: () => setState(() => _filterMode = f),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primaryKit : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: selected ? AppColors.primaryKit : AppColors.borderEarthenware,
                      ),
                    ),
                    child: Text(
                      '$f ($count)',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: selected ? Colors.white : AppColors.onSurfaceWarm,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCattleDirectoryCard(BuildContext context, CattleDetailRecord item) {
    final sni = item.sniGrade;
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
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 78,
                      height: 78,
                      child: CattlePhotoImage(photoUrl: item.photoUrl),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.name,
                                style: const TextStyle(
                                  fontSize: 15.5,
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
                                color: item.needsAttention
                                    ? AppColors.errorContainerKit
                                    : AppColors.tertiaryFixedKit,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                item.needsAttention ? 'Perlu Perhatian' : 'Sehat',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: item.needsAttention
                                      ? AppColors.onErrorContainerKit
                                      : AppColors.onTertiaryFixedVariantKit,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'ID: ${item.tag} • ${item.category} (${item.gender}, ${item.ageMonths} Bln)',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.onSurfaceVariantWarm,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            _miniTag(
                              'BB: ${item.currentWeightKg.toStringAsFixed(0)} / ${item.targetWeightKg.toStringAsFixed(0)} kg',
                              AppColors.surfaceContainer,
                              AppColors.onSurfaceWarm,
                            ),
                            _miniTag(
                              'Panen: ${item.daysToHarvest} Hr (+${item.predictedAdg.toStringAsFixed(2)}/h)',
                              AppColors.surfaceContainerHigh,
                              AppColors.primaryKit,
                            ),
                            _miniTag(
                              sni.isQualified ? sni.sniGrade : 'Penggemukan',
                              sni.isQualified ? AppColors.tertiaryFixedKit : AppColors.kuningKunyitLight,
                              AppColors.onSurfaceWarm,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => CattleDetailModal.show(
                        context,
                        record: item,
                        onNavigateTab: widget.onNavigateTab,
                      ),
                      icon: const Icon(Icons.assignment_ind_rounded, size: 16),
                      label: const Text(
                        'Lihat Semua Data & Prediksi',
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryKit,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onNavigateTab?.call(1, item.tag);
                    },
                    icon: const Icon(Icons.calculate_rounded, size: 16),
                    label: const Text('Panen', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryKit,
                      side: const BorderSide(color: AppColors.borderEarthenware),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                  const SizedBox(width: 6),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => HistoryWeightLogScreen(
                            initialTag: item.tag,
                            onNavigateTab: widget.onNavigateTab,
                          ),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.secondaryKit,
                      side: const BorderSide(color: AppColors.borderEarthenware),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Icon(Icons.scale_rounded, size: 17),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniTag(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}

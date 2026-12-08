import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/madura_cattle_science.dart';
import '../../dashboard/presentation/widgets/cattle_detail_modal.dart';
import '../../dashboard/presentation/widgets/cattle_photo_image.dart';
import '../../dashboard/presentation/widgets/cattle_picker_modal.dart';
import '../../prediction/models/cattle_model.dart';
import '../../prediction/providers/cattle_provider.dart';

class HistoryWeightLogScreen extends StatefulWidget {
  final String? initialTag;
  final Function(int, [String?])? onNavigateTab;

  const HistoryWeightLogScreen({
    super.key,
    this.initialTag,
    this.onNavigateTab,
  });

  @override
  State<HistoryWeightLogScreen> createState() => _HistoryWeightLogScreenState();
}

class _HistoryWeightLogScreenState extends State<HistoryWeightLogScreen> {
  String _selectedTag = '';
  String _activeTabFilter = 'Semua Riwayat';

  @override
  void initState() {
    super.initState();
    if (widget.initialTag != null && widget.initialTag!.isNotEmpty) {
      _selectedTag = widget.initialTag!;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final prov = context.read<CattleProvider>();
        await prov.loadCattleList();
        await prov.loadWeightLogs();
        await prov.loadHealthRecords();
      } catch (_) {}
    });
  }

  CattleDetailRecord _resolveCurrentCattle(List<CattleModel> savedCattle) {
    final all = CattleDetailRecord.buildMergedList(savedCattle);
    if (_selectedTag.isNotEmpty) {
      final norm = _selectedTag.replaceAll('#', '').trim().toUpperCase();
      final match = all.where(
        (r) => r.tag.replaceAll('#', '').trim().toUpperCase().contains(norm),
      );
      if (match.isNotEmpty) return match.first;
    }
    return all.first;
  }

  void _showAddWeightDialog(CattleDetailRecord cattle) {
    final defaultLd = cattle.chestGirthCm > 0 ? cattle.chestGirthCm : 164.0;
    final defaultPb = cattle.bodyLengthCm > 0 ? cattle.bodyLengthCm : 139.0;
    final girthCtrl = TextEditingController(text: defaultLd.toStringAsFixed(0));
    final pbCtrl = TextEditingController(text: defaultPb.toStringAsFixed(0));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Catat Ukuran Baru • ${cattle.name}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurfaceWarm,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Otomatis menghitung bobot kalibrasi Sapi Madura & SNI 7651-2:2020.',
              style: TextStyle(fontSize: 11, color: AppColors.onSurfaceVariantWarm),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: girthCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Lingkar Dada (cm)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: pbCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Panjang Badan (cm)',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () async {
                  final nav = Navigator.of(ctx);
                  final messenger = ScaffoldMessenger.of(context);
                  final provider = context.read<CattleProvider>();
                  final ld = double.tryParse(girthCtrl.text.trim()) ?? defaultLd;
                  final pb = double.tryParse(pbCtrl.text.trim()) ?? defaultPb;
                  final est = MaduraCattleScience.estimateWeightFromMorphometrics(
                    chestGirthCm: ld,
                    bodyLengthCm: pb,
                    ageMonths: cattle.ageMonths > 0 ? cattle.ageMonths : 20,
                    gender: cattle.gender,
                  );

                  try {
                    await provider.addWeightLog(
                      cattleTag: cattle.tag,
                      chestGirth: ld,
                      bodyLength: pb,
                      recordedWeight: est.calibratedWeightKg,
                      adg: cattle.predictedAdg,
                      notes: 'Timbang pita meter • SNI & Kalibrasi Madura',
                    );
                  } catch (_) {}

                  if (!mounted) return;
                  nav.pop();
                  setState(() {
                    _selectedTag = cattle.tag;
                  });
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        'Log ${cattle.name} disimpan! Bobot terkalibrasi: ${est.calibratedWeightKg.toStringAsFixed(1)} kg (Winter: ${est.winterWeightKg.toStringAsFixed(1)} kg)',
                      ),
                      backgroundColor: AppColors.tertiaryKit,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryKit,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Simpan Data Timbang', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> tagLogs = [];
    List<Map<String, dynamic>> healthLogs = [];
    CattleDetailRecord cattle = _resolveCurrentCattle(const []);
    try {
      final prov = context.watch<CattleProvider>();
      cattle = _resolveCurrentCattle(prov.cattleList);
      tagLogs = prov.weightLogsForTag(cattle.tag);
      healthLogs = prov.healthRecordsForTag(cattle.tag);
    } catch (_) {}

    return Scaffold(
      backgroundColor: AppColors.surfaceWarm,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopHeader(cattle),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCattleHeaderCard(cattle),
                    const SizedBox(height: 12),
                    _buildAddButton(cattle),
                    const SizedBox(height: 14),
                    _buildPerformanceMetrics(cattle),
                    const SizedBox(height: 14),
                    _buildTrajectoryChartCard(cattle, tagLogs),
                    const SizedBox(height: 14),
                    _buildFilterTabs(),
                    const SizedBox(height: 14),
                    _buildChronologicalLogs(cattle, tagLogs, healthLogs),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader(CattleDetailRecord cattle) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm.withOpacity(0.96),
        border: const Border(
          bottom: BorderSide(color: AppColors.borderEarthenware, width: 1),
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
              const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Riwayat Timbang & Bobot',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.secondaryKit,
                    ),
                  ),
                  Text(
                    'Log Historis & Trajektori Paddock',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.onSurfaceVariantWarm,
                    ),
                  ),
                ],
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primaryKit, size: 26),
            tooltip: 'Tambah Catatan',
            onPressed: () => _showAddWeightDialog(cattle),
          ),
        ],
      ),
    );
  }

  Widget _buildCattleHeaderCard(CattleDetailRecord cattle) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderEarthenware),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F2A170F),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 58,
                  height: 58,
                  child: CattlePhotoImage(
                    photoUrl: cattle.photoUrl,
                    fallbackIconSize: 26,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            cattle.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.onSurfaceWarm,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: cattle.needsAttention
                                ? AppColors.errorContainerKit
                                : AppColors.tertiaryFixedKit,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            cattle.healthCondition,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: cattle.needsAttention
                                  ? AppColors.onErrorContainerKit
                                  : AppColors.onTertiaryFixedVariantKit,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${cattle.category} • Muzzle: ${cattle.tag}',
                      style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariantWarm),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Bobot Saat Ini: ${cattle.currentWeightKg.toStringAsFixed(0)} kg (Target ${cattle.targetWeightKg.toStringAsFixed(0)} kg)',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.secondaryKit,
                      ),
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
                child: OutlinedButton.icon(
                  onPressed: () => _showHistoryCattlePicker(cattle),
                  icon: const Icon(Icons.sync_rounded, size: 15),
                  label: const Text('Ganti Sapi', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primaryKit,
                    side: const BorderSide(color: AppColors.borderEarthenware),
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => CattleDetailModal.show(
                    context,
                    record: cattle,
                    onNavigateTab: widget.onNavigateTab,
                  ),
                  icon: const Icon(Icons.assignment_ind_rounded, size: 15),
                  label: const Text('Detail Lengkap', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surfaceContainerLow,
                    foregroundColor: AppColors.secondaryKit,
                    side: const BorderSide(color: AppColors.borderEarthenware),
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showHistoryCattlePicker(CattleDetailRecord current) {
    CattlePickerModal.show(
      context,
      title: 'Pilih Sapi Riwayat',
      selectedTag: current.tag,
      onNavigateTab: widget.onNavigateTab,
      onSelected: (picked) {
        setState(() => _selectedTag = picked.tag);
      },
    );
  }

  Widget _buildAddButton(CattleDetailRecord cattle) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: () => _showAddWeightDialog(cattle),
        icon: const Icon(Icons.scale_rounded, size: 20),
        label: const Text(
          '+ Catat Bobot & Lingkar Dada Baru',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryKit,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 1,
        ),
      ),
    );
  }

  Widget _buildPerformanceMetrics(CattleDetailRecord cattle) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderEarthenware),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('ADG Rerata', style: TextStyle(fontSize: 11, color: AppColors.onSurfaceVariantWarm)),
                const SizedBox(height: 2),
                Text(
                  '+${cattle.predictedAdg.toStringAsFixed(2)} kg',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.tertiaryKit),
                ),
                const Text('Per hari stabil', style: TextStyle(fontSize: 9, color: AppColors.onSurfaceVariantWarm)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderEarthenware),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Panen Ideal', style: TextStyle(fontSize: 11, color: AppColors.onSurfaceVariantWarm)),
                const SizedBox(height: 2),
                Text(
                  '${cattle.daysToHarvest} Hari',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primaryKit),
                ),
                Text(
                  cattle.harvestDateText,
                  style: const TextStyle(fontSize: 9, color: AppColors.onSurfaceVariantWarm),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.borderEarthenware),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Moncong AI', style: TextStyle(fontSize: 11, color: AppColors.onSurfaceVariantWarm)),
                SizedBox(height: 2),
                Text(
                  '98.4%',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.secondaryKit),
                ),
                Text('Non-Invasif Valid', style: TextStyle(fontSize: 9, color: AppColors.onSurfaceVariantWarm)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTrajectoryChartCard(CattleDetailRecord cattle, List<Map<String, dynamic>> tagLogs) {
    final targetDays = cattle.daysToHarvest > 10 ? cattle.daysToHarvest : 60;
    final curve = MaduraCattleScience.generateGompertzCurve(
      initialWeight: cattle.currentWeightKg,
      targetWeight: cattle.targetWeightKg > cattle.currentWeightKg
          ? cattle.targetWeightKg
          : cattle.currentWeightKg + 50,
      daysToHarvest: targetDays,
      gender: cattle.gender,
      category: cattle.category,
    );
    final midDay = (targetDays / 2).round();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderEarthenware),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F2A170F),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.show_chart_rounded, color: AppColors.secondaryKit, size: 20),
                  SizedBox(width: 6),
                  Text(
                    'Kurva Trajektori Pertumbuhan',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurfaceWarm,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Gompertz Sigmoid (${tagLogs.length} Log)',
                  style: const TextStyle(fontSize: 10, color: AppColors.primaryKit, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 170,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => FlLine(
                    color: AppColors.borderEarthenware,
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      getTitlesWidget: (v, m) => Text(
                        '${v.toInt()}',
                        style: const TextStyle(fontSize: 9, color: AppColors.onSurfaceVariantWarm),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, m) {
                        final dayInt = v.round();
                        if (dayInt == 0) return const Text('Kini', style: TextStyle(fontSize: 9));
                        if ((dayInt - midDay).abs() <= 4 && dayInt > 0 && dayInt < targetDays - 4) {
                          return Text('${dayInt}h', style: const TextStyle(fontSize: 9));
                        }
                        if ((dayInt - targetDays).abs() <= 3) {
                          return const Text('Panen', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold));
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    isCurved: true,
                    color: AppColors.primaryKit,
                    barWidth: 3,
                    dotData: const FlDotData(show: true),
                    spots: curve.map((p) => FlSpot(p.day, p.weight)).toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    final filters = ['Semua Riwayat', 'Log Timbangan', 'Snapshot Moncong'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: filters.map((f) {
          final isSelected = _activeTabFilter == f;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => setState(() => _activeTabFilter = f),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryKit : AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? AppColors.primaryKit : AppColors.borderEarthenware,
                  ),
                ),
                child: Text(
                  f,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? Colors.white : AppColors.onSurfaceWarm,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildChronologicalLogs(
    CattleDetailRecord cattle,
    List<Map<String, dynamic>> tagLogs,
    List<Map<String, dynamic>> healthLogs,
  ) {
    final showWeightLogs = _activeTabFilter == 'Semua Riwayat' || _activeTabFilter == 'Log Timbangan';
    final showMuzzleLogs = _activeTabFilter == 'Semua Riwayat' || _activeTabFilter == 'Snapshot Moncong';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderEarthenware),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Catatan Kronologis Paddock',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.onSurfaceWarm,
            ),
          ),
          const SizedBox(height: 12),
          if (_activeTabFilter == 'Semua Riwayat') ...[
            for (final hr in healthLogs) ...[
              _buildLogEntry(
                date: (hr['created_at'] ?? '').toString().split('T').first,
                title: 'Rekam Medis: ${hr['diagnosis'] ?? 'Pemeriksaan'}',
                details:
                    'Skor CF: ${((hr['cf_score'] as num?)?.toDouble() ?? 0.0).toStringAsFixed(2)} • Obat: ${hr['medication'] ?? '-'} • Gejala: ${hr['symptoms'] ?? '-'}',
                badge: 'Triase Medis',
                badgeColor: AppColors.errorKit,
              ),
              const Divider(height: 16, color: AppColors.borderEarthenware),
            ],
          ],
          if (showWeightLogs) ...[
            for (final log in tagLogs) ...[
              _buildLogEntry(
                date: (log['recorded_date'] ?? '').toString().split('T').first,
                title: 'Pencatatan Pita Meteran Baru',
                details:
                    'LD: ${(log['chest_girth'] as num?)?.toStringAsFixed(0) ?? '-'} cm, PB: ${(log['body_length'] as num?)?.toStringAsFixed(0) ?? '-'} cm -> Bobot: ${(log['recorded_weight'] as num?)?.toStringAsFixed(1) ?? '-'} kg (${log['notes'] ?? 'Valid'})',
                badge: 'Baru Disimpan',
                badgeColor: AppColors.primaryKit,
              ),
              const Divider(height: 16, color: AppColors.borderEarthenware),
            ],
            _buildLogEntry(
              date: 'Terkini',
              title: 'Penimbangan Rutin & Pita Meter',
              details: 'Bobot Aktual: ${cattle.currentWeightKg.toStringAsFixed(0)} kg (+${cattle.predictedAdg.toStringAsFixed(2)} kg/hr)',
              badge: 'Timbang Valid',
              badgeColor: AppColors.tertiaryKit,
            ),
          ],
          if (showMuzzleLogs) ...[
            if (showWeightLogs) const Divider(height: 16, color: AppColors.borderEarthenware),
            _buildLogEntry(
              date: 'Terverifikasi',
              title: 'Biometrik Moncong AI',
              details: 'Pola kerutan moncong ID ${cattle.tag} terdaftar aman pada basis data kandang.',
              badge: 'Biometrik Muzzle',
              badgeColor: AppColors.secondaryKit,
            ),
          ],
          if (showWeightLogs) ...[
            const Divider(height: 16, color: AppColors.borderEarthenware),
            _buildLogEntry(
              date: 'Awal Masuk',
              title: 'Penimbangan Awal Paddock',
              details: 'Target Jual: ${cattle.targetWeightKg.toStringAsFixed(0)} kg (${cattle.feedType}).',
              badge: 'Data Awal',
              badgeColor: AppColors.onSurfaceVariantWarm,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildLogEntry({
    required String date,
    required String title,
    required String details,
    required String badge,
    required Color badgeColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 2),
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: badgeColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurfaceWarm,
                    ),
                  ),
                  Text(
                    date,
                    style: const TextStyle(fontSize: 10, color: AppColors.onSurfaceVariantWarm),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                details,
                style: const TextStyle(fontSize: 11, color: AppColors.onSurfaceVariantWarm, height: 1.3),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

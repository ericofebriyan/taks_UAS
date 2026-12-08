import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../dashboard/presentation/widgets/cattle_detail_modal.dart';
import '../../dashboard/presentation/widgets/cattle_photo_image.dart';
import '../../dashboard/presentation/widgets/cattle_picker_modal.dart';
import '../../dashboard/presentation/widgets/tele_vet_top_header.dart';
import '../../history/presentation/history_weight_log_screen.dart';
import '../../consultation/presentation/widgets/consultation_choice_modal.dart';
import '../../prediction/providers/cattle_provider.dart';

class _ExpertDiagnosisPlan {
  final String ruleCode;
  final String diseaseName;
  final String title;
  final String subtitle;
  final String urgencyLabel;
  final Color urgencyBgColor;
  final Color urgencyTextColor;
  final List<String> firstAidSteps;
  final String medicationTitle;
  final String medicationDesc;
  final String medicationRule;
  final String poskeswanLabel;
  final String forwardChainingRule;

  const _ExpertDiagnosisPlan({
    required this.ruleCode,
    required this.diseaseName,
    required this.title,
    required this.subtitle,
    required this.urgencyLabel,
    required this.urgencyBgColor,
    required this.urgencyTextColor,
    required this.firstAidSteps,
    required this.medicationTitle,
    required this.medicationDesc,
    required this.medicationRule,
    required this.poskeswanLabel,
    required this.forwardChainingRule,
  });
}

class ExpertSystemScreen extends StatefulWidget {
  final String? initialTag;
  final double? initialWeight;
  final double? targetWeight;
  final int? daysToHarvest;
  final Function(int, [String?])? onNavigateTab;

  const ExpertSystemScreen({
    super.key,
    this.initialTag,
    this.initialWeight,
    this.targetWeight,
    this.daysToHarvest,
    this.onNavigateTab,
  });

  @override
  State<ExpertSystemScreen> createState() => _ExpertSystemScreenState();
}

class _ExpertSystemScreenState extends State<ExpertSystemScreen> {
  String _selectedTag = 'MDR-2024-004';
  String? _lastConsumedTriageTag;

  // 8 Gejala Lapangan (Termasuk Prioritas Nasional PMK & Timpani/Bloat)
  bool _symptom1Encer = true;     // Kotoran Encer / Mencret (CF 0.60)
  bool _symptom2Nafsu = true;     // Kurang Mau Makan (CF 0.50)
  bool _symptom3Bulu = true;      // Bulu Kusam & Berdiri (CF 0.40)
  bool _symptom4Mata = false;     // Mata Berair / Belekan (CF 0.35)
  bool _symptom5Napas = false;    // Napas Terengah / Batuk (CF 0.30)
  bool _symptom6Kaki = false;     // Kaki Pincang / Susah Berdiri (CF 0.45)
  bool _symptom7PmkLiur = false;  // Air Liur Berbusa & Lepuh Mulut/Kuku (CF 0.70)
  bool _symptom8Kembung = false;  // Perut Kiri Kembung Keras / Timpani (CF 0.65)

  bool _isSaved = false;
  bool _showExpertDetails = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialTag != null && widget.initialTag!.isNotEmpty) {
      _selectedTag = widget.initialTag!;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncSavedCattleFromProvider();
      _checkPendingTriageTag();
    });
  }

  List<CattleDetailRecord> _allMergedRecords({bool listen = false}) {
    try {
      final prov = Provider.of<CattleProvider>(context, listen: listen);
      return CattleDetailRecord.buildMergedList(prov.cattleList);
    } catch (_) {
      return CattleDetailRecord.buildMergedList(const []);
    }
  }

  CattleDetailRecord get currentCattle {
    final list = _allMergedRecords();
    final norm = _selectedTag.replaceAll('#', '').trim().toUpperCase();
    final found = list.where(
      (c) => c.tag.replaceAll('#', '').trim().toUpperCase().contains(norm),
    );
    if (found.isNotEmpty) return found.first;
    return list.length > 1 ? list[1] : list.first;
  }

  void _selectTagWithPresetSymptoms(String tag, {bool syncConsultContext = true}) {
    final norm = tag.replaceAll('#', '').trim().toUpperCase();
    final records = _allMergedRecords();
    final matchedList = records.where(
      (r) => r.tag.replaceAll('#', '').trim().toUpperCase().contains(norm),
    );
    final chosen = matchedList.isNotEmpty ? matchedList.first : currentCattle;

    String latestSymptomsText = '';
    try {
      final rec = context.read<CattleProvider>().latestHealthRecordForTag(chosen.tag);
      if (rec != null) {
        latestSymptomsText = (rec['symptoms'] ?? '').toString().toLowerCase();
      }
    } catch (_) {}

    setState(() {
      _selectedTag = chosen.tag;
      _isSaved = false;
      if (latestSymptomsText.isNotEmpty) {
        _symptom1Encer = latestSymptomsText.contains('mencret') || latestSymptomsText.contains('feses');
        _symptom2Nafsu = latestSymptomsText.contains('anoreksia') || latestSymptomsText.contains('nafsu');
        _symptom3Bulu = latestSymptomsText.contains('bulu');
        _symptom4Mata = latestSymptomsText.contains('belekan') || latestSymptomsText.contains('epifora');
        _symptom5Napas = latestSymptomsText.contains('dispnea') || latestSymptomsText.contains('batuk');
        _symptom6Kaki = latestSymptomsText.contains('pincang') || latestSymptomsText.contains('kuku');
        _symptom7PmkLiur = latestSymptomsText.contains('hipersalivasi') || latestSymptomsText.contains('pmk');
        _symptom8Kembung = latestSymptomsText.contains('kembung') || latestSymptomsText.contains('timpani');
      } else if (chosen.name.toLowerCase().contains('melati')) {
        _symptom1Encer = true;
        _symptom2Nafsu = true;
        _symptom3Bulu = true;
        _symptom4Mata = false;
        _symptom5Napas = false;
        _symptom6Kaki = false;
        _symptom7PmkLiur = false;
        _symptom8Kembung = false;
      } else {
        _symptom1Encer = false;
        _symptom2Nafsu = chosen.needsAttention;
        _symptom3Bulu = false;
        _symptom4Mata = false;
        _symptom5Napas = false;
        _symptom6Kaki = false;
        _symptom7PmkLiur = false;
        _symptom8Kembung = false;
      }
    });

    if (syncConsultContext) {
      try {
        context.read<CattleProvider>().setConsultationContext(
              name: chosen.name,
              tag: chosen.tag,
              topic: '${_activePlan.diseaseName} (CF: ${_calculatedCF.toStringAsFixed(2)})',
            );
      } catch (_) {}
    }
  }

  void _checkPendingTriageTag() {
    try {
      final prov = context.read<CattleProvider>();
      final pending = prov.consumePendingTriageTag();
      if (pending != null && pending.isNotEmpty && pending != _lastConsumedTriageTag) {
        _lastConsumedTriageTag = pending;
        _selectTagWithPresetSymptoms(pending);
      }
    } catch (_) {}
  }

  Future<void> _syncSavedCattleFromProvider() async {
    try {
      final prov = context.read<CattleProvider>();
      await prov.loadCattleList();
      await prov.loadHealthRecords();
    } catch (_) {}
  }

  List<Map<String, dynamic>> get _activeSymptoms {
    final items = <Map<String, dynamic>>[];
    if (_symptom7PmkLiur) items.add({'label': 'Hipersalivasi / Lepuh Mulut-Kuku', 'cf': 0.70});
    if (_symptom8Kembung) items.add({'label': 'Perut Kiri Kembung (Timpani)', 'cf': 0.65});
    if (_symptom1Encer) items.add({'label': 'Feses Cair / Mencret', 'cf': 0.60});
    if (_symptom2Nafsu) items.add({'label': 'Anoreksia / Nafsu Turun', 'cf': 0.50});
    if (_symptom6Kaki) items.add({'label': 'Luka Celah Kuku / Pincang', 'cf': 0.45});
    if (_symptom3Bulu) items.add({'label': 'Bulu Kusam & Kasar', 'cf': 0.40});
    if (_symptom4Mata) items.add({'label': 'Epifora / Belekan Putih', 'cf': 0.35});
    if (_symptom5Napas) items.add({'label': 'Dispnea / Batuk Kasar', 'cf': 0.30});
    return items;
  }

  /// Hitung Certainty Factor (CF) dengan rumus kombinasi:
  /// CF_comb = CF_old + CF_new * (1 - CF_old)
  double get _calculatedCF {
    final items = _activeSymptoms;
    if (items.isEmpty) return 0.0;
    double cfCombined = (items[0]['cf'] as num).toDouble();
    for (int i = 1; i < items.length; i++) {
      final weight = (items[i]['cf'] as num).toDouble();
      cfCombined = cfCombined + (weight * (1.0 - cfCombined));
    }
    return (cfCombined * 100).round() / 100;
  }

  String _buildCfDerivationText() {
    final items = _activeSymptoms;
    if (items.isEmpty) {
      return 'Belum ada gejala dipilih. Centang minimal 1 gejala klinis di atas.';
    }
    final premise = items
        .map((e) => '[${e['label']} (${(e['cf'] as double).toStringAsFixed(2)})]')
        .join(' AND ');

    final sb = StringBuffer('IF $premise\nTHEN ${_activePlan.diseaseName}\n\nRumus Kombinasi:\n');
    double current = (items[0]['cf'] as num).toDouble();
    if (items.length == 1) {
      sb.write('CF_final = ${current.toStringAsFixed(2)} (${(current * 100).round()}% Match Rule Base)');
    } else {
      for (int i = 1; i < items.length; i++) {
        final w = (items[i]['cf'] as num).toDouble();
        final next = current + (w * (1.0 - current));
        final label = i == items.length - 1 ? 'CF_final' : 'CF1..${i + 1}';
        sb.writeln(
          '$label = ${current.toStringAsFixed(2)} + ${w.toStringAsFixed(2)} * (1 - ${current.toStringAsFixed(2)}) = ${next.toStringAsFixed(2)}',
        );
        current = next;
      }
      sb.write('Skor Akhir: ${(_calculatedCF * 100).toInt()}% Kecocokan Rule Base');
    }
    return sb.toString().trim();
  }

  _ExpertDiagnosisPlan get _activePlan {
    final cfText = _calculatedCF.toStringAsFixed(2);
    if (_symptom7PmkLiur) {
      return _ExpertDiagnosisPlan(
        ruleCode: 'Rule R-001 (Kedaruratan Menular)',
        diseaseName: 'Suspek PMK (Penyakit Mulut dan Kuku)',
        title: 'DARURAT: Suspek PMK (Penyakit Mulut & Kuku)',
        subtitle: 'Penyakit virus sangat menular; wajib isolasi kandang & lapor Mantri Poskeswan segera',
        urgencyLabel: 'SIAGA DARURAT',
        urgencyBgColor: AppColors.errorContainerKit,
        urgencyTextColor: AppColors.onErrorContainerKit,
        firstAidSteps: const [
          'Pisahkan sapi ke kandang karantina tersendiri jauh dari sapi sehat dan batasi orang keluar-masuk kandang.',
          'Semprot mulut & kuku memakai antiseptik ringan (larutan asam sitrat 0.2% atau PK/permanganas kalikus encer) untuk mencegah infeksi bakteri sekunder.',
          'Berikan pakan lunak (bubur dedak/bekatul hangat, ampas tahu halus, atau hijauan muda cincang) agar sapi tetap bisa menelan.',
        ],
        medicationTitle: 'Analgesik Antipiretik + Vitamin ADE & B-Kompleks',
        medicationDesc: 'Suntikan suportif & salep/antiseptik lesi oleh drh. / Mantri Poskeswan (dilarang menyembelih darurat tanpa izin)',
        medicationRule: 'Wajib penanganan langsung drh. Poskeswan Sumenep untuk pemberian injeksi antipiretik, antibiotik profilaksis sekunder, serta pelaporan iSIKHNAS.',
        poskeswanLabel: 'Lapor Poskeswan Segera',
        forwardChainingRule: 'Rule R-001: Suspek PMK (CF = $cfText)',
      );
    } else if (_symptom8Kembung) {
      return _ExpertDiagnosisPlan(
        ruleCode: 'Rule R-014 (Akut Pencernaan)',
        diseaseName: 'Timpani / Bloat (Kembung Perut Kiri)',
        title: 'WASPADA AKUT: Timpani / Bloat (Kembung Rumen)',
        subtitle: 'Penumpukan gas berlebih pada lambung kiri; berisiko menekan diafragma bila terlambat ditangani',
        urgencyLabel: 'TANGANI SEGERA (< 2 JAM)',
        urgencyBgColor: AppColors.kuningKunyitLight,
        urgencyTextColor: AppColors.onSurfaceWarm,
        firstAidSteps: const [
          'Posisikan kaki depan sapi lebih tinggi dari kaki belakang agar tekanan gas rumen menjauh dari jantung & paru-paru.',
          'Minumkan segera obat anti-kembung (Tympanol/dimetikone) atau pertolongan darurat minyak goreng bersih + air hangat 250 ml secara perlahan.',
          'Ikat kayu melintang di mulut (seperti kendali) untuk merangsang keluarnya air liur dan sendawa gas.',
        ],
        medicationTitle: 'Tympanol / Antibloat 100 ml + Simethicone Oral',
        medicationDesc: 'Pecah gelembung busa rumen & memperlancar pengeluaran gas lambung',
        medicationRule: 'Aturan Pakai: Campurkan 100 ml Antibloat dengan 500 ml air hangat, cekokkan perlahan melalui sisi mulut. Jika perut makin keras dan napas sesak, hubungi Mantri segera untuk trokarisasi.',
        poskeswanLabel: 'Tersedia di Kios Ternak',
        forwardChainingRule: 'Rule R-014: Timpani / Bloat (CF = $cfText)',
      );
    } else if (_symptom6Kaki) {
      return _ExpertDiagnosisPlan(
        ruleCode: 'Rule R-028 (Lokal Ekstremitas)',
        diseaseName: 'Infeksi Foot Rot (Kuku Busuk)',
        title: 'Kemungkinan: Infeksi Foot Rot (Kuku Busuk)',
        subtitle: 'Luka celah kuku atau radang bakteri kuku akibat lantai kandang lembap/kotor',
        urgencyLabel: 'PERLU PERAWATAN KUKU',
        urgencyBgColor: AppColors.kuningKunyitLight,
        urgencyTextColor: AppColors.onSurfaceWarm,
        firstAidSteps: const [
          'Cuci bersih sela-sela kuku yang pincang memakai air hangat mengalir dan sikat lembut hingga kotoran dan nanah hilang.',
          'Rendam atau kompres kuku memakai larutan CuSO4 5% atau formalin encer/povidone iodine selama 5–10 menit.',
          'Keringkan lantai kandang dengan serbuk gergaji/sekam kering agar kuku tidak terendam lumpur kotor.',
        ],
        medicationTitle: 'Antibiotik Topikal Semprot (Oxytetracycline Spray)',
        medicationDesc: 'Antiseptik luka celah kuku & penyembuhan infeksi bakteri Fusobacterium',
        medicationRule: 'Aturan Pakai: Semprotkan merata pada celah kuku 2x sehari setelah dibersihkan. Konsultasikan ke Mantri bila kuku bengkak panas disertai demam tinggi.',
        poskeswanLabel: 'Tersedia di Poskeswan',
        forwardChainingRule: 'Rule R-028: Foot Rot (CF = $cfText)',
      );
    } else if (_symptom5Napas) {
      return _ExpertDiagnosisPlan(
        ruleCode: 'Rule R-035 (Saluran Napas)',
        diseaseName: 'Bovine Respiratory Disease (BRD)',
        title: 'Kemungkinan: Bovine Respiratory Disease (BRD)',
        subtitle: 'Infeksi saluran pernapasan atas akibat perubahan cuaca dingin, angin malam, atau stres angkut',
        urgencyLabel: 'PANTAU SUHU & NAPAS',
        urgencyBgColor: AppColors.secondaryContainerKit,
        urgencyTextColor: AppColors.onSecondaryContainerKit,
        firstAidSteps: const [
          'Pasang terpal/penghalang angin di sisi kandang yang terbuka agar sapi tidak terkena angin malam langsung.',
          'Sediakan air minum bersih hangat campur gula merah/elektrolit dan hindari memberi pakan berdebu kering.',
          'Pantau frekuensi napas & suhu rektal; pisahkan dari kelompok bila keluar leleran hidung kental.',
        ],
        medicationTitle: 'Vitamin C + Elektrolit & Terapi Injeksi Mantri',
        medicationDesc: 'Peningkat daya tahan saluran pernapasan (injeksi antibiotik spektrum luas hanya oleh petugas berwenang)',
        medicationRule: 'Aturan Pakai: Berikan suplemen elektrolit 20 gr/10 L air minum dan jadwalkan pemeriksaan auskultasi paru oleh Mantri Vet.',
        poskeswanLabel: 'Konsultasi Resep Mantri',
        forwardChainingRule: 'Rule R-035: BRD (CF = $cfText)',
      );
    } else if (_symptom4Mata) {
      return _ExpertDiagnosisPlan(
        ruleCode: 'Rule R-039 (Mata / Kornea)',
        diseaseName: 'Infectious Bovine Keratoconjunctivitis (Pinkeye)',
        title: 'Kemungkinan: Keratoconjunctivitis (Pinkeye)',
        subtitle: 'Iritasi atau infeksi bakteri kornea mata akibat debu pakan dan lalat kandang',
        urgencyLabel: 'RAWAT LOKAL MATA',
        urgencyBgColor: AppColors.secondaryContainerKit,
        urgencyTextColor: AppColors.onSecondaryContainerKit,
        firstAidSteps: const [
          'Bilas lembut area kelopak mata memakai cairan NaCl 0.9% (infus steril) menggunakan kasa bersih; hindari menggosok kornea.',
          'Tempatkan sapi di sudut kandang yang teduh terlindung dari terik matahari langsung dan kendalikan populasi lalat.',
          'Gunakan salep mata khusus hewan secara rutin pagi dan sore untuk mencegah kekeruhan permanen.',
        ],
        medicationTitle: 'Salep Mata Oxytetracycline 1% Veteriner',
        medicationDesc: 'Antibiotik topikal mata sapi untuk meredakan infeksi Moraxella bovis',
        medicationRule: 'Aturan Pakai: Oleskan tipis di kantung kelopak mata bawah 2 kali sehari selama 5 hari berturut-turut dengan tangan bersih.',
        poskeswanLabel: 'Tersedia di Apotek Hewan',
        forwardChainingRule: 'Rule R-039: Pinkeye (CF = $cfText)',
      );
    } else if (_symptom1Encer && _symptom2Nafsu) {
      return _ExpertDiagnosisPlan(
        ruleCode: 'Rule R-042 (Parasit Pencernaan)',
        diseaseName: 'Helmintiasis (Cacingan Sapi Madura)',
        title: 'Kemungkinan Besar: Sapi Cacingan (Helmintiasis)',
        subtitle: 'Penyakit cacing perut yang menyerap sari makanan sapi & menurunkan bobot harian (ADG)',
        urgencyLabel: 'OBATI & SANITASI KANDANG',
        urgencyBgColor: AppColors.tertiaryFixedKit,
        urgencyTextColor: AppColors.onTertiaryFixedVariantKit,
        firstAidSteps: const [
          'Beri obat cacing bolus (Albendazole bolus atau tablet khusus sapi) pada pagi hari saat perut belum kenyang.',
          'Campur jamu tradisional desa: parutan temu lawak, kunyit, dan sedikit gula merah rebus untuk mengembalikan nafsu makan sapi.',
          'Bersihkan kotoran basah dari lantai kandang dan jemur karpet/alas agar telur cacing mati terkena sinar matahari.',
        ],
        medicationTitle: 'Albendazole 1500mg',
        medicationDesc: 'Obat cacing bolus kunyah spektrum luas khusus sapi Madura',
        medicationRule: 'Aturan Pakai: 1 butir per 250–300 kg bobot badan diminumkan langsung ke mulut sapi pada pagi hari, ulangi 21 hari kemudian.',
        poskeswanLabel: 'Tersedia di Poskeswan',
        forwardChainingRule: 'Rule R-042: Helmintiasis (CF = $cfText)',
      );
    }

    return _ExpertDiagnosisPlan(
      ruleCode: 'Rule R-050 (Observasi Ringan)',
      diseaseName: 'Gangguan Pencernaan / Stres Nutrisi Ringan',
      title: 'Gejala Ringan: Pemantauan Nafsu Makan',
      subtitle: 'Belum mengarah ke penyakit berat; fokus pada kebersihan air minum & kualitas hijauan',
      urgencyLabel: 'OBSERVASI KANDANG',
      urgencyBgColor: AppColors.surfaceContainerHighest,
      urgencyTextColor: AppColors.onSurfaceWarm,
      firstAidSteps: const [
        'Pastikan bak air minum bersih tidak berlumut dan tambahkan sedikit garam krosok + mineral blok di dekat palung.',
        'Periksa kualitas hijauan (pastikan tidak berjamur, terlalu tua, atau tercampur gulma keras).',
        'Pantau konsistensi feses dan nafsu makan selama 24 jam ke depan; catat perubahan di Tab Riwayat Bobot.',
      ],
      medicationTitle: 'Probiotik Rumen + Vitamin B-Kompleks Oral',
      medicationDesc: 'Suplemen pendukung mikroba lambung dan pemulih selera makan',
      medicationRule: 'Aturan Pakai: Campurkan 1 sendok makan premix mineral/probiotik ke dalam komboran bekatul atau ampas tahu pagi & sore.',
      poskeswanLabel: 'Tersedia di Kios Ternak',
      forwardChainingRule: 'Rule R-050: Observasi Ringan (CF = $cfText)',
    );
  }

  String get _diagnosisTitle => _activePlan.title;

  String get _cfLabel {
    final cf = _calculatedCF;
    final percent = (cf * 100).toInt();
    if (cf >= 0.85) return 'Sangat Cocok ($percent% • CF ${cf.toStringAsFixed(2)})';
    if (cf >= 0.70) return 'Cocok ($percent% • CF ${cf.toStringAsFixed(2)})';
    if (cf >= 0.50) return 'Kemungkinan Besar ($percent%)';
    if (cf > 0.0) return 'Kemungkinan Sedang ($percent%)';
    return 'Belum Ada Gejala Dipilih';
  }

  void _showCattlePicker() {
    CattlePickerModal.show(
      context,
      title: 'Pilih Sapi yang Diperiksa',
      selectedTag: currentCattle.tag,
      onNavigateTab: widget.onNavigateTab,
      onSelected: (c) => _selectTagWithPresetSymptoms(c.tag),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<CattleProvider>();
    final pendingTriage = prov.pendingTriageTag;
    if (pendingTriage != null && pendingTriage.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _checkPendingTriageTag();
      });
    }
    final c = currentCattle;
    final latestHealth = prov.latestHealthRecordForTag(c.tag);

    return Scaffold(
      backgroundColor: AppColors.surfaceWarm,
      body: SafeArea(
        child: Column(
          children: [
            TeleVetTopHeader(onNavigateTab: widget.onNavigateTab),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBannerHeader(),
                    const SizedBox(height: 14),
                    _buildKartuPilihanSapi(c, latestHealth),
                    const SizedBox(height: 14),
                    _buildKotakPilihanGejala(),
                    const SizedBox(height: 14),
                    _buildHasilPemeriksaanCepat(c),
                    const SizedBox(height: 14),
                    _buildBantuanDaruratMantri(),
                    const SizedBox(height: 14),
                    _buildExpertRuleAccordion(),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================================
  // WIDGET BUILDERS
  // ============================================================================

  Widget _buildBannerHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderEarthenware),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primaryKit,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.health_and_safety_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cek Sakit & Obat Sapi',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryKit,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Pilih apa saja tanda-tanda sakit yang terlihat pada sapi hari ini',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.onSurfaceVariantWarm,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKartuPilihanSapi(CattleDetailRecord c, Map<String, dynamic>? latestHealth) {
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
                  width: 56,
                  height: 56,
                  child: CattlePhotoImage(
                    photoUrl: c.photoUrl,
                    fallbackIconSize: 26,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primaryFixedKit,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.sell_rounded, size: 12, color: AppColors.primaryKit),
                          const SizedBox(width: 4),
                          Text(
                            c.tag,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryKit,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      c.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurfaceWarm,
                      ),
                    ),
                    Text(
                      '${c.category} • BB ${c.currentWeightKg.toStringAsFixed(0)} kg • ${c.healthCondition}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.onSurfaceVariantWarm,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: _showCattlePicker,
                icon: const Icon(Icons.sync_rounded, size: 16),
                label: const Text('Ganti', style: TextStyle(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.surfaceContainer,
                  foregroundColor: AppColors.primaryKit,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
          if (latestHealth != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.borderEarthenware),
              ),
              child: Text(
                'Rekam Medis Terakhir (${(latestHealth['created_at'] ?? '').toString().split('T').first}): ${latestHealth['diagnosis']} • Obat: ${latestHealth['medication']}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondaryKit,
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => CattleDetailModal.show(
                    context,
                    record: c,
                    onNavigateTab: widget.onNavigateTab,
                  ),
                  icon: const Icon(Icons.assignment_ind_rounded, size: 15),
                  label: const Text(
                    'Data Lengkap & Prediksi',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surfaceContainerLow,
                    foregroundColor: AppColors.primaryKit,
                    side: const BorderSide(color: AppColors.borderEarthenware),
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HistoryWeightLogScreen(
                        initialTag: c.tag,
                        onNavigateTab: widget.onNavigateTab,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.scale_rounded, size: 15),
                label: const Text(
                  'Riwayat',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.secondaryKit,
                  side: const BorderSide(color: AppColors.borderEarthenware),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKotakPilihanGejala() {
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
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.checklist_rounded, color: AppColors.primaryKit, size: 22),
                  SizedBox(width: 6),
                  Text(
                    'Tanda Sakit yang Kelihatan',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurfaceWarm,
                    ),
                  ),
                ],
              ),
              Text(
                'Centang yang cocok',
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.onSurfaceVariantWarm,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 8 Gejala Lapangan Cards (Termasuk Prioritas PMK & Timpani/Bloat)
          _buildGejalaItem(
            title: 'Kotoran / Tahi Encer atau Mencret',
            subtitle: 'Lantai basah, berbau lebih tajam dari biasanya (Bobot CF 0.60)',
            icon: Icons.warning_amber_rounded,
            value: _symptom1Encer,
            onChanged: (val) => setState(() {
              _symptom1Encer = val ?? false;
              _isSaved = false;
            }),
          ),
          const SizedBox(height: 8),
          _buildGejalaItem(
            title: 'Kurang Mau Makan / Pakan Tidak Habis',
            subtitle: 'Rumput segar dan ampas tahu ditinggalkan (Bobot CF 0.50)',
            icon: Icons.restaurant_rounded,
            value: _symptom2Nafsu,
            onChanged: (val) => setState(() {
              _symptom2Nafsu = val ?? false;
              _isSaved = false;
            }),
          ),
          const SizedBox(height: 8),
          _buildGejalaItem(
            title: 'Bulu Terlihat Kusam dan Berdiri',
            subtitle: 'Badan tampak kurus, bulu punggung njegrak (Bobot CF 0.40)',
            icon: Icons.pets_rounded,
            value: _symptom3Bulu,
            onChanged: (val) => setState(() {
              _symptom3Bulu = val ?? false;
              _isSaved = false;
            }),
          ),
          const SizedBox(height: 8),
          _buildGejalaItem(
            title: 'Mata Berair atau Belekan Putih',
            subtitle: 'Sering berkedip atau kelopak bengkak kemerahan (Bobot CF 0.35)',
            icon: Icons.visibility_rounded,
            value: _symptom4Mata,
            onChanged: (val) => setState(() {
              _symptom4Mata = val ?? false;
              _isSaved = false;
            }),
          ),
          const SizedBox(height: 8),
          _buildGejalaItem(
            title: 'Napas Terengah-engah / Batuk Kasar',
            subtitle: 'Dada kembang kempis cepat saat istirahat (Bobot CF 0.30)',
            icon: Icons.air_rounded,
            value: _symptom5Napas,
            onChanged: (val) => setState(() {
              _symptom5Napas = val ?? false;
              _isSaved = false;
            }),
          ),
          const SizedBox(height: 8),
          _buildGejalaItem(
            title: 'Kaki Pincang / Susah Berdiri',
            subtitle: 'Ada luka celah kuku atau kuku panas bergetar (Bobot CF 0.45)',
            icon: Icons.accessible_forward_rounded,
            value: _symptom6Kaki,
            onChanged: (val) => setState(() {
              _symptom6Kaki = val ?? false;
              _isSaved = false;
            }),
          ),
          const SizedBox(height: 8),
          _buildGejalaItem(
            title: 'Air Liur Berbusa & Lepuh Mulut/Kuku (PMK)',
            subtitle: 'Liur menggantung, sariawan gusi/lidah, atau pincang mendadak (CF 0.70)',
            icon: Icons.coronavirus_rounded,
            value: _symptom7PmkLiur,
            onChanged: (val) => setState(() {
              _symptom7PmkLiur = val ?? false;
              _isSaved = false;
            }),
          ),
          const SizedBox(height: 8),
          _buildGejalaItem(
            title: 'Perut Kiri Kembung Keras / Memukul Seperti Bedug',
            subtitle: 'Lambung sisi kiri membesar menegang & sapi gelisah (Timpani/Bloat, CF 0.65)',
            icon: Icons.bubble_chart_rounded,
            value: _symptom8Kembung,
            onChanged: (val) => setState(() {
              _symptom8Kembung = val ?? false;
              _isSaved = false;
            }),
          ),
          const SizedBox(height: 14),

          // Tombol Hitung Pemeriksaan
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Pemeriksaan Gejala Diperbarui: $_diagnosisTitle',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    backgroundColor: AppColors.primaryKit,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              icon: const Icon(Icons.troubleshoot_rounded, size: 22),
              label: const Text(
                'LIHAT KEMUNGKINAN SAKIT & OBATNYA',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryKit,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGejalaItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: value ? AppColors.surfaceContainerHigh : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: value ? AppColors.secondaryKit : AppColors.borderEarthenware,
            width: value ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Checkbox(
              value: value,
              onChanged: onChanged,
              activeColor: AppColors.primaryKit,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurfaceWarm,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.onSurfaceVariantWarm,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              icon,
              color: value ? AppColors.secondaryKit : AppColors.outlineVariantKit,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHasilPemeriksaanCepat(CattleDetailRecord c) {
    final plan = _activePlan;
    final selectedSymptoms = _activeSymptoms
        .map((e) => e['label'] as String)
        .toList();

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
          // Peringatan Status Dinamis (PMK / Bloat / Foot Rot / BRD / Pinkeye / Helmintiasis / Observasi)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: plan.urgencyBgColor.withOpacity(0.35),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: plan.urgencyBgColor),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: plan.urgencyBgColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _symptom7PmkLiur
                        ? Icons.warning_rounded
                        : Icons.health_and_safety_rounded,
                    color: plan.urgencyTextColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: plan.urgencyBgColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '${plan.urgencyLabel} • ${plan.ruleCode}',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: plan.urgencyTextColor,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        plan.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryKit,
                        ),
                      ),
                      Text(
                        plan.subtitle,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.onSurfaceVariantWarm,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Tingkat Kepastian
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.verified_rounded, color: AppColors.tertiaryKit, size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Tingkat Kecocokan',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurfaceWarm,
                      ),
                    ),
                  ],
                ),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.tertiaryFixedKit,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppColors.tertiaryKit,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            _cfLabel,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.onTertiaryFixedVariantKit,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Pertolongan Pertama di Kandang (3 Langkah Dinamis)
          const Row(
            children: [
              Icon(Icons.medical_services_rounded, color: AppColors.primaryKit, size: 20),
              SizedBox(width: 6),
              Text(
                'Pertolongan Pertama di Kandang',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onSurfaceWarm,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _buildStepItem(step: '1', text: plan.firstAidSteps[0]),
          const SizedBox(height: 6),
          _buildStepItem(step: '2', text: plan.firstAidSteps[1]),
          const SizedBox(height: 6),
          _buildStepItem(step: '3', text: plan.firstAidSteps[2]),
          const SizedBox(height: 14),

          // Obat Saran Mantri (Dinamis)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.medication_rounded, color: AppColors.secondaryKit, size: 20),
                        SizedBox(width: 6),
                        Text(
                          'Obat yang Disarankan Mantri',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.secondaryKit,
                          ),
                        ),
                      ],
                    ),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          plan.poskeswanLabel,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.onSurfaceVariantWarm,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderEarthenware),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              plan.medicationTitle,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.onSurfaceWarm,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              plan.medicationDesc,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.onSurfaceVariantWarm,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.medication_liquid_rounded, color: AppColors.primaryKit, size: 28),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline_rounded, color: AppColors.primaryKit, size: 16),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          plan.medicationRule,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.onSurfaceWarm,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Tombol Konsultasi & Simpan
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () {
                ConsultationChoiceModal.show(
                  context,
                  cattleName: c.name,
                  cattleTag: c.tag,
                  symptomsOrTopic:
                      '${plan.diseaseName} (CF: ${_calculatedCF.toStringAsFixed(2)}) • ${selectedSymptoms.isEmpty ? "Pemeriksaan rutin" : selectedSymptoms.take(2).join(", ")}',
                  onNavigateTab: widget.onNavigateTab,
                );
              },
              icon: const Icon(Icons.chat_rounded, size: 22),
              label: const Text(
                'KONSULTASI GRATIS KE DOKTER HEWAN',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.tertiaryKit,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 2,
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final prov = context.read<CattleProvider>();
                try {
                  await prov.saveHealthRecord(
                    cattleTag: c.tag,
                    cattleName: c.name,
                    diagnosis: plan.diseaseName,
                    cfScore: _calculatedCF,
                    symptoms: selectedSymptoms,
                    medication: plan.medicationTitle,
                  );
                } catch (_) {}
                if (!mounted) return;
                setState(() => _isSaved = true);
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      'Catatan medis ${c.name} (${plan.diseaseName}) berhasil disimpan & disinkronkan ke Kandang!',
                    ),
                    backgroundColor: AppColors.primaryKit,
                  ),
                );
              },
              icon: Icon(
                _isSaved ? Icons.check_circle_rounded : Icons.bookmark_add_rounded,
                size: 20,
              ),
              label: Text(
                _isSaved ? 'Catatan Sakit Tersimpan!' : 'Simpan Catatan Sakit ${c.name}',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.surfaceContainer,
                foregroundColor: AppColors.primaryKit,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepItem({required String step, required String text}) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(
              color: AppColors.primaryKit,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                step,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.onSurfaceWarm,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBantuanDaruratMantri() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderEarthenware),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.errorKit,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.phone_in_talk_rounded, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mantri Desa Siaga',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurfaceWarm,
                  ),
                ),
                Text(
                  'drh. Ruslan (0812-3456-7890)',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.onSurfaceVariantWarm,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: () {
              ConsultationChoiceModal.show(
                context,
                cattleName: currentCattle.name,
                cattleTag: currentCattle.tag,
                symptomsOrTopic: 'Darurat Mantri: Pemeriksaan Lapangan Penyakit Sapi',
                onNavigateTab: widget.onNavigateTab,
              );
            },
            icon: const Icon(Icons.call_rounded, size: 16),
            label: const Text('Panggil', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorKit,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpertRuleAccordion() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderEarthenware),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: _showExpertDetails,
          onExpansionChanged: (val) => setState(() => _showExpertDetails = val),
          leading: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.schema_rounded, color: AppColors.primaryKit, size: 20),
          ),
          title: const Text(
            'Detail Basis Aturan & Certainty Factor',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.onSurfaceWarm,
            ),
          ),
          subtitle: Text(
            _activePlan.forwardChainingRule,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.onSurfaceVariantWarm,
            ),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(color: AppColors.borderEarthenware),
                  const SizedBox(height: 6),
                  const Text(
                    'Forward Chaining Inferences (Dinamis):',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.onSurfaceWarm),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _buildCfDerivationText(),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: AppColors.primaryKit,
                        height: 1.4,
                      ),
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
}

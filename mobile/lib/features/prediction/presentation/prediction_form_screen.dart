import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/madura_cattle_science.dart';
import '../models/cattle_model.dart';
import '../models/prediction_result_model.dart';
import '../providers/cattle_provider.dart';
import '../../dashboard/presentation/widgets/cattle_detail_modal.dart';
import '../../dashboard/presentation/widgets/cattle_photo_image.dart';
import '../../dashboard/presentation/widgets/cattle_picker_modal.dart';
import '../../dashboard/presentation/widgets/tele_vet_top_header.dart';
import '../../history/presentation/history_weight_log_screen.dart';
import '../../consultation/presentation/widgets/consultation_choice_modal.dart';
import 'widgets/cattle_position_guide_modal.dart';

class PredictionFormScreen extends StatefulWidget {
  final String? prefilledTag;
  final Function(int, [String?])? onNavigateTab;

  const PredictionFormScreen({
    super.key,
    this.prefilledTag,
    this.onNavigateTab,
  });

  @override
  State<PredictionFormScreen> createState() => _PredictionFormScreenState();
}

class _PredictionFormScreenState extends State<PredictionFormScreen> {
  final ScrollController _scrollController = ScrollController();

  // Mode: 0 = Input Sapi Baru (Form Bersih), 1 = Pilih Sapi dari Kandang
  int _activeInputMode = 0;

  // ==========================================
  // FORM CONTROLLERS (Mulai dari Kosong)
  // ==========================================
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _tagController = TextEditingController();
  final TextEditingController _ageMonthsController = TextEditingController();
  final TextEditingController _chestGirthController = TextEditingController();
  final TextEditingController _bodyLengthController = TextEditingController();
  final TextEditingController _currentWeightController = TextEditingController();
  final TextEditingController _targetWeightController = TextEditingController();
  final TextEditingController _dailyFeedAmountController = TextEditingController();

  // Variabel Kategori & Manajemen Pakan (Fitur Kunci ML)
  String _selectedCategory = 'Sapi Karapan';
  String _selectedGender = 'Jantan';
  String _selectedFeedType = 'Konsentrat + Hijauan (Rumput Gajah)';
  int _selectedFeedFrequency = 2;
  String _selectedHealth = 'Sehat & Aktif';
  String _selectedVaccination = 'Sudah Vaksin Lengkap (PMK + Antraks)';
  String? _selectedPhotoUrl;

  bool _feedConcentrate = true;
  bool _feedMolasses = true;
  bool _isPredicting = false;
  bool _hasCalculated = false;
  bool _showMlDetails = false;
  bool _isFromBackendApi = false;
  bool _isSaved = false;
  String? _lastConsumedPrefillTag;

  // Hasil Kalibrasi Morfometrik, SNI 7651-2:2020 & Ekonomi FCR/IOFC
  MaduraWeightEstimate? _lastWeightEstimate;
  SniGradeResult? _lastSniGrade;
  EconomicProjection? _lastEconomics;

  // Output Prediksi
  int _daysToHarvest = 48;
  String _harvestDate = '18 Mei 2025';
  double _predictedAdg = 0.82;
  double _estimatedWeight = 450.0;
  double _confidenceScore = 94.0;
  String _modelAlgorithm = 'Weighted Ensemble (XGBoost + LightGBM + Random Forest)';
  String _veterinaryRecommendation = '';
  List<GrowthPoint> _growthCurve = [];

  @override
  void initState() {
    super.initState();
    // Default form bersih & kosong untuk input sapi baru (sesuai permintaan user)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSavedCattleFromSqlite();
      _checkPendingPrefill();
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

  void _checkPendingPrefill() {
    try {
      final prov = context.read<CattleProvider>();
      final pending = prov.consumePrefillPredictionTag();
      if (pending != null && pending.isNotEmpty) {
        _lastConsumedPrefillTag = pending;
        _applyPrefilledTag(pending);
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _nameController.dispose();
    _tagController.dispose();
    _ageMonthsController.dispose();
    _chestGirthController.dispose();
    _bodyLengthController.dispose();
    _currentWeightController.dispose();
    _targetWeightController.dispose();
    _dailyFeedAmountController.dispose();
    super.dispose();
  }

  void _applyPrefilledTag(String tag) {
    final query = tag.toUpperCase().replaceAll('#', '').trim();
    final all = _allMergedRecords();
    final idx = all.indexWhere(
      (c) => c.tag.toUpperCase().replaceAll('#', '').trim().contains(query),
    );
    if (idx != -1) {
      _fillFromExistingRecord(all[idx]);
      setState(() {
        _activeInputMode = 1;
      });
    }
  }

  Future<void> _loadSavedCattleFromSqlite() async {
    try {
      final prov = context.read<CattleProvider>();
      await prov.loadCattleList();
      if (!mounted) return;
      if (_lastConsumedPrefillTag != null) {
        _applyPrefilledTag(_lastConsumedPrefillTag!);
      }
    } catch (_) {}
  }

  void _clearForm() {
    setState(() {
      _nameController.clear();
      _tagController.clear();
      _ageMonthsController.clear();
      _chestGirthController.clear();
      _bodyLengthController.clear();
      _currentWeightController.clear();
      _targetWeightController.clear();
      _dailyFeedAmountController.clear();
      _selectedCategory = 'Sapi Karapan';
      _selectedGender = 'Jantan';
      _selectedFeedType = 'Konsentrat + Hijauan (Rumput Gajah)';
      _selectedFeedFrequency = 2;
      _selectedHealth = 'Sehat & Aktif';
      _selectedVaccination = 'Sudah Vaksin Lengkap (PMK + Antraks)';
      _selectedPhotoUrl = null;
      _feedConcentrate = true;
      _feedMolasses = true;
      _hasCalculated = false;
      _isSaved = false;
      _lastWeightEstimate = null;
      _lastSniGrade = null;
      _lastEconomics = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Formulir telah dikosongkan. Siap untuk input sapi baru!'),
        backgroundColor: AppColors.secondaryKit,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _fillFromExistingRecord(CattleDetailRecord c) {
    setState(() {
      _nameController.text = c.name;
      _tagController.text = c.tag;
      _ageMonthsController.text = c.ageMonths > 0 ? c.ageMonths.toString() : '20';
      _chestGirthController.text = c.chestGirthCm.toStringAsFixed(0);
      _bodyLengthController.text = c.bodyLengthCm.toStringAsFixed(0);
      _currentWeightController.text = c.currentWeightKg.toStringAsFixed(0);
      _targetWeightController.text = c.targetWeightKg > 0 ? c.targetWeightKg.toStringAsFixed(0) : '450';
      _selectedGender = (c.gender == 'Jantan' || c.gender == 'Betina') ? c.gender : 'Jantan';
      _selectedCategory = ['Sapi Karapan', 'Sapi Sonok', 'Sapi Penggemukan'].contains(c.category)
          ? c.category
          : 'Sapi Penggemukan';
      _selectedPhotoUrl = c.photoUrl;

      // Validasi agar selalu cocok dengan AppConstants.feedTypes
      String matchedFeed = AppConstants.feedTypes.first;
      for (final f in AppConstants.feedTypes) {
        if (f == c.feedType) {
          matchedFeed = f;
          break;
        } else if (c.feedType.toLowerCase().contains('komersial') && f.contains('Komersial')) {
          matchedFeed = f;
          break;
        } else if (c.feedType.toLowerCase().contains('konsentrat') && f.contains('Konsentrat')) {
          matchedFeed = f;
          break;
        } else if (c.feedType.toLowerCase().contains('silase') && f.contains('Silase')) {
          matchedFeed = f;
          break;
        } else if (c.feedType.toLowerCase().contains('jerami') && f.contains('Jerami')) {
          matchedFeed = f;
          break;
        } else if (c.feedType.toLowerCase().contains('rumput') && f.contains('Hijauan')) {
          matchedFeed = f;
          break;
        }
      }
      _selectedFeedType = matchedFeed;

      // Validasi kondisi kesehatan
      String matchedHealth = AppConstants.healthConditions.first;
      for (final h in AppConstants.healthConditions) {
        if (h == c.healthCondition) {
          matchedHealth = h;
          break;
        }
      }
      if (c.needsAttention && matchedHealth == AppConstants.healthConditions.first) {
        matchedHealth = 'Nafsu Makan Menurun';
      }
      _selectedHealth = matchedHealth;

      // Validasi vaksinasi
      String matchedVac = AppConstants.vaccinationStatus.first;
      for (final v in AppConstants.vaccinationStatus) {
        if (v == c.vaccinationStatus ||
            c.vaccinationStatus.toLowerCase().contains('pmk') && v.contains('PMK')) {
          matchedVac = v;
          break;
        }
      }
      _selectedVaccination = matchedVac;

      _dailyFeedAmountController.text = c.dailyFeedAmount > 0 ? c.dailyFeedAmount.toStringAsFixed(1) : '18.0';
      _selectedFeedFrequency = c.feedFrequency > 0 ? c.feedFrequency : 2;
      _feedConcentrate = c.hasConcentrate;
      _feedMolasses = c.hasMolasses;
      _isSaved = false;

      _lastWeightEstimate = MaduraCattleScience.estimateWeightFromMorphometrics(
        chestGirthCm: c.chestGirthCm,
        bodyLengthCm: c.bodyLengthCm,
        ageMonths: c.ageMonths > 0 ? c.ageMonths : 20,
        gender: _selectedGender,
        category: _selectedCategory,
      );
      _lastSniGrade = MaduraCattleScience.evaluateSni7651Grade(
        chestGirthCm: c.chestGirthCm,
        ageMonths: c.ageMonths > 0 ? c.ageMonths : 20,
        gender: _selectedGender,
      );
    });

    try {
      context.read<CattleProvider>().setConsultationContext(
            name: c.name,
            tag: c.tag,
            topic: 'Evaluasi Prediksi Panen (${c.category}, BB ${c.currentWeightKg.toStringAsFixed(0)} kg)',
          );
    } catch (_) {}
  }

  /// Menghitung bobot badan terkalibrasi Sapi Madura dibanding Winter & Schoorl + Evaluasi SNI 7651-2:2020
  void _calculateWeightFromTape() {
    final ld = double.tryParse(_chestGirthController.text.trim());
    final pb = double.tryParse(_bodyLengthController.text.trim());
    final ageMonths = int.tryParse(_ageMonthsController.text.trim()) ?? 20;

    if (ld != null && ld > 80) {
      final sni = MaduraCattleScience.evaluateSni7651Grade(
        chestGirthCm: ld,
        ageMonths: ageMonths,
        gender: _selectedGender,
      );

      if (pb != null && pb > 60) {
        final est = MaduraCattleScience.estimateWeightFromMorphometrics(
          chestGirthCm: ld,
          bodyLengthCm: pb,
          ageMonths: ageMonths,
          gender: _selectedGender,
          category: _selectedCategory,
        );
        _currentWeightController.text = est.calibratedWeightKg.toStringAsFixed(0);
        setState(() {
          _lastWeightEstimate = est;
          _lastSniGrade = sni;
          _isSaved = false;
        });
      } else {
        setState(() {
          _lastSniGrade = sni;
          _isSaved = false;
        });
      }
    }
  }

  Future<void> _persistPredictionToKandang({
    required CattleProvider prov,
    required String tag,
    required String name,
    required double currentWeight,
    required int ageMonths,
    required double targetWeight,
    required double dailyFeed,
    required double ld,
    required double pb,
    required double adg,
    required int days,
    required DateTime harvestDt,
    required String modelUsed,
    required double confidence,
    required String recommendation,
  }) async {
    final model = CattleModel(
      tagNumber: tag,
      name: name,
      category: _selectedCategory,
      gender: _selectedGender,
      entryAgeMonths: ageMonths,
      initialWeight: currentWeight,
      chestGirth: ld > 0 ? ld : null,
      bodyLength: pb > 0 ? pb : null,
      photoUrl: _selectedPhotoUrl ?? 'assets/images/sapi_arjuna.jpg',
      feedType: _selectedFeedType,
      dailyFeedAmount: dailyFeed,
      feedFrequency: _selectedFeedFrequency,
      healthCondition: _selectedHealth,
      vaccinationStatus: _selectedVaccination,
      targetWeight: targetWeight,
      predictedAdg: adg,
      daysToHarvest: days,
      hasConcentrate: _feedConcentrate,
      hasMolasses: _feedMolasses,
      estimatedHarvestDate: harvestDt,
      modelUsed: modelUsed,
      confidenceScore: confidence,
      veterinaryRecommendation: recommendation.isNotEmpty
          ? recommendation
          : 'Pertahankan ransum $_selectedFeedType sebanyak ${dailyFeed.toStringAsFixed(1)} kg/hr.',
      notes: 'SNI: ${_lastSniGrade?.sniGrade ?? 'Sapi Madura'} • Panen $days hr',
    );
    await prov.addCattle(model);
    if (ld > 0) {
      await prov.addWeightLog(
        cattleTag: tag,
        chestGirth: ld,
        bodyLength: pb > 0 ? pb : (ld * 0.85),
        recordedWeight: currentWeight,
        adg: adg,
        notes: 'Sinkronisasi Prediksi Panen AI ($_selectedCategory)',
      );
    }
    prov.setConsultationContext(
      name: name,
      tag: tag,
      topic: 'Prediksi Panen $days Hr (ADG +${adg.toStringAsFixed(2)} kg/hr)',
    );
  }

  void _runInference() async {
    final ld = double.tryParse(_chestGirthController.text.trim()) ?? 0.0;
    final pb = double.tryParse(_bodyLengthController.text.trim()) ?? 0.0;
    final ageMonths = int.tryParse(_ageMonthsController.text.trim()) ?? 20;
    double currentWeight = double.tryParse(_currentWeightController.text.trim()) ?? 0.0;

    // Jika bobot belum diisi tapi LD & PB ada, hitung dengan kalibrasi Madura
    if (ld > 80 && pb > 60) {
      final est = MaduraCattleScience.estimateWeightFromMorphometrics(
        chestGirthCm: ld,
        bodyLengthCm: pb,
        ageMonths: ageMonths,
        gender: _selectedGender,
        category: _selectedCategory,
      );
      _lastWeightEstimate = est;
      _lastSniGrade = MaduraCattleScience.evaluateSni7651Grade(
        chestGirthCm: ld,
        ageMonths: ageMonths,
        gender: _selectedGender,
      );
      if (currentWeight <= 0) {
        currentWeight = est.calibratedWeightKg;
        _currentWeightController.text = currentWeight.toStringAsFixed(0);
      }
    } else if (ld > 80) {
      _lastSniGrade = MaduraCattleScience.evaluateSni7651Grade(
        chestGirthCm: ld,
        ageMonths: ageMonths,
        gender: _selectedGender,
      );
    }

    final targetWeight = double.tryParse(_targetWeightController.text.trim()) ?? 450.0;
    final cattleName = _nameController.text.trim().isEmpty ? 'Sapi Madura Baru' : _nameController.text.trim();
    final cattleTag = _tagController.text.trim().isEmpty
        ? 'MDR-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}'
        : _tagController.text.trim();
    if (_tagController.text.trim().isEmpty) {
      _tagController.text = cattleTag;
    }
    final dailyFeed = double.tryParse(_dailyFeedAmountController.text.trim()) ?? 18.0;

    if (currentWeight <= 50) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mohon isi ukuran Lingkar Dada & Panjang Badan, atau masukkan Bobot Saat Ini!'),
          backgroundColor: AppColors.errorKit,
        ),
      );
      return;
    }

    if (targetWeight <= currentWeight) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Target bobot (${targetWeight.toStringAsFixed(0)} kg) harus lebih besar dari bobot saat ini (${currentWeight.toStringAsFixed(0)} kg)!'),
          backgroundColor: AppColors.errorKit,
        ),
      );
      return;
    }

    setState(() => _isPredicting = true);

    final prov = context.read<CattleProvider>();
    final messenger = ScaffoldMessenger.of(context);
    int resDays = 48;
    double resAdg = 0.78;
    DateTime resDate = DateTime.now().add(const Duration(days: 48));
    double resConf = 92.0;
    String resAlgo = 'Ensemble Empiris Luring (Kalibrasi Gompertz)';
    String resRec =
        'Pertahankan pemberian ransum konsentrat rutin dan air garam hangat agar target bobot panen tercapai tepat waktu.';
    List<GrowthPoint> resCurve = [];
    bool resApi = false;

    try {
      final res = await prov.predictHarvest(
        tagNumber: cattleTag,
        initialWeight: currentWeight,
        entryAgeMonths: ageMonths.clamp(7, 59),
        gender: _selectedGender,
        feedType: _selectedFeedType,
        dailyFeedAmount: dailyFeed.clamp(5.0, 50.0),
        feedFrequency: _selectedFeedFrequency,
        healthCondition: _selectedHealth,
        vaccinationStatus: _selectedVaccination,
        targetWeight: targetWeight,
        chestGirthCm: ld > 0 ? ld : null,
        bodyLengthCm: pb > 0 ? pb : null,
        category: _selectedCategory,
        hasConcentrate: _feedConcentrate,
        hasMolasses: _feedMolasses,
      );
      resDays = res.daysToHarvest;
      resAdg = res.predictedADG;
      resDate = res.estimatedHarvestDate;
      resConf = res.confidenceScore > 0 ? res.confidenceScore : 92.0;
      resAlgo = res.modelUsed;
      resRec = res.recommendation;
      resCurve = res.growthCurve;
      resApi = res.isFromBackendApi;
    } catch (_) {
      double adg = 0.55;
      if (_selectedFeedType.contains('Konsentrat Komersial')) {
        adg += 0.35;
      } else if (_selectedFeedType.contains('Konsentrat')) {
        adg += 0.28;
      }
      if (_feedConcentrate) adg += 0.15;
      if (_feedMolasses) adg += 0.08;
      if (_selectedCategory.contains('Karapan')) adg += 0.06;
      if (_selectedHealth != 'Sehat & Aktif') adg -= 0.18;
      resAdg = double.parse(adg.clamp(0.28, 1.15).toStringAsFixed(2));
      final weightGain = targetWeight - currentWeight;
      resDays = max(5, (weightGain / resAdg).ceil());
      resDate = DateTime.now().add(Duration(days: resDays));
      resCurve = MaduraCattleScience.generateGompertzCurve(
        initialWeight: currentWeight,
        targetWeight: targetWeight,
        daysToHarvest: resDays,
        gender: _selectedGender,
        category: _selectedCategory,
      );
    }

    // Jika mode Pilih dari Kandang aktif (atau sapi sudah ada di daftar),
    // langsung sinkronkan hasil & perubahan data sapi ke Kandang dan tab lain.
    bool syncedAuto = false;
    final existsInKandang = _allMergedRecords().any(
      (r) =>
          r.tag.replaceAll('#', '').trim().toUpperCase() ==
          cattleTag.replaceAll('#', '').trim().toUpperCase(),
    );
    if (_activeInputMode == 1 || existsInKandang) {
      try {
        await _persistPredictionToKandang(
          prov: prov,
          tag: cattleTag,
          name: cattleName,
          currentWeight: currentWeight,
          ageMonths: ageMonths.clamp(7, 59),
          targetWeight: targetWeight,
          dailyFeed: dailyFeed.clamp(5.0, 50.0),
          ld: ld,
          pb: pb,
          adg: resAdg,
          days: resDays,
          harvestDt: resDate,
          modelUsed: resAlgo,
          confidence: resConf,
          recommendation: resRec,
        );
        syncedAuto = true;
      } catch (_) {}
    }

    if (!mounted) return;
    const months = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    final dateStr = '${resDate.day} ${months[resDate.month - 1]} ${resDate.year}';

    final econ = MaduraCattleScience.calculateEconomicProjection(
      initialWeight: currentWeight,
      targetWeight: targetWeight,
      daysToHarvest: resDays,
      feedType: _selectedFeedType,
      dailyFeedAmount: dailyFeed.clamp(5.0, 50.0),
      hasConcentrate: _feedConcentrate,
      hasMolasses: _feedMolasses,
      category: _selectedCategory,
    );

    setState(() {
      _daysToHarvest = resDays;
      _harvestDate = dateStr;
      _predictedAdg = resAdg;
      _estimatedWeight = targetWeight;
      _confidenceScore = resConf;
      _modelAlgorithm = resAlgo;
      _veterinaryRecommendation = resRec;
      _growthCurve = resCurve;
      _isFromBackendApi = resApi;
      _lastEconomics = econ;
      _isSaved = syncedAuto;
      _hasCalculated = true;
      _isPredicting = false;
    });

    // Scroll otomatis ke hasil kalkulasi
    Future.delayed(const Duration(milliseconds: 250), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent * 0.75,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
        );
      }
    });

    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                syncedAuto
                    ? 'Prediksi $cattleName ($resDays Hari Lagi) otomatis diperbarui ke Kandang!'
                    : 'Hasil Prediksi AI untuk $cattleName: $resDays Hari Lagi!',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.tertiaryKit,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showExistingCattleModal() {
    CattlePickerModal.show(
      context,
      title: 'Pilih Sapi dari Kandang',
      selectedTag: _tagController.text.trim(),
      onNavigateTab: widget.onNavigateTab,
      onSelected: (c) {
        _fillFromExistingRecord(c);
        setState(() {
          _activeInputMode = 1;
        });
      },
    );
  }

  CattleDetailRecord? _findSelectedKandangRecord(List<CattleModel> savedCattle) {
    final tagQuery = _tagController.text.replaceAll('#', '').trim().toUpperCase();
    if (tagQuery.isEmpty) return null;
    final all = CattleDetailRecord.buildMergedList(savedCattle);
    final found = all.where(
      (r) => r.tag.replaceAll('#', '').trim().toUpperCase() == tagQuery,
    );
    return found.isNotEmpty ? found.first : null;
  }

  @override
  Widget build(BuildContext context) {
    final cattleProv = context.watch<CattleProvider>();
    final pendingTag = cattleProv.pendingPrefillPredictionTag;
    if (pendingTag != null && pendingTag.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _checkPendingPrefill();
      });
    }

    // Estimasi harga jual di pasar Madura (menyesuaikan kategori budaya)
    final targetW = double.tryParse(_targetWeightController.text.trim()) ?? 450.0;
    final minPricePerKg = (_selectedCategory.contains('Karapan') || _selectedCategory.contains('Sonok'))
        ? 68000
        : 64000;
    final maxPricePerKg = (_selectedCategory.contains('Karapan') || _selectedCategory.contains('Sonok'))
        ? 74000
        : 69000;
    final minPrice = (targetW * minPricePerKg / 100000).round() * 100000;
    final maxPrice = (targetW * maxPricePerKg / 100000).round() * 100000;
    final formattedPriceRange =
        'Rp ${(minPrice / 1000000).toStringAsFixed(1).replaceAll('.', ',')} - Rp ${(maxPrice / 1000000).toStringAsFixed(1).replaceAll('.', ',')} Juta';

    final selectedKandangRecord = _activeInputMode == 1
        ? _findSelectedKandangRecord(cattleProv.cattleList)
        : null;

    return Scaffold(
      backgroundColor: AppColors.surfaceWarm,
      body: SafeArea(
        child: Column(
          children: [
            TeleVetTopHeader(onNavigateTab: widget.onNavigateTab),
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBannerPengantar(),
                    const SizedBox(height: 12),
                    _buildModeSelector(),
                    if (_activeInputMode == 1) ...[
                      const SizedBox(height: 12),
                      _buildSelectedKandangCard(selectedKandangRecord),
                    ],
                    const SizedBox(height: 14),
                    _buildCardIdentitasSapi(),
                    const SizedBox(height: 14),
                    _buildCardMorfometrik(),
                    const SizedBox(height: 14),
                    _buildCardManajemenPakan(),
                    const SizedBox(height: 16),
                    _buildTombolHitungDanReset(),
                    const SizedBox(height: 16),
                    if (_hasCalculated) ...[
                      _buildBagianHasilHitungan(formattedPriceRange),
                      const SizedBox(height: 14),
                      _buildTechnicalDetailsAccordion(),
                      const SizedBox(height: 20),
                    ],
                    Center(
                      child: Text(
                        'Semua parameter di atas diterjemahkan ke dalam pipeline Ensemble Stacking ML & Gompertz.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.onSurfaceVariantWarm.withOpacity(0.8),
                        ),
                      ),
                    ),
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
  // WIDGET BUILDERS DENGAN STANDAR BOOTSTRAP 5
  // ============================================================================

  Widget _buildSelectedKandangCard(CattleDetailRecord? record) {
    if (record == null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderEarthenware),
        ),
        child: Row(
          children: [
            const Expanded(
              child: Text(
                'Belum ada sapi kandang yang dipilih. Pilih dari daftar kandang agar seluruh data otomatis terisi.',
                style: TextStyle(fontSize: 12, color: AppColors.onSurfaceVariantWarm),
              ),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              onPressed: _showExistingCattleModal,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryKit,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Pilih Sapi', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderEarthenware),
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 52,
                  height: 52,
                  child: CattlePhotoImage(photoUrl: record.photoUrl, fallbackIconSize: 22),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SAPI KANDANG TERPILIH • ${record.tag}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.secondaryKit,
                      ),
                    ),
                    Text(
                      record.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurfaceWarm,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${record.category} • BB ${record.currentWeightKg.toStringAsFixed(0)} kg • ${record.healthCondition}',
                      style: const TextStyle(fontSize: 11, color: AppColors.onSurfaceVariantWarm),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
                  onPressed: _showExistingCattleModal,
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
              const SizedBox(width: 6),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => CattleDetailModal.show(
                    context,
                    record: record,
                    onNavigateTab: widget.onNavigateTab,
                  ),
                  icon: const Icon(Icons.assignment_ind_rounded, size: 15),
                  label: const Text('Detail Lengkap', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.secondaryKit,
                    side: const BorderSide(color: AppColors.borderEarthenware),
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HistoryWeightLogScreen(
                        initialTag: record.tag,
                        onNavigateTab: widget.onNavigateTab,
                      ),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.onSurfaceVariantWarm,
                  side: const BorderSide(color: AppColors.borderEarthenware),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Icon(Icons.scale_rounded, size: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBannerPengantar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderEarthenware),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: AppColors.primaryKit,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.calendar_month_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Perkiraan Kapan Sapi Siap Dijual',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.onSurfaceWarm,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Kalkulator komprehensif Machine Learning Stacking (XGBoost, LightGBM, Random Forest) & Gompertz untuk memprediksi hari panen sapi baru Anda.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.onSurfaceVariantWarm,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Bootstrap Nav-Pills: Pemilihan Mode Input Sapi Baru (Form Bersih) atau Pilih Sapi Kandang
  Widget _buildModeSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderEarthenware),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () {
                setState(() => _activeInputMode = 0);
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _activeInputMode == 0 ? AppColors.primaryKit : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_circle_outline_rounded,
                      size: 16,
                      color: _activeInputMode == 0 ? Colors.white : AppColors.onSurfaceVariantWarm,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Input Sapi Baru (Bersih)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _activeInputMode == 0 ? Colors.white : AppColors.onSurfaceWarm,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () {
                setState(() => _activeInputMode = 1);
                _showExistingCattleModal();
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _activeInputMode == 1 ? AppColors.primaryKit : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.folder_shared_rounded,
                      size: 16,
                      color: _activeInputMode == 1 ? Colors.white : AppColors.onSurfaceVariantWarm,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Pilih dari Kandang',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _activeInputMode == 1 ? Colors.white : AppColors.onSurfaceWarm,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // CARD 1: IDENTITAS SAPI (Gaya Bootstrap Card & Form Control)
  // ============================================================================
  Widget _buildCardIdentitasSapi() {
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
              Row(
                children: [
                  const Icon(Icons.badge_rounded, color: AppColors.secondaryKit, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    _activeInputMode == 1 ? '1. IDENTITAS SAPI KANDANG' : '1. IDENTITAS TERNAK BARU',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.onSurfaceWarm,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _activeInputMode == 1 ? 'Sinkron Kandang' : 'Profil Sapi',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.secondaryKit,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Input: Nama Sapi
          _buildBootstrapTextField(
            label: 'Nama Kultural Sapi',
            hint: 'Contoh: Karapan Jalu, Sonok Melati, Pejantan Perkasa...',
            controller: _nameController,
            icon: Icons.pets_rounded,
          ),
          const SizedBox(height: 12),

          // Input: ID Biometrik Moncong (Non-Invasif)
          _buildBootstrapTextField(
            label: 'ID Biometrik Moncong (Tanpa Ear Tag)',
            hint: 'Contoh: MDR-2024-005 (Pola Kerutan Moncong AI)',
            controller: _tagController,
            icon: Icons.fingerprint_rounded,
          ),
          const SizedBox(height: 12),

          // Kategori Ternak
          const Text(
            'Kategori / Jenis Pemanfaatan Sapi:',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.onSurfaceWarm,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _buildCategoryChip('Sapi Karapan'),
              const SizedBox(width: 6),
              _buildCategoryChip('Sapi Sonok'),
              const SizedBox(width: 6),
              _buildCategoryChip('Sapi Penggemukan'),
            ],
          ),
          const SizedBox(height: 12),

          // Jenis Kelamin & Usia (Grid 2 Kolom)
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Jenis Kelamin:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurfaceWarm,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _buildGenderButton('Jantan'),
                        const SizedBox(width: 6),
                        _buildGenderButton('Betina'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildBootstrapTextField(
                  label: 'Usia Sapi (Bulan)',
                  hint: 'Contoh: 20',
                  controller: _ageMonthsController,
                  icon: Icons.hourglass_bottom_rounded,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // CARD 2: UKURAN MORFOMETRIK & TARGET BOBOT (Bootstrap Style)
  // ============================================================================
  Widget _buildCardMorfometrik() {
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
                  Icon(Icons.straighten_rounded, color: AppColors.secondaryKit, size: 20),
                  SizedBox(width: 6),
                  Text(
                    '2. UKURAN BADAN & TARGET BOBOT',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.onSurfaceWarm,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  InkWell(
                    onTap: () => CattlePositionGuideModal.show(context, initialTab: 0),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryKit.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primaryKit.withOpacity(0.35)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.help_outline_rounded, size: 12, color: AppColors.primaryKit),
                          SizedBox(width: 4),
                          Text(
                            'SOP Posisi Ukur',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryKit,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Pita Meteran',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.secondaryKit,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Input 1: Lingkar Dada
          _buildTapeMeasurementRow(
            title: '1. Lingkar Dada Sapi (LD)',
            hint: 'Contoh: 168',
            unit: 'cm',
            badge: 'Belakang Kaki',
            controller: _chestGirthController,
            description: 'Lilitkan pita meteran melingkar tepat di belakang kedua kaki depan sapi.',
            onChanged: (_) => _calculateWeightFromTape(),
          ),
          const SizedBox(height: 12),

          // Input 2: Panjang Badan
          _buildTapeMeasurementRow(
            title: '2. Panjang Badan Sapi (PB)',
            hint: 'Contoh: 142',
            unit: 'cm',
            badge: 'Bahu ke Pantat',
            controller: _bodyLengthController,
            description: 'Tarik lurus dari tonjolan tulang bahu depan sampai ke tulang ujung pantat.',
            onChanged: (_) => _calculateWeightFromTape(),
          ),
          const SizedBox(height: 12),

          // Bobot Saat Ini (Dapat otomatis atau manual)
          _buildBootstrapTextField(
            label: 'Bobot Saat Ini (kg) - Kalibrasi Sapi Madura (Otomatis/Manual)',
            hint: 'Otomatis terisi dari pita meteran atau isi bobot timbangan',
            controller: _currentWeightController,
            icon: Icons.monitor_weight_rounded,
            keyboardType: TextInputType.number,
          ),
          if (_lastWeightEstimate != null || _lastSniGrade != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderEarthenware),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_lastWeightEstimate != null) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Kalibrasi Bobot Sapi Madura vs Winter/Schoorl',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryKit,
                          ),
                        ),
                        Text(
                          'Koreksi -${_lastWeightEstimate!.differenceKg.toStringAsFixed(1)} kg',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.secondaryKit,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Kalibrasi Madura: ${_lastWeightEstimate!.calibratedWeightKg.toStringAsFixed(1)} kg • Winter: ${_lastWeightEstimate!.winterWeightKg.toStringAsFixed(1)} kg • Schoorl: ${_lastWeightEstimate!.schoorlWeightKg.toStringAsFixed(1)} kg',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.onSurfaceVariantWarm,
                      ),
                    ),
                  ],
                  if (_lastSniGrade != null) ...[
                    if (_lastWeightEstimate != null) const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: _lastSniGrade!.isQualified
                            ? AppColors.tertiaryFixedKit.withOpacity(0.55)
                            : AppColors.kuningKunyitLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_lastSniGrade!.sniGrade} • ${_lastSniGrade!.poelLabel}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: _lastSniGrade!.isQualified
                                  ? AppColors.onTertiaryFixedVariantKit
                                  : AppColors.primaryKit,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _lastSniGrade!.summary,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: AppColors.onSurfaceWarm,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),

          // Target Bobot Jual
          _buildBootstrapTextField(
            label: 'Target Bobot Panen yang Dikehendaki (kg)',
            hint: 'Contoh: 450 (Target Bobot Jual Panen)',
            controller: _targetWeightController,
            icon: Icons.flag_rounded,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 8),

          // Pilihan Cepat Preset Target Bobot
          const Text(
            'Pilihan Cepat Target Bobot Pasar:',
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.onSurfaceVariantWarm),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _buildTargetPresetButton('400 kg', 400.0, 'Sapi Potong'),
              const SizedBox(width: 6),
              _buildTargetPresetButton('450 kg', 450.0, 'Paling Ideal'),
              const SizedBox(width: 6),
              _buildTargetPresetButton('500 kg', 500.0, 'Sapi Kontes'),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // CARD 3: MANAJEMEN PAKAN & KESEHATAN (Fitur Inti Machine Learning)
  // ============================================================================
  Widget _buildCardManajemenPakan() {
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
                  Icon(Icons.restaurant_rounded, color: AppColors.secondaryKit, size: 20),
                  SizedBox(width: 6),
                  Text(
                    '3. MANAJEMEN PAKAN & KESEHATAN',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.onSurfaceWarm,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Fitur ML',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.secondaryKit,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Dropdown Jenis Pakan
          const Text(
            'Jenis Pakan Utama Sapi:',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.onSurfaceWarm,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderEarthenware),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: AppConstants.feedTypes.contains(_selectedFeedType)
                    ? _selectedFeedType
                    : AppConstants.feedTypes.first,
                isExpanded: true,
                icon: const Icon(Icons.arrow_drop_down_rounded, color: AppColors.primaryKit),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onSurfaceWarm,
                ),
                items: AppConstants.feedTypes.map((feed) {
                  return DropdownMenuItem<String>(
                    value: feed,
                    child: Text(feed, overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedFeedType = val);
                },
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Porsi Pakan Harian & Frekuensi Pakan
          Row(
            children: [
              Expanded(
                child: _buildBootstrapTextField(
                  label: 'Porsi Pakan (kg/hari)',
                  hint: 'Contoh: 18.0',
                  controller: _dailyFeedAmountController,
                  icon: Icons.scale_rounded,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Frekuensi Makan:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurfaceWarm,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _buildFrequencyButton(2, '2x Sehari'),
                        const SizedBox(width: 6),
                        _buildFrequencyButton(3, '3x Sehari'),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Suplemen Tambahan
          const Text(
            'Makanan Tambahan / Suplemen Lapangan:',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.onSurfaceWarm,
            ),
          ),
          const SizedBox(height: 6),
          _buildRansumCheckbox(
            title: 'Ampas tahu / Bekatul (Konsentrat) rutin',
            subtitle: 'Mendongkrak bobot +0.3 kg per hari',
            value: _feedConcentrate,
            onChanged: (val) => setState(() => _feedConcentrate = val ?? false),
          ),
          const SizedBox(height: 6),
          _buildRansumCheckbox(
            title: 'Air garam hangat / Molases tetes tebu',
            subtitle: 'Menjaga nafsu makan lahap di cuaca panas',
            value: _feedMolasses,
            onChanged: (val) => setState(() => _feedMolasses = val ?? false),
          ),
          const SizedBox(height: 12),

          // Kondisi Kesehatan & Vaksinasi
          const Text(
            'Status Kesehatan & Vaksinasi:',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.onSurfaceWarm,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderEarthenware),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: AppConstants.healthConditions.contains(_selectedHealth)
                          ? _selectedHealth
                          : AppConstants.healthConditions.first,
                      isExpanded: true,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.onSurfaceWarm),
                      items: AppConstants.healthConditions.map((h) {
                        return DropdownMenuItem<String>(value: h, child: Text(h, overflow: TextOverflow.ellipsis));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedHealth = val);
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderEarthenware),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: AppConstants.vaccinationStatus.contains(_selectedVaccination)
                          ? _selectedVaccination
                          : AppConstants.vaccinationStatus.first,
                      isExpanded: true,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.onSurfaceWarm),
                      items: AppConstants.vaccinationStatus.map((v) {
                        return DropdownMenuItem<String>(value: v, child: Text(v, overflow: TextOverflow.ellipsis));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedVaccination = val);
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // TOMBOL UTAMA: HITUNG & RESET FORM
  // ============================================================================
  Widget _buildTombolHitungDanReset() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton.icon(
            onPressed: _isPredicting ? null : _runInference,
            icon: _isPredicting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                  )
                : const Icon(Icons.calculate_rounded, size: 24),
            label: Text(
              _isPredicting ? 'MEMPROSES MODEL ENSEMBLE AI...' : 'HITUNG HARI PANEN ENSEMBLE AI',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryKit,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 2,
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: OutlinedButton.icon(
            onPressed: _clearForm,
            icon: const Icon(Icons.restart_alt_rounded, size: 18, color: AppColors.secondaryKit),
            label: const Text(
              'Kosongkan Seluruh Formulir (Reset Input)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.secondaryKit,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.borderEarthenware),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================================
  // CARD 4: KOTAK HASIL PREDIKSI (Bootstrap Style)
  // ============================================================================
  Widget _buildBagianHasilHitungan(String formattedPriceRange) {
    final cattleName = _nameController.text.trim().isEmpty ? 'Sapi Madura Anda' : _nameController.text.trim();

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
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _isFromBackendApi ? AppColors.tertiaryKit : AppColors.secondaryKit,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'HASIL ESTIMASI ENSEMBLE AI',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.tertiaryKit,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              Flexible(
                child: Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: _isFromBackendApi
                            ? AppColors.tertiaryFixedKit
                            : AppColors.kuningKunyitLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _isFromBackendApi ? 'Server Online' : 'Edge Luring',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          color: _isFromBackendApi
                              ? AppColors.onTertiaryFixedVariantKit
                              : AppColors.primaryKit,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.tertiaryFixedKit,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Keyakinan ${_confidenceScore.toStringAsFixed(0)}%',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppColors.onTertiaryFixedVariantKit,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Hero Result Box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primaryKit,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x226D2409),
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  'Sapi $cattleName Diperkirakan Siap Jual dalam:',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.onPrimaryContainerKit,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$_daysToHarvest HARI LAGI',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.event_available_rounded, size: 16, color: AppColors.tertiaryFixedKit),
                      const SizedBox(width: 6),
                      Text(
                        'Sekitar tanggal $_harvestDate',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.tertiaryFixedKit,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainerKit.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Text(
                            'Target Bobot:',
                            style: TextStyle(fontSize: 11, color: AppColors.onPrimaryContainerKit),
                          ),
                          Text(
                            '${_estimatedWeight.toStringAsFixed(0)} kg',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      Container(width: 1, height: 28, color: Colors.white24),
                      Column(
                        children: [
                          const Text(
                            'Laju Pertumbuhan (ADG):',
                            style: TextStyle(fontSize: 11, color: AppColors.onPrimaryContainerKit),
                          ),
                          Text(
                            '+$_predictedAdg kg/hari',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.tertiaryFixedKit,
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
          const SizedBox(height: 12),

          // Estimasi Nilai Rupiah
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.tertiaryKit,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.payments_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Perkiraan Harga Jual (${_selectedCategory}):',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.onSurfaceVariantWarm,
                        ),
                      ),
                      Text(
                        formattedPriceRange,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryKit,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_lastEconomics != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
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
                          Icon(Icons.savings_rounded, size: 17, color: AppColors.secondaryKit),
                          SizedBox(width: 6),
                          Text(
                            'Analisis Ekonomi Feedlot (FCR & IOFC)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.onSurfaceWarm,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.tertiaryFixedKit.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'FCR ${_lastEconomics!.fcrScore} • ${_lastEconomics!.fcrLabel}',
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.onTertiaryFixedVariantKit,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Biaya Pakan / Hari',
                                style: TextStyle(fontSize: 10, color: AppColors.onSurfaceVariantWarm),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Rp ${(_lastEconomics!.feedCostPerDayRp / 1000).toStringAsFixed(1)} rb',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.onSurfaceWarm,
                                ),
                              ),
                              Text(
                                'Total $_daysToHarvest hr: Rp ${(_lastEconomics!.totalFeedCostRp / 1000000).toStringAsFixed(2)} jt',
                                style: const TextStyle(fontSize: 9.5, color: AppColors.onSurfaceVariantWarm),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.tertiaryFixedKit.withOpacity(0.35),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Margin Nilai Tambah (IOFC)',
                                style: TextStyle(fontSize: 10, color: AppColors.onTertiaryFixedVariantKit),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${_lastEconomics!.marginOverFeedGainRp >= 0 ? '+' : ''}Rp ${(_lastEconomics!.marginOverFeedGainRp / 1000000).toStringAsFixed(2)} Juta',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.tertiaryKit,
                                ),
                              ),
                              const Text(
                                'Nilai tambah bobot bersih - pakan',
                                style: TextStyle(fontSize: 9.5, color: AppColors.onTertiaryFixedVariantKit),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),

          // Saran Nutrisi Mantri
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.thumb_up_rounded, color: AppColors.tertiaryKit, size: 18),
                    SizedBox(width: 6),
                    Text(
                      'Saran Nutrisi Mantri untuk Peternak:',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.tertiaryKit,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _veterinaryRecommendation.isNotEmpty
                      ? _veterinaryRecommendation
                      : 'Laju pertumbuhan diperkirakan stabil pada +$_predictedAdg kg/hari dengan porsi $_selectedFeedType. Berikan pakan teratur 2 kali sehari dan pantau kebersihan tempat minum.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.onSurfaceWarm,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Tombol Bawah: Simpan Catatan & Tanya Mantri
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final prov = context.read<CattleProvider>();
                      final tag = _tagController.text.trim().isEmpty
                          ? 'MDR-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}'
                          : _tagController.text.trim();
                      final currW = double.tryParse(_currentWeightController.text.trim()) ?? 320.0;
                      final targetW = double.tryParse(_targetWeightController.text.trim()) ?? 450.0;
                      final ageM = (int.tryParse(_ageMonthsController.text.trim()) ?? 20).clamp(7, 59);
                      final feedKg = (double.tryParse(_dailyFeedAmountController.text.trim()) ?? 18.0).clamp(5.0, 50.0);
                      final ld = double.tryParse(_chestGirthController.text.trim()) ?? 0.0;
                      final pb = double.tryParse(_bodyLengthController.text.trim()) ?? 0.0;
                      final harvestDt = DateTime.now().add(Duration(days: _daysToHarvest));

                      await _persistPredictionToKandang(
                        prov: prov,
                        tag: tag,
                        name: cattleName,
                        currentWeight: currW,
                        ageMonths: ageM,
                        targetWeight: targetW,
                        dailyFeed: feedKg,
                        ld: ld,
                        pb: pb,
                        adg: _predictedAdg,
                        days: _daysToHarvest,
                        harvestDt: harvestDt,
                        modelUsed: _modelAlgorithm,
                        confidence: _confidenceScore,
                        recommendation: _veterinaryRecommendation,
                      );
                      if (!mounted) return;
                      setState(() => _isSaved = true);
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text('Profil $cattleName ($tag) & prediksi berhasil disimpan ke Kandang!'),
                          backgroundColor: AppColors.primaryKit,
                        ),
                      );
                    },
                    icon: Icon(
                      _isSaved ? Icons.check_circle_rounded : Icons.bookmark_add_rounded,
                      size: 18,
                    ),
                    label: Text(
                      _isSaved ? 'Tersimpan!' : 'Simpan Catatan',
                      style: const TextStyle(fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isSaved
                          ? AppColors.tertiaryFixedKit
                          : AppColors.surfaceContainerHighest,
                      foregroundColor: _isSaved
                          ? AppColors.onTertiaryFixedVariantKit
                          : AppColors.onPrimaryFixedVariantKit,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      final tag = _tagController.text.trim().isEmpty ? 'MDR-BARU' : _tagController.text.trim();
                      final sniNote = _lastSniGrade != null ? ' • ${_lastSniGrade!.sniGrade}' : '';
                      ConsultationChoiceModal.show(
                        context,
                        cattleName: cattleName,
                        cattleTag: tag,
                        symptomsOrTopic: 'Prediksi Panen $_daysToHarvest Hr (ADG +$_predictedAdg kg/hr)$sniNote',
                        onNavigateTab: widget.onNavigateTab,
                      );
                    },
                    icon: const Icon(Icons.support_agent_rounded, size: 18),
                    label: const Text('Tanya Mantri', style: TextStyle(fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.tertiaryKit,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // CARD 5: DETAIL VALIDASI MODEL ENSEMBLE & GOMPERTZ
  // ============================================================================
  Widget _buildTechnicalDetailsAccordion() {
    final midDay = (_daysToHarvest / 2).round();
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderEarthenware),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: _showMlDetails,
          onExpansionChanged: (val) => setState(() => _showMlDetails = val),
          leading: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.auto_graph_rounded, color: AppColors.primaryKit, size: 20),
          ),
          title: const Text(
            'Detail Validasi Model & Kurva Gompertz',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.onSurfaceWarm,
            ),
          ),
          subtitle: Text(
            '$_modelAlgorithm • ${_isFromBackendApi ? "Server FastAPI" : "Mode Luring"}',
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
                  const SizedBox(height: 8),

                  // Validation Metrics Table (Disinkronkan dengan model_metadata.json)
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        _buildMetricRow('MAE (Mean Absolute Error)', MaduraCattleScience.maeLabel, 'Ensemble Holdout'),
                        const Divider(height: 12, color: AppColors.borderEarthenware),
                        _buildMetricRow('RMSE (Root Mean Square)', MaduraCattleScience.rmseLabel, 'Ensemble Holdout'),
                        const Divider(height: 12, color: AppColors.borderEarthenware),
                        _buildMetricRow('MAPE (Percentage Error)', MaduraCattleScience.mapeLabel, '< 10% (Sangat Baik)'),
                        const Divider(height: 12, color: AppColors.borderEarthenware),
                        _buildMetricRow('R² Ensemble / CV / XGBoost', MaduraCattleScience.r2EnsembleLabel, '${MaduraCattleScience.cvR2Label} • ${MaduraCattleScience.xgbBestR2Label}'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Mini Gompertz Chart
                  const Text(
                    'Kurva Pertumbuhan Sigmoid Gompertz Sapi Madura',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurfaceWarm,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 150,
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
                                if (dayInt == 0) return const Text('0h', style: TextStyle(fontSize: 9));
                                if ((dayInt - midDay).abs() <= 3 && dayInt > 0 && dayInt < _daysToHarvest - 3) {
                                  return Text('${dayInt}h', style: const TextStyle(fontSize: 9));
                                }
                                if ((dayInt - _daysToHarvest).abs() <= 2) {
                                  return Text('${_daysToHarvest}h', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold));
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
                            isStrokeCapRound: true,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: AppColors.primaryKit.withOpacity(0.08),
                            ),
                            spots: _growthCurve.isNotEmpty
                                ? _growthCurve.map((p) => FlSpot(p.day, p.weight)).toList()
                                : MaduraCattleScience.generateGompertzCurve(
                                    initialWeight: double.tryParse(_currentWeightController.text.trim()) ?? 320,
                                    targetWeight: _estimatedWeight,
                                    daysToHarvest: _daysToHarvest,
                                    gender: _selectedGender,
                                    category: _selectedCategory,
                                  ).map((p) => FlSpot(p.day, p.weight)).toList(),
                          ),
                        ],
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

  // ============================================================================
  // HELPER COMPONENTS (BOOTSTRAP 5 STYLE)
  // ============================================================================

  Widget _buildBootstrapTextField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: AppColors.primaryKit),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurfaceWarm,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderEarthenware),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.onSurfaceWarm,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                fontSize: 12,
                color: AppColors.onSurfaceVariantWarm.withOpacity(0.6),
                fontWeight: FontWeight.normal,
              ),
              border: InputBorder.none,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTapeMeasurementRow({
    required String title,
    required String hint,
    required String unit,
    required String badge,
    required TextEditingController controller,
    required String description,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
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
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onSurfaceWarm,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Satuan $unit',
                  style: const TextStyle(fontSize: 10, color: AppColors.onSurfaceVariantWarm),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Stack(
                children: [
                  Container(
                    width: 76,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.straighten_rounded,
                      color: AppColors.primaryKit,
                      size: 26,
                    ),
                  ),
                  Positioned(
                    bottom: 2,
                    left: 2,
                    right: 2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
                      decoration: BoxDecoration(
                        color: AppColors.primaryKit.withOpacity(0.85),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        badge,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 8,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.borderEarthenware),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller,
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryKit,
                          ),
                          decoration: InputDecoration(
                            hintText: hint,
                            hintStyle: TextStyle(
                              fontSize: 14,
                              color: AppColors.onSurfaceVariantWarm.withOpacity(0.5),
                              fontWeight: FontWeight.normal,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(vertical: 8),
                          ),
                          onChanged: onChanged,
                        ),
                      ),
                      Text(
                        unit,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurfaceVariantWarm,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.onSurfaceVariantWarm,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String category) {
    final isSelected = _selectedCategory == category;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedCategory = category),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryKit : AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppColors.primaryKit : AppColors.borderEarthenware,
            ),
          ),
          child: Text(
            category,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? Colors.white : AppColors.onSurfaceWarm,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGenderButton(String gender) {
    final isSelected = _selectedGender == gender;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedGender = gender),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.secondaryKit : AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? AppColors.secondaryKit : AppColors.borderEarthenware,
            ),
          ),
          child: Text(
            gender,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? Colors.white : AppColors.onSurfaceWarm,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFrequencyButton(int freq, String label) {
    final isSelected = _selectedFeedFrequency == freq;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedFeedFrequency = freq),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryKit : AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? AppColors.primaryKit : AppColors.borderEarthenware,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? Colors.white : AppColors.onSurfaceWarm,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTargetPresetButton(String label, double value, String sub) {
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _targetWeightController.text = value.toStringAsFixed(0);
          });
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.borderEarthenware),
          ),
          child: Column(
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primaryKit),
              ),
              Text(
                sub,
                style: const TextStyle(fontSize: 9, color: AppColors.onSurfaceVariantWarm),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRansumCheckbox({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.borderEarthenware),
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
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurfaceWarm,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.onSurfaceVariantWarm,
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

  Widget _buildMetricRow(String name, String value, String status) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            name,
            style: const TextStyle(fontSize: 11, color: AppColors.onSurfaceWarm),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryKit,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
          decoration: BoxDecoration(
            color: AppColors.tertiaryFixedKit,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            status,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: AppColors.onTertiaryFixedVariantKit,
            ),
          ),
        ),
      ],
    );
  }
}

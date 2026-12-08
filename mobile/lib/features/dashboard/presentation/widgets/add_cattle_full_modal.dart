import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/madura_cattle_science.dart';
import '../../../../core/utils/photo_picker_helper.dart';
import '../../../prediction/models/cattle_model.dart';
import '../../../prediction/providers/cattle_provider.dart';
import '../../../prediction/presentation/widgets/cattle_position_guide_modal.dart';
import 'cattle_detail_modal.dart';
import 'cattle_photo_image.dart';

/// Modal Tambah Sapi Baru dengan input data diri, morfometrik, pakan & kesehatan
/// yang lengkap sesuai parameter prediksi ML di Tab Panen.
class AddCattleFullModal {
  static void show(
    BuildContext context, {
    Function(int, [String?])? onNavigateTab,
  }) {
    final defaultTag =
        'MDR-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    final nameCtrl = TextEditingController();
    final tagCtrl = TextEditingController(text: defaultTag);
    final ageCtrl = TextEditingController(text: '20');
    final ldCtrl = TextEditingController(text: '164');
    final pbCtrl = TextEditingController(text: '139');
    final weightCtrl = TextEditingController();
    final targetWeightCtrl = TextEditingController(text: '450');
    final feedAmountCtrl = TextEditingController(text: '18.0');

    String selectedCategory = 'Sapi Penggemukan';
    String selectedGender = 'Jantan';
    String selectedFeedType = AppConstants.feedTypes.first;
    int selectedFeedFreq = 2;
    bool hasConcentrate = true;
    bool hasMolasses = true;
    String selectedHealth = AppConstants.healthConditions.first;
    String selectedVaccination = AppConstants.vaccinationStatus.first;
    String? pickedPhotoUrl;
    bool isPicking = false;
    bool isSaving = false;

    MaduraWeightEstimate initialEst = MaduraCattleScience.estimateWeightFromMorphometrics(
      chestGirthCm: 164,
      bodyLengthCm: 139,
      ageMonths: 20,
      gender: selectedGender,
      category: selectedCategory,
    );
    weightCtrl.text = initialEst.calibratedWeightKg.toStringAsFixed(0);
    SniGradeResult sniPreview = MaduraCattleScience.evaluateSni7651Grade(
      chestGirthCm: 164,
      ageMonths: 20,
      gender: selectedGender,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceWarm,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (modalCtx, setModalState) {
          void recalcMorphometrics() {
            final ld = double.tryParse(ldCtrl.text.trim()) ?? 0;
            final pb = double.tryParse(pbCtrl.text.trim()) ?? 0;
            final age = int.tryParse(ageCtrl.text.trim()) ?? 20;
            if (ld > 80) {
              sniPreview = MaduraCattleScience.evaluateSni7651Grade(
                chestGirthCm: ld,
                ageMonths: age,
                gender: selectedGender,
              );
              if (pb > 60) {
                initialEst = MaduraCattleScience.estimateWeightFromMorphometrics(
                  chestGirthCm: ld,
                  bodyLengthCm: pb,
                  ageMonths: age,
                  gender: selectedGender,
                  category: selectedCategory,
                );
                weightCtrl.text = initialEst.calibratedWeightKg.toStringAsFixed(0);
              }
            }
          }

          return DraggableScrollableSheet(
            initialChildSize: 0.9,
            minChildSize: 0.6,
            maxChildSize: 0.96,
            expand: false,
            builder: (_, scrollCtrl) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(modalCtx).viewInsets.bottom,
                ),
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
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tambah Sapi Baru (Data Lengkap)',
                                  style: TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.onSurfaceWarm,
                                  ),
                                ),
                                Text(
                                  'Lengkap dengan parameter Prediksi AI & SNI 7651-2:2020',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.onSurfaceVariantWarm,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: () => CattlePositionGuideModal.show(context, initialTab: 1),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.primaryKit.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.primaryKit.withOpacity(0.35)),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.help_outline_rounded, size: 13, color: AppColors.primaryKit),
                                  SizedBox(width: 4),
                                  Text(
                                    'SOP Foto',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryKit,
                                    ),
                                  ),
                                ],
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
                    Expanded(
                      child: SingleChildScrollView(
                        controller: scrollCtrl,
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Foto Moncong & Upload
                            Container(
                              height: 145,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.secondaryKit, width: 1.5),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10.5),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    if (pickedPhotoUrl != null)
                                      CattlePhotoImage(photoUrl: pickedPhotoUrl)
                                    else
                                      const Center(
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.face_retouching_natural_rounded,
                                              size: 48,
                                              color: AppColors.secondaryKit,
                                            ),
                                            SizedBox(height: 6),
                                            Text(
                                              'Arahkan kamera frontal (0°) ke moncong sapi',
                                              style: TextStyle(fontSize: 11, color: AppColors.onSurfaceVariantWarm),
                                            ),
                                          ],
                                        ),
                                      ),
                                    Positioned(
                                      bottom: 8,
                                      right: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: pickedPhotoUrl != null
                                              ? AppColors.tertiaryKit
                                              : AppColors.primaryKit,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          pickedPhotoUrl != null
                                              ? 'Foto Siap • Biometrik Terpasang'
                                              : 'Muzzle AI Non-Invasif',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: isPicking
                                        ? null
                                        : () async {
                                            setModalState(() => isPicking = true);
                                            final dataUrl =
                                                await PhotoPickerHelper.pickCattlePhotoDataUrl();
                                            if (modalCtx.mounted) {
                                              setModalState(() {
                                                isPicking = false;
                                                pickedPhotoUrl =
                                                    dataUrl ?? 'assets/images/sapi_arjuna.jpg';
                                              });
                                            }
                                          },
                                    icon: const Icon(Icons.upload_rounded, size: 16),
                                    label: Text(
                                      isPicking ? 'Memuat...' : 'Pilih Foto Perangkat',
                                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.primaryKit,
                                      side: const BorderSide(color: AppColors.primaryKit),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => setModalState(() {
                                      pickedPhotoUrl = 'assets/images/sapi_bima.jpg';
                                    }),
                                    icon: const Icon(Icons.photo_library_rounded, size: 16),
                                    label: const Text(
                                      'Foto Sampel',
                                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.secondaryKit,
                                      side: const BorderSide(color: AppColors.borderEarthenware),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Card 1: Identitas Lengkap
                            _buildSectionCard(
                              title: '1. IDENTITAS SAPI',
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildInputField(
                                    label: 'Nama Kultural Sapi',
                                    hint: 'Contoh: Si Sakera / Karapan Merah',
                                    controller: nameCtrl,
                                    icon: Icons.pets_rounded,
                                  ),
                                  const SizedBox(height: 10),
                                  _buildInputField(
                                    label: 'ID Biometrik Moncong (Tanpa Ear Tag)',
                                    hint: 'Contoh: MDR-2025-011',
                                    controller: tagCtrl,
                                    icon: Icons.fingerprint_rounded,
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'Kategori Budaya / Pemanfaatan:',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 6),
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: ['Sapi Karapan', 'Sapi Sonok', 'Sapi Penggemukan'].map((cat) {
                                      final active = selectedCategory == cat;
                                      return ChoiceChip(
                                        label: Text(
                                          cat,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: active ? Colors.white : AppColors.onSurfaceWarm,
                                          ),
                                        ),
                                        selected: active,
                                        selectedColor: AppColors.primaryKit,
                                        backgroundColor: AppColors.surfaceContainerLow,
                                        onSelected: (_) => setModalState(() {
                                          selectedCategory = cat;
                                          selectedGender = cat == 'Sapi Sonok' ? 'Betina' : 'Jantan';
                                          recalcMorphometrics();
                                        }),
                                      );
                                    }).toList(),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Jenis Kelamin:',
                                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                            ),
                                            const SizedBox(height: 6),
                                            Row(
                                              children: ['Jantan', 'Betina'].map((g) {
                                                final active = selectedGender == g;
                                                return Expanded(
                                                  child: Padding(
                                                    padding: EdgeInsets.only(right: g == 'Jantan' ? 6 : 0),
                                                    child: InkWell(
                                                      onTap: () => setModalState(() {
                                                        selectedGender = g;
                                                        recalcMorphometrics();
                                                      }),
                                                      borderRadius: BorderRadius.circular(8),
                                                      child: Container(
                                                        padding: const EdgeInsets.symmetric(vertical: 11),
                                                        alignment: Alignment.center,
                                                        decoration: BoxDecoration(
                                                          color: active ? AppColors.primaryKit : AppColors.surfaceContainerLow,
                                                          borderRadius: BorderRadius.circular(8),
                                                          border: Border.all(
                                                            color: active ? AppColors.primaryKit : AppColors.borderEarthenware,
                                                          ),
                                                        ),
                                                        child: Text(
                                                          g,
                                                          style: TextStyle(
                                                            fontSize: 12,
                                                            fontWeight: FontWeight.bold,
                                                            color: active ? Colors.white : AppColors.onSurfaceWarm,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _buildInputField(
                                          label: 'Usia (Bulan)',
                                          hint: '20',
                                          controller: ageCtrl,
                                          icon: Icons.hourglass_bottom_rounded,
                                          keyboardType: TextInputType.number,
                                          onChanged: (_) => setModalState(() => recalcMorphometrics()),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Card 2: Morfometrik & Target Bobot
                            _buildSectionCard(
                              title: '2. MORFOMETRIK & TARGET PANEN',
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildInputField(
                                          label: 'Lingkar Dada (cm)',
                                          hint: '164',
                                          controller: ldCtrl,
                                          icon: Icons.straighten_rounded,
                                          keyboardType: TextInputType.number,
                                          onChanged: (_) => setModalState(() => recalcMorphometrics()),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _buildInputField(
                                          label: 'Panjang Badan (cm)',
                                          hint: '139',
                                          controller: pbCtrl,
                                          icon: Icons.architecture_rounded,
                                          keyboardType: TextInputType.number,
                                          onChanged: (_) => setModalState(() => recalcMorphometrics()),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildInputField(
                                          label: 'Bobot Saat Ini (kg)',
                                          hint: '320',
                                          controller: weightCtrl,
                                          icon: Icons.monitor_weight_rounded,
                                          keyboardType: TextInputType.number,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _buildInputField(
                                          label: 'Target Panen (kg)',
                                          hint: '450',
                                          controller: targetWeightCtrl,
                                          icon: Icons.flag_rounded,
                                          keyboardType: TextInputType.number,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: sniPreview.isQualified
                                          ? AppColors.tertiaryFixedKit.withOpacity(0.45)
                                          : AppColors.kuningKunyitLight,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      'Kalibrasi Madura: ${initialEst.calibratedWeightKg.toStringAsFixed(1)} kg (Winter ${initialEst.winterWeightKg.toStringAsFixed(1)} kg) • ${sniPreview.sniGrade}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primaryKit,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Card 3: Pakan, Suplemen & Kesehatan
                            _buildSectionCard(
                              title: '3. PAKAN, SUPLEMEN & KESEHATAN',
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Jenis Pakan Utama:',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 6),
                                  DropdownButtonFormField<String>(
                                    initialValue: selectedFeedType,
                                    isExpanded: true,
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: AppColors.surfaceContainerLow,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.onSurfaceWarm),
                                    items: AppConstants.feedTypes
                                        .map((f) => DropdownMenuItem(value: f, child: Text(f, overflow: TextOverflow.ellipsis)))
                                        .toList(),
                                    onChanged: (val) {
                                      if (val != null) setModalState(() => selectedFeedType = val);
                                    },
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _buildInputField(
                                          label: 'Porsi Pakan (kg/hari)',
                                          hint: '18.0',
                                          controller: feedAmountCtrl,
                                          icon: Icons.scale_rounded,
                                          keyboardType: TextInputType.number,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Frekuensi Makan:',
                                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                            ),
                                            const SizedBox(height: 6),
                                            Row(
                                              children: [2, 3].map((freq) {
                                                final active = selectedFeedFreq == freq;
                                                return Expanded(
                                                  child: Padding(
                                                    padding: EdgeInsets.only(right: freq == 2 ? 6 : 0),
                                                    child: InkWell(
                                                      onTap: () => setModalState(() => selectedFeedFreq = freq),
                                                      borderRadius: BorderRadius.circular(8),
                                                      child: Container(
                                                        padding: const EdgeInsets.symmetric(vertical: 11),
                                                        alignment: Alignment.center,
                                                        decoration: BoxDecoration(
                                                          color: active ? AppColors.primaryKit : AppColors.surfaceContainerLow,
                                                          borderRadius: BorderRadius.circular(8),
                                                          border: Border.all(
                                                            color: active ? AppColors.primaryKit : AppColors.borderEarthenware,
                                                          ),
                                                        ),
                                                        child: Text(
                                                          '${freq}x/hr',
                                                          style: TextStyle(
                                                            fontSize: 12,
                                                            fontWeight: FontWeight.bold,
                                                            color: active ? Colors.white : AppColors.onSurfaceWarm,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  CheckboxListTile(
                                    value: hasConcentrate,
                                    onChanged: (v) => setModalState(() => hasConcentrate = v ?? false),
                                    dense: true,
                                    contentPadding: EdgeInsets.zero,
                                    activeColor: AppColors.primaryKit,
                                    title: const Text(
                                      'Suplemen Ampas Tahu / Bekatul Konsentrat',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  CheckboxListTile(
                                    value: hasMolasses,
                                    onChanged: (v) => setModalState(() => hasMolasses = v ?? false),
                                    dense: true,
                                    contentPadding: EdgeInsets.zero,
                                    activeColor: AppColors.primaryKit,
                                    title: const Text(
                                      'Air Garam Hangat / Molases Tetes Tebu',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  DropdownButtonFormField<String>(
                                    initialValue: selectedHealth,
                                    isExpanded: true,
                                    decoration: InputDecoration(
                                      labelText: 'Kondisi Kesehatan',
                                      filled: true,
                                      fillColor: AppColors.surfaceContainerLow,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.onSurfaceWarm),
                                    items: AppConstants.healthConditions
                                        .map((h) => DropdownMenuItem(value: h, child: Text(h, overflow: TextOverflow.ellipsis)))
                                        .toList(),
                                    onChanged: (val) {
                                      if (val != null) setModalState(() => selectedHealth = val);
                                    },
                                  ),
                                  const SizedBox(height: 10),
                                  DropdownButtonFormField<String>(
                                    initialValue: selectedVaccination,
                                    isExpanded: true,
                                    decoration: InputDecoration(
                                      labelText: 'Status Vaksinasi',
                                      filled: true,
                                      fillColor: AppColors.surfaceContainerLow,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.onSurfaceWarm),
                                    items: AppConstants.vaccinationStatus
                                        .map((v) => DropdownMenuItem(value: v, child: Text(v, overflow: TextOverflow.ellipsis)))
                                        .toList(),
                                    onChanged: (val) {
                                      if (val != null) setModalState(() => selectedVaccination = val);
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Tombol Simpan & Hitung Prediksi AI
                            SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryKit,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                icon: isSaving
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                      )
                                    : const Icon(Icons.save_rounded),
                                label: Text(
                                  isSaving
                                      ? 'Menghitung & Menyimpan...'
                                      : 'Simpan Sapi & Hitung Prediksi AI',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                                ),
                                onPressed: isSaving
                                    ? null
                                    : () async {
                                        final nav = Navigator.of(ctx);
                                        final messenger = ScaffoldMessenger.of(context);
                                        final prov = context.read<CattleProvider>();

                                        final rawName = nameCtrl.text.trim();
                                        final name = rawName.isEmpty
                                            ? 'Sapi Madura Baru'
                                            : rawName;
                                        final tag = tagCtrl.text.trim().isEmpty
                                            ? defaultTag
                                            : tagCtrl.text.trim();
                                        final age = (int.tryParse(ageCtrl.text.trim()) ?? 20).clamp(6, 60);
                                        final ld = double.tryParse(ldCtrl.text.trim()) ?? 164.0;
                                        final pb = double.tryParse(pbCtrl.text.trim()) ?? (ld * 0.85);
                                        final currW = double.tryParse(weightCtrl.text.trim()) ??
                                            initialEst.calibratedWeightKg;
                                        final targetW = max(
                                          currW + 10.0,
                                          double.tryParse(targetWeightCtrl.text.trim()) ?? 450.0,
                                        );
                                        final feedKg = (double.tryParse(feedAmountCtrl.text.trim()) ?? 18.0)
                                            .clamp(5.0, 50.0);

                                        setModalState(() => isSaving = true);

                                        final pred = await prov.predictHarvest(
                                          tagNumber: tag,
                                          initialWeight: currW,
                                          entryAgeMonths: age,
                                          gender: selectedGender,
                                          feedType: selectedFeedType,
                                          dailyFeedAmount: feedKg,
                                          feedFrequency: selectedFeedFreq,
                                          healthCondition: selectedHealth,
                                          vaccinationStatus: selectedVaccination,
                                          targetWeight: targetW,
                                          chestGirthCm: ld,
                                          bodyLengthCm: pb,
                                          category: selectedCategory,
                                          hasConcentrate: hasConcentrate,
                                          hasMolasses: hasMolasses,
                                        );

                                        final model = CattleModel(
                                          tagNumber: tag,
                                          name: name,
                                          category: selectedCategory,
                                          gender: selectedGender,
                                          entryAgeMonths: age,
                                          initialWeight: currW,
                                          chestGirth: ld,
                                          bodyLength: pb,
                                          photoUrl: pickedPhotoUrl ?? 'assets/images/sapi_arjuna.jpg',
                                          feedType: selectedFeedType,
                                          dailyFeedAmount: feedKg,
                                          feedFrequency: selectedFeedFreq,
                                          healthCondition: selectedHealth,
                                          vaccinationStatus: selectedVaccination,
                                          targetWeight: targetW,
                                          predictedAdg: pred.predictedADG,
                                          daysToHarvest: pred.daysToHarvest,
                                          hasConcentrate: hasConcentrate,
                                          hasMolasses: hasMolasses,
                                          estimatedHarvestDate: pred.estimatedHarvestDate,
                                          modelUsed: pred.modelUsed,
                                          confidenceScore: pred.confidenceScore,
                                          veterinaryRecommendation: pred.recommendation,
                                          notes: '${sniPreview.sniGrade} • Input Lengkap',
                                        );

                                        await prov.addCattle(model);
                                        await prov.addWeightLog(
                                          cattleTag: tag,
                                          chestGirth: ld,
                                          bodyLength: pb,
                                          recordedWeight: currW,
                                          adg: pred.predictedADG,
                                          notes: 'Registrasi Awal Lengkap ($selectedCategory)',
                                        );

                                        if (!context.mounted) return;
                                        nav.pop();
                                        final savedRecord = CattleDetailRecord.fromCattleModel(model);
                                        messenger.showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              '$name ($tag) tersimpan! Siap panen dalam ${pred.daysToHarvest} hari (+${pred.predictedADG} kg/hr).',
                                            ),
                                            backgroundColor: AppColors.tertiaryKit,
                                            action: SnackBarAction(
                                              label: 'Lihat Detail',
                                              textColor: Colors.white,
                                              onPressed: () {
                                                if (!context.mounted) return;
                                                CattleDetailModal.show(
                                                  context,
                                                  record: savedRecord,
                                                  onNavigateTab: onNavigateTab,
                                                );
                                              },
                                            ),
                                          ),
                                        );
                                      },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  static Widget _buildSectionCard({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderEarthenware),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: AppColors.secondaryKit,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  static Widget _buildInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.onSurfaceWarm),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(fontSize: 11.5, color: AppColors.onSurfaceVariantWarm),
        prefixIcon: Icon(icon, size: 18, color: AppColors.secondaryKit),
        filled: true,
        fillColor: AppColors.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.borderEarthenware),
        ),
      ),
    );
  }
}

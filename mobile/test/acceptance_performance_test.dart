import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mobile/core/constants/app_constants.dart';
import 'package:mobile/core/database/local_db_helper.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/utils/madura_cattle_science.dart';
import 'package:mobile/features/consultation/presentation/consultation_screen.dart';
import 'package:mobile/features/dashboard/presentation/all_cattle_list_screen.dart';
import 'package:mobile/features/dashboard/presentation/dashboard_screen.dart';
import 'package:mobile/features/dashboard/presentation/main_navigation_screen.dart';
import 'package:mobile/features/dashboard/presentation/widgets/cattle_detail_modal.dart';
import 'package:mobile/features/history/presentation/history_weight_log_screen.dart';
import 'package:mobile/features/prediction/models/cattle_model.dart';
import 'package:mobile/features/prediction/presentation/prediction_form_screen.dart';
import 'package:mobile/features/prediction/providers/cattle_provider.dart';
import 'package:mobile/features/triage/presentation/expert_system_screen.dart';

Widget _wrapWithProvider(Widget child, CattleProvider provider) {
  return ChangeNotifierProvider<CattleProvider>.value(
    value: provider,
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: child,
    ),
  );
}

void main() {
  setUp(() {
    LocalDbHelper.instance.resetInMemoryForTest();
  });

  group('User Acceptance Testing (UAT) E2E Flows', () {
    testWidgets('UAT-01: Kandang Beranda, Header Semua Sapi (5), & Semua Daftar Sapi', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final prov = CattleProvider();
      final sw = Stopwatch()..start();
      await tester.pumpWidget(_wrapWithProvider(const MainNavigationScreen(), prov));
      await tester.pump(const Duration(milliseconds: 100));
      sw.stop();
      debugPrint('[BENCH] UAT-01_MainNav_FirstRender_ms=${sw.elapsedMilliseconds}');

      expect(find.text('Tele-Vet Madura'), findsWidgets);
      expect(find.text('Semua Sapi (5)'), findsWidgets);
      expect(find.text('Isi Kandang'), findsOneWidget);
      expect(find.text('Foto & Tambah Sapi Baru'), findsOneWidget);
      expect(find.text('Sapi Karapan Jalu'), findsWidgets);

      // Buka Semua Daftar Sapi
      final swAll = Stopwatch()..start();
      await tester.tap(find.text('Semua Sapi (5)').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      swAll.stop();
      debugPrint('[BENCH] UAT-01_AllCattleList_Open_ms=${swAll.elapsedMilliseconds}');

      expect(find.text('Semua Daftar Sapi'), findsOneWidget);
      expect(find.text('Total 5 Ekor Terdaftar di Kandang'), findsOneWidget);
      expect(find.text('Semua (5)'), findsOneWidget);

      // Cek filter "Perlu Perhatian"
      await tester.tap(find.textContaining('Perlu Perhatian').first);
      await tester.pump();
      expect(
        find.descendant(
          of: find.byType(AllCattleListScreen),
          matching: find.text('Sapi Sonok Melati'),
        ),
        findsOneWidget,
      );
      debugPrint('[UAT] UAT-01=PASS');
    });

    testWidgets('UAT-02: CattleDetailModal menampilkan seluruh data diri, SNI, & AI', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final prov = CattleProvider();
      await tester.pumpWidget(
        _wrapWithProvider(DashboardScreen(onNavigateTab: (_, [_]) {}), prov),
      );
      await tester.pump(const Duration(milliseconds: 100));

      final swDetail = Stopwatch()..start();
      await tester.tap(find.text('Data Lengkap & Prediksi').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      swDetail.stop();
      debugPrint('[BENCH] UAT-02_CattleDetailModal_Open_ms=${swDetail.elapsedMilliseconds}');

      expect(find.textContaining('SNI 7651-2:2020'), findsWidgets);
      expect(find.textContaining('HASIL PREDIKSI'), findsWidgets);
      debugPrint('[UAT] UAT-02=PASS');
    });

    testWidgets('UAT-03: Penambahan sapi baru tersinkron langsung ke Semua Tab (5 -> 6)', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final prov = CattleProvider();
      await tester.pumpWidget(_wrapWithProvider(const MainNavigationScreen(), prov));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('Semua Sapi (5)'), findsWidgets);

      final swSave = Stopwatch()..start();
      await prov.addCattle(
        CattleModel(
          tagNumber: 'MDR-UAT-006',
          name: 'Sapi Jokotole Uji',
          category: 'Sapi Karapan',
          initialWeight: 355,
          chestGirth: 171,
          bodyLength: 146,
          entryAgeMonths: 24,
          gender: 'Jantan',
          feedType: AppConstants.feedTypes.first,
          dailyFeedAmount: 19,
          feedFrequency: 3,
          healthCondition: 'Sehat & Aktif',
          vaccinationStatus: AppConstants.vaccinationStatus.first,
          targetWeight: 460,
          predictedAdg: 0.88,
          daysToHarvest: 65,
        ),
      );
      await tester.pump();
      swSave.stop();
      debugPrint('[BENCH] UAT-03_AddCattle_ProviderSync_ms=${swSave.elapsedMilliseconds}');

      // Verifikasi seluruh 4 tab menampilkan "Semua Sapi (6)" saat dibuka
      expect(find.text('Semua Sapi (6)'), findsOneWidget);
      expect(find.text('Sapi Jokotole Uji'), findsWidgets);

      for (final tabLabel in ['Panen', 'Penyakit', 'Mantri Vet']) {
        await tester.tap(find.text(tabLabel));
        await tester.pump();
        expect(find.text('Semua Sapi (6)'), findsOneWidget);
      }
      debugPrint('[UAT] UAT-03=PASS');
    });

    testWidgets('UAT-04: Tab Panen - Pilih dari Kandang memuat kartu sapi terpilih & picker', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final prov = CattleProvider();
      await tester.pumpWidget(
        _wrapWithProvider(PredictionFormScreen(onNavigateTab: (_, [_]) {}), prov),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Input Sapi Baru (Bersih)'), findsOneWidget);
      expect(find.text('Pilih dari Kandang'), findsOneWidget);
      expect(find.text('1. IDENTITAS TERNAK BARU'), findsOneWidget);

      final swPicker = Stopwatch()..start();
      await tester.tap(find.text('Pilih dari Kandang'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      swPicker.stop();
      debugPrint('[BENCH] UAT-04_Panen_CattlePickerOpen_ms=${swPicker.elapsedMilliseconds}');

      expect(find.textContaining('Pilih Sapi dari Kandang'), findsOneWidget);
      expect(find.text('Sapi Bima'), findsOneWidget);

      await tester.tap(find.text('Sapi Bima').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('1. IDENTITAS SAPI KANDANG'), findsOneWidget);
      expect(find.textContaining('SAPI KANDANG TERPILIH'), findsOneWidget);

      final calcBtn = find.text('HITUNG HARI PANEN ENSEMBLE AI');
      await tester.ensureVisible(calcBtn);
      await tester.pump();
      final swInf = Stopwatch()..start();
      await tester.tap(calcBtn);
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 600));
      swInf.stop();
      debugPrint('[BENCH] UAT-04_Panen_FullInferenceFlow_ms=${swInf.elapsedMilliseconds}');
      expect(find.text('HASIL ESTIMASI ENSEMBLE AI'), findsOneWidget);
      debugPrint('[UAT] UAT-04=PASS');
    });

    testWidgets('UAT-05: Tab Penyakit - Certainty Factor Triase PMK/Bloat & Sinkronisasi Medis', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final prov = CattleProvider();
      await tester.pumpWidget(
        _wrapWithProvider(ExpertSystemScreen(onNavigateTab: (_, [_]) {}), prov),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Cek Sakit & Obat Sapi'), findsOneWidget);
      expect(find.text('Data Lengkap & Prediksi'), findsOneWidget);

      // Pilih gejala PMK untuk menguji rule R-001
      final pmkFinder = find.textContaining('Air Liur Berbusa');
      await tester.ensureVisible(pmkFinder);
      await tester.pump();
      final swCf = Stopwatch()..start();
      await tester.tap(pmkFinder);
      await tester.pump();
      swCf.stop();
      debugPrint('[BENCH] UAT-05_ExpertSystem_ToggleRule_ms=${swCf.elapsedMilliseconds}');

      expect(find.textContaining('DARURAT: Suspek PMK'), findsOneWidget);
      expect(find.textContaining('Rule R-001'), findsWidgets);

      // Simpan rekam medis & verifikasi sinkronisasi ke CattleProvider
      await prov.saveHealthRecord(
        cattleTag: 'MDR-2024-004',
        cattleName: 'Sapi Sonok Melati',
        diagnosis: 'Suspek PMK (Penyakit Mulut dan Kuku)',
        cfScore: 0.94,
        symptoms: const ['Hipersalivasi / Lepuh Mulut-Kuku'],
        medication: 'Analgesik Antipiretik + Vitamin ADE',
      );
      await tester.pump();

      expect(prov.activeConsultTag, equals('MDR-2024-004'));
      expect(prov.activeConsultTopic, contains('Suspek PMK'));
      debugPrint('[UAT] UAT-05=PASS');
    });

    testWidgets('UAT-06: Tab Mantri Vet - Resep Digital, Channel WhatsApp, & Pasien Dinamis', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final prov = CattleProvider();
      prov.setConsultationContext(
        name: 'Sapi Pejantan Perkasa',
        tag: 'MDR-2023-089',
        topic: 'Evaluasi H-12 Panen',
      );

      final swConsult = Stopwatch()..start();
      await tester.pumpWidget(
        _wrapWithProvider(ConsultationScreen(onNavigateTab: (_, [_]) {}), prov),
      );
      await tester.pump(const Duration(milliseconds: 100));
      swConsult.stop();
      debugPrint('[BENCH] UAT-06_Consultation_Render_ms=${swConsult.elapsedMilliseconds}');

      expect(find.textContaining('PASIEN AKTIF'), findsOneWidget);
      expect(find.textContaining('Sapi Pejantan Perkasa'), findsWidgets);
      expect(find.text('RESEP DIGITAL RESMI'), findsOneWidget);

      // Switch ke WhatsApp channel
      await tester.tap(find.text('Chat via WhatsApp'));
      await tester.pump();
      expect(find.text('BUKA WHATSAPP & KIRIM KE DOKTER'), findsOneWidget);
      expect(find.textContaining('MDR-2023-089'), findsWidgets);
      debugPrint('[UAT] UAT-06=PASS');
    });

    testWidgets('UAT-07: HistoryWeightLogScreen - Profil terpadu & update log timbangan', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1280, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final prov = CattleProvider();
      final swHist = Stopwatch()..start();
      await tester.pumpWidget(
        _wrapWithProvider(const HistoryWeightLogScreen(initialTag: '#MD-042'), prov),
      );
      await tester.pump(const Duration(milliseconds: 100));
      swHist.stop();
      debugPrint('[BENCH] UAT-07_HistoryScreen_Render_ms=${swHist.elapsedMilliseconds}');

      expect(find.text('Riwayat Timbang & Bobot'), findsOneWidget);
      expect(find.text('Sapi Bima'), findsOneWidget);
      expect(find.text('Detail Lengkap'), findsOneWidget);

      await prov.addWeightLog(
        cattleTag: '#MD-042',
        chestGirth: 175,
        bodyLength: 149,
        recordedWeight: 372,
        adg: 0.85,
      );
      await tester.pump();
      expect(find.textContaining('372 kg'), findsWidgets);
      debugPrint('[UAT] UAT-07=PASS');
    });
  });

  group('Mobile Domain & Scaling Performance Benchmarks', () {
    test('PERF-01: MaduraCattleScience (Morphometrics + SNI + Gompertz + IOFC) 1000 iterasi', () {
      const iterations = 1000;
      final sw = Stopwatch()..start();
      for (int i = 0; i < iterations; i++) {
        final ld = 155.0 + (i % 35);
        final pb = 132.0 + (i % 25);
        final est = MaduraCattleScience.estimateWeightFromMorphometrics(
          chestGirthCm: ld,
          bodyLengthCm: pb,
          ageMonths: 20 + (i % 16),
          gender: i.isEven ? 'Jantan' : 'Betina',
          category: 'Sapi Penggemukan',
        );
        MaduraCattleScience.evaluateSni7651Grade(
          chestGirthCm: ld,
          ageMonths: 20 + (i % 16),
          gender: i.isEven ? 'Jantan' : 'Betina',
        );
        MaduraCattleScience.generateGompertzCurve(
          initialWeight: est.calibratedWeightKg,
          targetWeight: 450.0,
          daysToHarvest: 60,
        );
        MaduraCattleScience.calculateEconomicProjection(
          initialWeight: est.calibratedWeightKg,
          targetWeight: 450.0,
          daysToHarvest: 60,
          feedType: AppConstants.feedTypes.first,
          dailyFeedAmount: 18.0,
          hasConcentrate: true,
          hasMolasses: true,
        );
      }
      sw.stop();
      final totalUs = sw.elapsedMicroseconds;
      final avgUs = totalUs / iterations;
      debugPrint(
        '[BENCH] PERF-01_Science1000_total_ms=${(totalUs / 1000.0).toStringAsFixed(3)} avg_us=${avgUs.toStringAsFixed(2)}',
      );
      expect(totalUs, lessThan(5000000));
    });

    test('PERF-02: CattleDetailRecord.buildMergedList scaling (5, 100, 1000 records)', () {
      for (final count in [5, 100, 1000]) {
        final list = List.generate(
          count,
          (i) => CattleModel(
            tagNumber: 'MDR-SCALE-$i',
            name: 'Sapi Uji $i',
            category: 'Sapi Penggemukan',
            initialWeight: 280 + (i % 120).toDouble(),
            chestGirth: 158,
            bodyLength: 135,
            entryAgeMonths: 20,
            gender: i.isEven ? 'Jantan' : 'Betina',
            feedType: AppConstants.feedTypes.first,
            dailyFeedAmount: 16,
            feedFrequency: 2,
            healthCondition: 'Sehat & Aktif',
            vaccinationStatus: AppConstants.vaccinationStatus.first,
            targetWeight: 420,
            predictedAdg: 0.78,
            daysToHarvest: 75,
          ),
        );

        final sw = Stopwatch()..start();
        final merged = CattleDetailRecord.buildMergedList(list);
        sw.stop();
        debugPrint(
          '[BENCH] PERF-02_Merge_${count}_total=${merged.length}_us=${sw.elapsedMicroseconds}',
        );
        expect(merged.length, equals(count + 5));
      }
    });
  });
}

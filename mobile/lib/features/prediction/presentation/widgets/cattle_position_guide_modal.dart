import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

/// Modal Panduan SOP Posisi Sapi Saat Pengukuran Pita Meteran & Pengambilan Foto Moncong
/// Menggunakan gaya Bootstrap 5 & Figma Stitch Design Tokens.
class CattlePositionGuideModal {
  static void show(
    BuildContext context, {
    int initialTab = 0, // 0 = Posisi Ukur Pita LD/PB, 1 = Posisi Foto Moncong & Samping
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceWarm,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _PositionGuideSheet(initialTab: initialTab),
    );
  }
}

class _PositionGuideSheet extends StatefulWidget {
  final int initialTab;
  const _PositionGuideSheet({required this.initialTab});

  @override
  State<_PositionGuideSheet> createState() => _PositionGuideSheetState();
}

class _PositionGuideSheetState extends State<_PositionGuideSheet> {
  late int _activeTab;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.55,
        maxChildSize: 0.94,
        expand: false,
        builder: (_, scrollController) {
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
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryKit,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.straighten_rounded, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 10),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SOP Posisi Sapi Saat Input Data',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.onSurfaceWarm,
                              ),
                            ),
                            Text(
                              'Standar SNI 7651-2:2020 & Biometrik Non-Invasif',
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
                      icon: const Icon(Icons.close_rounded, color: AppColors.onSurfaceWarm),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              // Bootstrap Nav-Pills
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderEarthenware),
                  ),
                  child: Row(
                    children: [
                      _buildTabButton(0, Icons.straighten_rounded, 'Ukur Pita (LD & PB)'),
                      _buildTabButton(1, Icons.photo_camera_rounded, 'Foto Moncong & Profil'),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: _activeTab == 0 ? _buildTapeGuide() : _buildPhotoGuide(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTabButton(int index, IconData icon, String label) {
    final isSelected = _activeTab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _activeTab = index),
        borderRadius: BorderRadius.circular(9),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryKit : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: isSelected ? Colors.white : AppColors.onSurfaceVariantWarm),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : AppColors.onSurfaceWarm,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildTapeGuide() {
    return [
      ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderEarthenware),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 150,
                width: double.infinity,
                child: Image.asset(
                  'assets/images/validasi_samping.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.surfaceContainer,
                    child: const Icon(Icons.pets_rounded, size: 48, color: AppColors.primaryKit),
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                color: AppColors.surfaceContainerLow,
                child: const Text(
                  'Contoh Posisi Berdiri Tegak Seimbang (Stands Square): 4 kaki menapak rata di lantai datar, kepala menghadap lurus natural.',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.onSurfaceWarm),
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      _buildStepCard(
        badge: '1',
        title: 'Lantai Datar & Sapi Berdiri Tegak (Stands Square)',
        desc: 'Pastikan sapi berdiri tenang di lantai semen/tanah rata. Keempat kaki menapak seimbang tanpa menyilang, kepala tidak menunduk makan atau mendongak ditarik tali.',
        color: AppColors.primaryKit,
      ),
      _buildStepCard(
        badge: '2',
        title: 'Cara Ukur Lingkar Dada (LD)',
        desc: 'Lilitkan pita ukur non-elastis tegak lurus melingkari dada tepat di belakang punuk dan siku kaki depan. Pita pas menempel kulit, tidak melintir & tidak terlalu longgar.',
        color: AppColors.secondaryKit,
      ),
      _buildStepCard(
        badge: '3',
        title: 'Cara Ukur Panjang Badan (PB)',
        desc: 'Tarik garis lurus mendatar dari tonjolan persendian bahu depan ke ujung tulang duduk pantat belakang (pin bone). Jangan mengikuti lengkungan perut yang buncit.',
        color: AppColors.tertiaryKit,
      ),
      _buildStepCard(
        badge: '!',
        title: 'Hindari Posisi Ini Saat Mengukur',
        desc: 'Jangan mengukur saat sapi rebah/tiduran, menunduk makan di palungan, atau berdiri di tanah miring karena dapat membuat estimasi bobot meleset >10%.',
        color: AppColors.errorKit,
        isWarning: true,
      ),
    ];
  }

  List<Widget> _buildPhotoGuide() {
    return [
      ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderEarthenware),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 150,
                width: double.infinity,
                child: Image.asset(
                  'assets/images/validasi_punggung.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: AppColors.surfaceContainer,
                    child: const Icon(Icons.camera_alt_rounded, size: 48, color: AppColors.primaryKit),
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                color: AppColors.surfaceContainerLow,
                child: const Text(
                  'Panduan Sudut Foto: Lurus frontal 0° untuk biometrik moncong, dan tegak lurus 90° untuk foto profil samping sapi.',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.onSurfaceWarm),
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      _buildStepCard(
        badge: 'A',
        title: 'Foto Biometrik Moncong (Non-Invasif)',
        desc: 'Pegang kepala sapi sebentar agar tenang. Foto lurus dari depan hidung jarak 25–40 cm. Bersihkan kotoran/pakan basah agar pola kerutan kulit hidung tajam & tidak blur.',
        color: AppColors.primaryKit,
      ),
      _buildStepCard(
        badge: 'B',
        title: 'Foto Profil Tampak Samping (Side View)',
        desc: 'Ambil gambar tegak lurus 90° dari samping kandang dengan tinggi kamera sejajar dada sapi (jarak 2–3 meter) agar seluruh badan dari kepala hingga ekor terlihat utuh.',
        color: AppColors.tertiaryKit,
      ),
      _buildStepCard(
        badge: '!',
        title: 'Pencahayaan & Anti-Blur',
        desc: 'Hindari memotret melawan sinar matahari langsung (silau/backlit) dan tunggu sapi berhenti menggeleng sebelum memotret (Khalifa & Abdultawab, 2026).',
        color: AppColors.errorKit,
        isWarning: true,
      ),
    ];
  }

  Widget _buildStepCard({
    required String badge,
    required String title,
    required String desc,
    required Color color,
    bool isWarning = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isWarning ? AppColors.errorContainerKit.withOpacity(0.45) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isWarning ? AppColors.errorKit.withOpacity(0.4) : AppColors.borderEarthenware,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(
              badge,
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isWarning ? AppColors.onErrorContainerKit : AppColors.onSurfaceWarm,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 11.5,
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
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/masuk_pemilik_ternak_screen.dart';
import '../../../prediction/providers/cattle_provider.dart';
import '../all_cattle_list_screen.dart';
import 'cattle_detail_modal.dart';

/// Top AppBar terpadu untuk seluruh tab utama (Kandang, Panen, Penyakit, Mantri Vet).
/// Menampilkan branding, tombol "Semua Sapi (X)" menuju AllCattleListScreen,
/// serta avatar profil Pak Salam secara sinkron di seluruh halaman.
class TeleVetTopHeader extends StatelessWidget {
  final Function(int, [String?])? onNavigateTab;

  const TeleVetTopHeader({
    super.key,
    this.onNavigateTab,
  });

  void _openAllCattleDirectory(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AllCattleListScreen(
          onNavigateTab: onNavigateTab,
        ),
      ),
    );
  }

  void _showFarmerProfileDialog(BuildContext context, int totalCount) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.account_circle_rounded, color: AppColors.primaryKit),
            SizedBox(width: 8),
            Text(
              'Profil Peternak',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Nama: Pak Salam', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('Kandang: Desa Guluk-Guluk, Sumenep'),
            const SizedBox(height: 4),
            const Text('Status: Mitra Binaan Dinas Peternakan Sumenep'),
            const SizedBox(height: 4),
            Text('Total Populasi Terdaftar: $totalCount Ekor'),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MasukPemilikTernakScreen()),
              );
            },
            icon: const Icon(Icons.login_rounded, size: 16, color: AppColors.primaryKit),
            label: const Text(
              'Masuk / Ganti Akun',
              style: TextStyle(color: AppColors.primaryKit, fontWeight: FontWeight.bold),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Tutup',
              style: TextStyle(color: AppColors.onSurfaceVariantWarm),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int totalCount = CattleDetailRecord.buildMergedList(const []).length;
    try {
      final savedCattle = context.watch<CattleProvider>().cattleList;
      totalCount = CattleDetailRecord.buildMergedList(savedCattle).length;
    } catch (_) {}

    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        border: Border(
          bottom: BorderSide(color: AppColors.borderEarthenware, width: 1.0),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x0F2A170F),
            blurRadius: 8,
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
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.borderEarthenware),
                ),
                child: const Icon(
                  Icons.agriculture_rounded,
                  color: AppColors.secondaryKit,
                  size: 24,
                ),
              ),
              const SizedBox(width: 10),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tele-Vet Madura',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondaryKit,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.tertiaryContainerKit,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.tertiaryFixedKit,
                            width: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Text(
                        'Kandang Desa Aktif',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.onSurfaceVariantWarm,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          Row(
            children: [
              Tooltip(
                message: 'Semua Daftar Sapi & Identitas ($totalCount Ekor)',
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _openAllCattleDirectory(context),
                  child: Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.borderEarthenware),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.format_list_bulleted_rounded,
                          color: AppColors.primaryKit,
                          size: 19,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Semua Sapi ($totalCount)',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryKit,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _showFarmerProfileDialog(context, totalCount),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryKit,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

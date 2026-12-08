import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/url_launcher_helper.dart';
import '../../../prediction/providers/cattle_provider.dart';

class ConsultationChoiceModal {
  static void show(
    BuildContext context, {
    required String cattleName,
    required String cattleTag,
    String? symptomsOrTopic,
    Function(int, [String?])? onNavigateTab,
  }) {
    final defaultTopic = symptomsOrTopic ?? 'Pemeriksaan rutin & evaluasi nutrisi pakan';
    final waMessage =
        'Assalamu alaikum drh. Siti Rahayu, saya peternak binaan Tele-Vet Madura.\n\n'
        'Saya ingin berkonsultasi mengenai sapi saya:\n'
        '• Nama Sapi: $cattleName\n'
        '• ID Moncong: $cattleTag\n'
        '• Keluhan/Topik: $defaultTopic\n\n'
        'Mohon petunjuk penanganan atau jadwal kunjungan mantri ke kandang kami. Terima kasih.';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Sheet
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryContainerKit.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.support_agent_rounded, color: AppColors.secondaryKit, size: 22),
                        ),
                        const SizedBox(width: 10),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pilih Jalur Konsultasi',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.onSurfaceWarm,
                              ),
                            ),
                            Text(
                              'Mantri Desa & Dokter Hewan Sumenep',
                              style: TextStyle(fontSize: 11, color: AppColors.onSurfaceVariantWarm),
                            ),
                          ],
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Pasien Info Banner
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderEarthenware),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.pets_rounded, size: 18, color: AppColors.primaryKit),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Pasien: $cattleName ($cattleTag) • $defaultTopic',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onSurfaceWarm,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // PILIHAN 1: CHAT LANGSUNG DI APLIKASI
                InkWell(
                  onTap: () {
                    try {
                      context.read<CattleProvider>().setConsultationContext(
                            name: cattleName,
                            tag: cattleTag,
                            topic: defaultTopic,
                          );
                    } catch (_) {}
                    Navigator.pop(ctx);
                    if (onNavigateTab != null) {
                      onNavigateTab(3, cattleTag); // Pindah ke Tab Mantri Vet (index 3)
                    }
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.primaryKit, width: 1.5),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0C2A170F),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: AppColors.primaryKit.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.forum_rounded, color: AppColors.primaryKit, size: 26),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '1. Chat Langsung di Aplikasi',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryKit,
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    '• Interaktif',
                                    style: TextStyle(fontSize: 11, color: AppColors.tertiaryKit, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Resep obat barcode digital, pesan suara dokter 45 detik, rekam medis terpadu.',
                                style: TextStyle(fontSize: 11, color: AppColors.onSurfaceVariantWarm),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.primaryKit),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // PILIHAN 2: CHAT MELALUI WHATSAPP
                InkWell(
                  onTap: () {
                    Navigator.pop(ctx);
                    UrlHelper.openWhatsApp(
                      phone: '081234567890',
                      message: waMessage,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Row(
                          children: [
                            Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                            SizedBox(width: 8),
                            Expanded(child: Text('Membuka WhatsApp drh. Siti Rahayu (+62 812-3456-7890)...')),
                          ],
                        ),
                        backgroundColor: const Color(0xFF25D366),
                        behavior: SnackBarBehavior.floating,
                        action: SnackBarAction(
                          label: 'Salin Teks',
                          textColor: Colors.white,
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: waMessage));
                          },
                        ),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4), // Warm light green
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF25D366), width: 1.5),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0C25D366),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: const Color(0xFF25D366),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.chat_rounded, color: Colors.white, size: 26),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '2. Chat Melalui WhatsApp',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF1E7E34),
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    '• WA Resmi',
                                    style: TextStyle(fontSize: 11, color: Color(0xFF25D366), fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                              SizedBox(height: 3),
                              Text(
                                'drh. Siti Rahayu (0812-3456-7890). Kirim foto langsung & konsultasi di luar jam kerja.',
                                style: TextStyle(fontSize: 11, color: AppColors.onSurfaceVariantWarm),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.open_in_new_rounded, size: 18, color: Color(0xFF25D366)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ),
          ),
        );
      },
    );
  }
}

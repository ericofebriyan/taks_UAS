import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/url_launcher_helper.dart';
import '../../dashboard/presentation/widgets/cattle_detail_modal.dart';
import '../../dashboard/presentation/widgets/cattle_photo_image.dart';
import '../../dashboard/presentation/widgets/cattle_picker_modal.dart';
import '../../dashboard/presentation/widgets/tele_vet_top_header.dart';
import '../../history/presentation/history_weight_log_screen.dart';
import '../../prediction/providers/cattle_provider.dart';

class ConsultationScreen extends StatefulWidget {
  final String? initialTag;
  final String? cattleTag;
  final String? cattleName;
  final String? consultationTopic;
  final Function(int, [String?])? onNavigateTab;

  const ConsultationScreen({
    super.key,
    this.initialTag,
    this.cattleTag,
    this.cattleName,
    this.consultationTopic,
    this.onNavigateTab,
  });

  @override
  State<ConsultationScreen> createState() => _ConsultationScreenState();
}

class _ConsultationScreenState extends State<ConsultationScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Voice note player state
  bool _isPlayingAudio = false;
  int _audioSeconds = 0;
  Timer? _audioTimer;

  // Jalur Konsultasi: 0 = Chat di Aplikasi, 1 = Chat via WhatsApp
  int _selectedChannel = 0;

  CattleDetailRecord? _findActiveRecord(BuildContext context, {bool listen = false}) {
    try {
      final provider = Provider.of<CattleProvider>(context, listen: listen);
      final targetTag = provider.activeConsultTag.isNotEmpty
          ? provider.activeConsultTag
          : (widget.cattleTag ?? widget.initialTag ?? 'MDR-2024-004');
      final norm = targetTag.replaceAll('#', '').trim().toUpperCase();
      final list = CattleDetailRecord.buildMergedList(provider.cattleList);
      final found = list.where(
        (r) => r.tag.replaceAll('#', '').trim().toUpperCase().contains(norm),
      );
      return found.isNotEmpty ? found.first : (list.isNotEmpty ? list.first : null);
    } catch (_) {
      final list = CattleDetailRecord.buildMergedList(const []);
      return list.isNotEmpty ? list.first : null;
    }
  }

  Map<String, String> _resolveActiveContext(BuildContext context, {bool listen = false}) {
    String name = widget.cattleName ?? 'Si Melati';
    String tag = widget.cattleTag ?? widget.initialTag ?? 'MDR-2024-004';
    String topic = widget.consultationTopic ?? 'Mencret & Nafsu Turun';

    try {
      final provider = Provider.of<CattleProvider>(context, listen: listen);
      if (provider.activeConsultTag.isNotEmpty) {
        name = provider.activeConsultName;
        tag = provider.activeConsultTag;
        topic = provider.activeConsultTopic;
      }
      final record = _findActiveRecord(context, listen: false);
      if (record != null) {
        name = record.name;
        tag = record.tag;
      }
    } catch (_) {}

    return {'name': name, 'tag': tag, 'topic': topic};
  }

  void _showPatientCattlePicker() {
    final prov = context.read<CattleProvider>();
    final currentTag = _resolveActiveContext(context)['tag']!;
    CattlePickerModal.show(
      context,
      title: 'Pilih Pasien Konsultasi',
      selectedTag: currentTag,
      onNavigateTab: widget.onNavigateTab,
      onSelected: (r) {
        final hr = prov.latestHealthRecordForTag(r.tag);
        final topicText = hr != null
            ? '${hr['diagnosis']} (CF: ${((hr['cf_score'] as num?)?.toDouble() ?? 0.0).toStringAsFixed(2)})'
            : (r.needsAttention
                ? r.healthCondition
                : 'Evaluasi ${r.category} (${r.daysToHarvest} Hr Panen)');
        prov.setConsultationContext(
          name: r.name,
          tag: r.tag,
          topic: topicText,
        );
      },
    );
  }

  void _openWhatsAppDirect() {
    final active = _resolveActiveContext(context);
    final cattleName = active['name']!;
    final cattleTag = active['tag']!;
    final cattleTopic = active['topic']!;
    final waMessage =
        'Assalamu alaikum drh. Siti Rahayu, saya peternak binaan Tele-Vet Madura.\n\n'
        'Saya ingin berkonsultasi mengenai sapi saya:\n'
        '• Nama Sapi: $cattleName\n'
        '• ID Moncong: $cattleTag\n'
        '• Keluhan/Topik: $cattleTopic\n\n'
        'Mohon petunjuk penanganan atau jadwal kunjungan mantri ke kandang kami. Terima kasih.';

    UrlHelper.openWhatsApp(
      phone: '081234567890',
      message: waMessage,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Expanded(child: Text('Membuka WhatsApp drh. Siti Rahayu (+62 812-3456-7890)...')),
          ],
        ),
        backgroundColor: Color(0xFF25D366),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Chat message list
  final List<Map<String, dynamic>> _messages = [
    {
      'sender': 'doctor',
      'type': 'text',
      'isWelcome': true,
      'text':
          'Assalamu alaikum Pak Salam. Saya sudah menerima data sapi Anda. Jangan ragu konsultasi pakan atau gejala sakit ya.',
      'time': '09:15 WIB',
    },
    {
      'sender': 'farmer',
      'type': 'text',
      'text': 'Waalaikumsalam Bu Dokter. Obatnya apa ya bu yang bagus di toko ternak dekat pasar?',
      'time': '09:18 WIB',
    },
    {
      'sender': 'doctor',
      'type': 'prescription',
      'time': '09:20 WIB',
    },
    {
      'sender': 'doctor',
      'type': 'voice',
      'time': '09:22 WIB',
    },
  ];

  @override
  void dispose() {
    _audioTimer?.cancel();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _togglePlayAudio() {
    setState(() {
      _isPlayingAudio = !_isPlayingAudio;
    });

    if (_isPlayingAudio) {
      _audioTimer?.cancel();
      _audioTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_audioSeconds >= 45) {
          timer.cancel();
          setState(() {
            _isPlayingAudio = false;
            _audioSeconds = 0;
          });
        } else {
          setState(() {
            _audioSeconds++;
          });
        }
      });
    } else {
      _audioTimer?.cancel();
    }
  }

  void _sendMessage([String? presetText]) {
    final text = presetText ?? _textController.text.trim();
    if (text.isEmpty) return;

    final now = DateTime.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} WIB';

    setState(() {
      _messages.add({
        'sender': 'farmer',
        'type': 'text',
        'text': text,
        'time': timeStr,
      });
      _textController.clear();
    });

    // Auto scroll down
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });

    // Simulated doctor response after 2 seconds
    final activeSnap = _resolveActiveContext(context);
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() {
        _messages.add({
          'sender': 'doctor',
          'type': 'text',
          'text':
              'Baik Pak Salam, catatan untuk ${activeSnap['name']} (${activeSnap['tag']}) sudah saya terima. Pantau pakan serta kondisi kandang agar tetap kering dan bersih ya.',
          'time': timeStr,
        });
      });
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    });
  }

  void _showPrescriptionDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.qr_code_scanner_rounded, color: AppColors.tertiaryKit, size: 28),
            SizedBox(width: 8),
            Text('Barcode Tebus Obat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Tunjukkan kode barcode ini ke kasir Koperasi Ternak / Apotek Hewan Sumenep:',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.onSurfaceVariantWarm),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderEarthenware),
              ),
              child: Column(
                children: [
                  CustomPaint(
                    size: const Size(220, 50),
                    painter: _BarcodePainter(),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'RSP-SMN-8841',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                      color: AppColors.onSurfaceWarm,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Resep ini telah diverifikasi & ditandatangani secara digital oleh Dinas Ketahanan Pangan & Peternakan.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: AppColors.tertiaryKit, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryKit)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceWarm,
      body: SafeArea(
        child: Column(
          children: [
            TeleVetTopHeader(onNavigateTab: widget.onNavigateTab),
            Expanded(
              child: ListView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                children: [
                  _buildHeaderKontakDokter(),
                  const SizedBox(height: 10),
                  _buildChannelSelector(),
                  const SizedBox(height: 12),
                  if (_selectedChannel == 0) ...[
                    _buildKartuKonteksSapi(),
                    const SizedBox(height: 14),
                    _buildDateDivider(),
                    const SizedBox(height: 14),

                    // Messages Area
                    for (final msg in _messages) ...[
                      if (msg['type'] == 'text')
                        _buildTextMessage(msg)
                      else if (msg['type'] == 'prescription')
                        _buildPrescriptionCard(msg)
                      else if (msg['type'] == 'voice')
                        _buildVoiceNoteCard(msg),
                      const SizedBox(height: 12),
                    ],

                    const SizedBox(height: 6),
                    _buildQuickReplyChips(),
                    const SizedBox(height: 12),
                    _buildEducationTip(),
                  ] else ...[
                    _buildWhatsAppConsultationHub(),
                  ],
                  const SizedBox(height: 16),
                ],
              ),
            ),
            if (_selectedChannel == 0) _buildBottomInputBar(),
          ],
        ),
      ),
    );
  }

  // ============================================================================
  // WIDGET BUILDERS
  // ============================================================================

  Widget _buildHeaderKontakDokter() {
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Image.network(
                      'https://lh3.googleusercontent.com/aida-public/AB6AXuC_NXh0bd6VgsnS7_8sHlm_PTuHCCw6dOVl7vQ_6p-GyTOaL9KR7JQg2Y-BnRmd4UyPuLNRo3rW2jEHoFeV2QAwhEjN2H0C2QbiV4IvXZ_0V31aNGr-MxtPyrqtFhp8q_BNGZtxbThoB0BMMERVqIyn587rRpyzXrUKzjPIHckvK2t_81mapZCW8dZmlepxh51XjhvkCsmMF_K0sD-iRzSzmW_EhXyZME28aWU_WHUw',
                      width: 54,
                      height: 54,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 54,
                        height: 54,
                        color: AppColors.surfaceContainer,
                        child: const Icon(Icons.person, color: AppColors.primaryKit),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: AppColors.tertiaryKit,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Text(
                        'drh. Siti Rahayu',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurfaceWarm,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.verified_rounded, size: 16, color: AppColors.secondaryKit),
                    ],
                  ),
                  const Text(
                    'Dokter Hewan Dinas Sumenep',
                    style: TextStyle(fontSize: 12, color: AppColors.onSurfaceVariantWarm),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppColors.tertiaryKit,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Text(
                        'Online • Siaga Membantu',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.tertiaryKit,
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
              // Tombol WhatsApp Langsung
              InkWell(
                onTap: _openWhatsAppDirect,
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Color(0xFFDCFCE7),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.chat_rounded, color: Color(0xFF16A34A), size: 20),
                ),
              ),
              const SizedBox(width: 8),
              // Tombol Panggilan Suara
              InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Menghubungkan panggilan suara langsung ke drh. Siti Rahayu...'),
                      backgroundColor: AppColors.tertiaryKit,
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: AppColors.tertiaryFixedKit,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.call_rounded, color: AppColors.tertiaryKit, size: 22),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Bootstrap Nav-Pills: Pemilihan Jalur Konsultasi (Chat di Aplikasi vs Chat via WhatsApp)
  Widget _buildChannelSelector() {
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
              onTap: () => setState(() => _selectedChannel = 0),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: _selectedChannel == 0 ? AppColors.primaryKit : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.forum_rounded,
                      size: 16,
                      color: _selectedChannel == 0 ? Colors.white : AppColors.onSurfaceVariantWarm,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Chat di Aplikasi',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _selectedChannel == 0 ? Colors.white : AppColors.onSurfaceWarm,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => setState(() => _selectedChannel = 1),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: _selectedChannel == 1 ? const Color(0xFF25D366) : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.chat_rounded,
                      size: 16,
                      color: _selectedChannel == 1 ? Colors.white : const Color(0xFF16A34A),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Chat via WhatsApp',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _selectedChannel == 1 ? Colors.white : AppColors.onSurfaceWarm,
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

  /// Tampilan Khusus Hub Konsultasi WhatsApp Mantri Vet
  Widget _buildWhatsAppConsultationHub() {
    final active = _resolveActiveContext(context, listen: true);
    final cattleName = active['name']!;
    final cattleTag = active['tag']!;
    final cattleTopic = active['topic']!;
    final waMessage =
        'Assalamu alaikum drh. Siti Rahayu, saya peternak binaan Tele-Vet Madura.\n\n'
        'Saya ingin berkonsultasi mengenai sapi saya:\n'
        '• Nama Sapi: $cattleName\n'
        '• ID Moncong: $cattleTag\n'
        '• Topik / Gejala Klinis: $cattleTopic\n\n'
        'Mohon petunjuk penanganan atau jadwal kunjungan mantri ke kandang kami. Terima kasih.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Card Profil WhatsApp Dokter
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF86EFAC)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1025D366),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Color(0xFF25D366),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.chat_rounded, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'WhatsApp Resmi Mantri Vet',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E7E34),
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(Icons.verified, size: 16, color: Color(0xFF25D366)),
                          ],
                        ),
                        SizedBox(height: 2),
                        Text(
                          '+62 812-3456-7890 (drh. Siti Rahayu)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.onSurfaceWarm,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(color: AppColors.borderEarthenware),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildWaBadge(Icons.access_time_rounded, 'Jam Respon', '< 5 Menit'),
                  _buildWaBadge(Icons.emergency_rounded, 'Siaga Kritis', '24 Jam'),
                  _buildWaBadge(Icons.video_camera_front_rounded, 'Video Call', 'Tersedia'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Card Template Pesan WhatsApp Otomatis
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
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
                      Icon(Icons.article_rounded, size: 18, color: AppColors.secondaryKit),
                      SizedBox(width: 6),
                      Text(
                        'Format Pesan Konsultasi Otomatis:',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurfaceWarm,
                        ),
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: waMessage));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Teks format WhatsApp berhasil disalin ke clipboard!'),
                          backgroundColor: Color(0xFF25D366),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(6),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      child: Row(
                        children: [
                          Icon(Icons.copy_rounded, size: 14, color: AppColors.secondaryKit),
                          SizedBox(width: 4),
                          Text(
                            'Salin Pesan',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.secondaryKit,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.borderEarthenware),
                ),
                child: Text(
                  waMessage,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.onSurfaceWarm,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Tombol Buka WhatsApp Sekarang
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () {
                    UrlHelper.openWhatsApp(
                      phone: '081234567890',
                      message: waMessage,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Membuka WhatsApp drh. Siti Rahayu (+62 812-3456-7890)...'),
                        backgroundColor: Color(0xFF25D366),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  icon: const Icon(Icons.chat_rounded, color: Colors.white, size: 20),
                  label: const Text(
                    'BUKA WHATSAPP & KIRIM KE DOKTER',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF25D366),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Tips Panduan Peternak di WhatsApp
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainer,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.borderEarthenware),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.lightbulb_rounded, color: AppColors.primaryKit, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tips Konsultasi Cepat via WhatsApp:',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurfaceWarm,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '1. Kirimkan foto kotoran sapi atau mata sapi yang tampak kusam.\n'
                      '2. Kirim video pendek (10-15 detik) cara berjalan dan pola nafas sapi.\n'
                      '3. Jika darurat malam hari, telepon langsung melalui WhatsApp audio call.',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.onSurfaceVariantWarm.withOpacity(0.9),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWaBadge(IconData icon, String title, String val) {
    return Column(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF16A34A)),
        const SizedBox(height: 3),
        Text(title, style: const TextStyle(fontSize: 10, color: AppColors.onSurfaceVariantWarm)),
        Text(val, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.onSurfaceWarm)),
      ],
    );
  }

  Widget _buildKartuKonteksSapi() {
    final active = _resolveActiveContext(context, listen: true);
    final record = _findActiveRecord(context, listen: true);
    final activeName = active['name']!;
    final activeTag = active['tag']!;
    final activeTopic = active['topic']!;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderEarthenware),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: 42,
                        height: 42,
                        child: CattlePhotoImage(
                          photoUrl: record?.photoUrl,
                          fallbackIconSize: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PASIEN AKTIF • Tag #$activeTag',
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppColors.secondaryKit,
                              letterSpacing: 0.4,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            record != null
                                ? '$activeName (${record.category} • ${record.currentWeightKg.toStringAsFixed(0)} kg)'
                                : '$activeName (Sapi Madura)',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.onSurfaceWarm,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    activeTopic,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSecondaryContainerKit,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _showPatientCattlePicker,
                  icon: const Icon(Icons.sync_rounded, size: 15),
                  label: const Text('Ganti Sapi dari Kandang', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primaryKit,
                    side: const BorderSide(color: AppColors.borderEarthenware),
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              if (record != null) ...[
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () => CattleDetailModal.show(
                    context,
                    record: record,
                    onNavigateTab: widget.onNavigateTab,
                  ),
                  icon: const Icon(Icons.assignment_ind_rounded, size: 15),
                  label: const Text('Detail Sapi', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.secondaryKit,
                    side: const BorderSide(color: AppColors.borderEarthenware),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateDivider() {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Text(
          'Hari ini • Pasar Hewan Sumenep Siaga',
          style: TextStyle(fontSize: 11, color: AppColors.onSurfaceVariantWarm),
        ),
      ),
    );
  }

  Widget _buildTextMessage(Map<String, dynamic> msg) {
    final isFarmer = msg['sender'] == 'farmer';
    String displayText = msg['text'] as String;
    if (msg['isWelcome'] == true) {
      final active = _resolveActiveContext(context, listen: true);
      final record = _findActiveRecord(context, listen: true);
      final bb = record != null ? '${record.currentWeightKg.toStringAsFixed(0)} kg' : '';
      displayText =
          'Assalamu alaikum Pak Salam. Saya sudah lihat data ${active['name']} (${active['tag']}${bb.isNotEmpty ? ", BB $bb" : ""}) terkait: ${active['topic']}. Silakan sampaikan keluhan atau pertanyaan lanjutan di sini.';
    }

    return Align(
      alignment: isFarmer ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isFarmer ? AppColors.secondaryContainerKit : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isFarmer ? 16 : 4),
            bottomRight: Radius.circular(isFarmer ? 4 : 16),
          ),
          border: Border.all(
            color: isFarmer ? AppColors.secondaryContainerKit : AppColors.borderEarthenware,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A2A170F),
              blurRadius: 4,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isFarmer) ...[
              const Row(
                children: [
                  Text(
                    'drh. Siti Rahayu',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.secondaryKit,
                    ),
                  ),
                  SizedBox(width: 4),
                  Text(
                    '• Petugas Resmi',
                    style: TextStyle(fontSize: 10, color: AppColors.onSurfaceVariantWarm),
                  ),
                ],
              ),
              const SizedBox(height: 4),
            ],
            Text(
              displayText,
              style: TextStyle(
                fontSize: 14,
                color: isFarmer ? AppColors.onSecondaryContainerKit : AppColors.onSurfaceWarm,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  msg['time'] as String,
                  style: TextStyle(
                    fontSize: 10,
                    color: isFarmer
                        ? AppColors.onSecondaryContainerKit.withOpacity(0.7)
                        : AppColors.onSurfaceVariantWarm,
                  ),
                ),
                if (isFarmer) ...[
                  const SizedBox(width: 4),
                  const Icon(Icons.done_all_rounded, size: 14, color: AppColors.primaryKit),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrescriptionCard(Map<String, dynamic> msg) {
    final active = _resolveActiveContext(context, listen: true);
    final activeName = active['name']!;
    final activeTag = active['tag']!;
    Map<String, dynamic>? latestHr;
    try {
      latestHr = context.watch<CattleProvider>().latestHealthRecordForTag(activeTag);
    } catch (_) {}

    final medName = latestHr != null
        ? (latestHr['medication'] ?? 'Albendazole 1500 mg').toString()
        : (active['topic']!.toLowerCase().contains('panen')
            ? 'Probiotik Rumen + Mineral Blok Sapi'
            : 'Albendazole 1500 mg');
    final medLabel = latestHr != null
        ? 'Terapi untuk: ${latestHr['diagnosis']}'
        : (active['topic']!.toLowerCase().contains('panen')
            ? 'Suplemen pendukung ADG & efisiensi pakan'
            : 'Sediaan: 1 Bolus / Butir Kunyah Besar');

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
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
          // Header Resep
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.receipt_long_rounded, color: AppColors.secondaryKit, size: 22),
                    SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'RESEP DIGITAL RESMI',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: AppColors.secondaryKit,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Text(
                          'Dinas Ketahanan Pangan & Peternakan',
                          style: TextStyle(fontSize: 9, color: AppColors.onSurfaceVariantWarm),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.tertiaryFixedKit,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.verified_rounded, size: 12, color: AppColors.tertiaryKit),
                      SizedBox(width: 4),
                      Text(
                        'DISETUJUI DOKTER',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: AppColors.onTertiaryFixedVariantKit,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Rincian Pasien
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Nama Ternak:', style: TextStyle(fontSize: 10, color: AppColors.onSurfaceVariantWarm)),
                      Text(
                        '$activeName (#$activeTag)',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.onSurfaceWarm),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Pemilik Sah:', style: TextStyle(fontSize: 10, color: AppColors.onSurfaceVariantWarm)),
                    Text('Pak Salam (Sumenep)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppColors.onSurfaceWarm)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Nama Obat & Aturan Pakai
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.secondaryContainerKit,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.medication_rounded, color: AppColors.onSecondaryContainerKit, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'REKOMENDASI OBAT / SUPLEMEN:',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.secondaryKit),
                    ),
                    Text(
                      medName,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.onSurfaceWarm),
                    ),
                    Text(
                      medLabel,
                      style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariantWarm),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, color: AppColors.secondaryKit, size: 16),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Petunjuk Takaran & Waktu: Cukup berikan 1 butir diminumkan langsung (bisa dicampur sedikit pisang kepok). Ulangi pemakaian 3 bulan lagi.',
                    style: TextStyle(fontSize: 12, color: AppColors.onSurfaceWarm, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Barcode Mockup
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                const Text(
                  'Kode Pengambilan di Koperasi Peternak / Apotek Ternak:',
                  style: TextStyle(fontSize: 10, color: AppColors.onSurfaceVariantWarm),
                ),
                const SizedBox(height: 6),
                CustomPaint(
                  size: const Size(200, 36),
                  painter: _BarcodePainter(),
                ),
                const SizedBox(height: 4),
                const Text(
                  'RSP-SMN-8841',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                    color: AppColors.onSurfaceWarm,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Tombol Tunjukkan Resep
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _showPrescriptionDialog,
              icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
              label: const Text(
                'Tunjukkan Resep Ini ke Toko Ternak',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.tertiaryKit,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                elevation: 1,
              ),
            ),
          ),
          const SizedBox(height: 4),
          const Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Resep terbit 09:20 WIB',
              style: TextStyle(fontSize: 10, color: AppColors.onSurfaceVariantWarm),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceNoteCard(Map<String, dynamic> msg) {
    return Container(
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.9),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
          bottomLeft: Radius.circular(4),
          bottomRight: Radius.circular(16),
        ),
        border: Border.all(color: AppColors.borderEarthenware),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A2A170F),
            blurRadius: 4,
            offset: Offset(0, 1),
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
                  Icon(Icons.mic_rounded, color: AppColors.secondaryKit, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'Pesan Suara drh. Siti Rahayu',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onSurfaceWarm,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.secondaryContainerKit,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Audio 45d',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSecondaryContainerKit,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                InkWell(
                  onTap: _togglePlayAudio,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: _isPlayingAudio ? AppColors.tertiaryKit : AppColors.secondaryKit,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isPlayingAudio ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(16, (i) {
                          final isPassed = (i / 16.0) <= (_audioSeconds / 45.0);
                          final heights = [10.0, 18.0, 24.0, 14.0, 20.0, 28.0, 16.0, 22.0, 12.0, 26.0, 18.0, 14.0, 22.0, 16.0, 10.0, 18.0];
                          return Container(
                            width: 3.5,
                            height: heights[i % heights.length],
                            decoration: BoxDecoration(
                              color: isPassed
                                  ? AppColors.secondaryKit
                                  : AppColors.outlineVariantKit,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '0:${_audioSeconds.toString().padLeft(2, '0')}',
                            style: const TextStyle(fontSize: 10, color: AppColors.onSurfaceVariantWarm),
                          ),
                          const Text(
                            '0:45',
                            style: TextStyle(fontSize: 10, color: AppColors.onSurfaceVariantWarm),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '"Dengarkan penjelasan cara melolohkan obat ke mulut sapi agar tidak tersedak."',
            style: TextStyle(
              fontSize: 11,
              fontStyle: FontStyle.italic,
              color: AppColors.onSurfaceVariantWarm,
            ),
          ),
          const SizedBox(height: 4),
          const Align(
            alignment: Alignment.centerRight,
            child: Text('09:22 WIB', style: TextStyle(fontSize: 10, color: AppColors.onSurfaceVariantWarm)),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickReplyChips() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.bolt_rounded, size: 16, color: AppColors.secondaryKit),
            SizedBox(width: 4),
            Text(
              'Pilihan Balas Cepat Sekali Ketuk:',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.onSurfaceVariantWarm,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              _buildReplyChip(
                icon: Icons.shopping_cart_checkout_rounded,
                text: 'Obat sudah dibeli, Bu',
                onTap: () => _sendMessage('Obat sudah dibeli, Bu. Langsung diminumkan sekarang?'),
              ),
              const SizedBox(width: 8),
              _buildReplyChip(
                icon: Icons.photo_camera_rounded,
                text: 'Kirim foto kotoran sapi',
                onTap: () => _sendMessage('Ini foto kotoran sapi terbaru saya kirimkan.'),
              ),
              const SizedBox(width: 8),
              _buildReplyChip(
                icon: Icons.directions_walk_rounded,
                text: 'Minta mantri datang ke kandang',
                onTap: () => _sendMessage('Mohon bantuannya minta mantri desa datang periksa ke kandang kami.'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReplyChip({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.borderEarthenware),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: AppColors.secondaryKit),
            const SizedBox(width: 6),
            Text(
              text,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurfaceWarm,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEducationTip() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderEarthenware),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_rounded, color: AppColors.secondaryKit, size: 20),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Tips Peternak: Berikan pakan rumput gajah segar setelah Si Melati minum obat cacing. Hubungi dokter bila sapi belum makan besok pagi.',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.onSurfaceVariantWarm,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomInputBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: AppColors.borderEarthenware)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F2A170F),
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.photo_camera_rounded, color: AppColors.onSurfaceVariantWarm),
            tooltip: 'Ambil Foto Sapi',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Membuka kamera foto ternak...')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.mic_rounded, color: AppColors.secondaryKit),
            tooltip: 'Rekam Pesan Suara',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Merekam suara Anda... (Tahan untuk bicara)')),
              );
            },
          ),
          Expanded(
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.borderEarthenware),
              ),
              child: TextField(
                controller: _textController,
                style: const TextStyle(fontSize: 14, color: AppColors.onSurfaceWarm),
                decoration: const InputDecoration(
                  hintText: 'Tulis pesan atau pilih tombol...',
                  hintStyle: TextStyle(fontSize: 13, color: AppColors.onSurfaceVariantWarm),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 11),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.primaryKit,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
              onPressed: () => _sendMessage(),
            ),
          ),
        ],
      ),
    );
  }
}

// Custom painter to draw clean, crisp barcode lines
class _BarcodePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.onSurfaceWarm
      ..style = PaintingStyle.fill;

    final widths = [4, 2, 6, 3, 7, 2, 5, 3, 8, 2, 5, 4, 7, 3, 6, 2, 5, 4, 8, 3, 5, 2, 6, 4, 6];
    final gaps = [3, 2, 4, 2, 3, 4, 2, 3, 2, 4, 3, 2, 4, 2, 3, 2, 4, 3, 2, 4, 2, 3, 2, 3, 2];

    double x = 0;
    for (int i = 0; i < widths.length; i++) {
      final w = widths[i].toDouble() * (size.width / 180);
      final g = gaps[i % gaps.length].toDouble() * (size.width / 180);
      if (x + w <= size.width) {
        canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), paint);
      }
      x += w + g;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

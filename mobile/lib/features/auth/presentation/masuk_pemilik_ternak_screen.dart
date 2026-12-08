import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class MasukPemilikTernakScreen extends StatefulWidget {
  const MasukPemilikTernakScreen({super.key});

  @override
  State<MasukPemilikTernakScreen> createState() => _MasukPemilikTernakScreenState();
}

class _MasukPemilikTernakScreenState extends State<MasukPemilikTernakScreen> {
  final TextEditingController _phoneController = TextEditingController(text: '0812-3456-7890');
  final TextEditingController _pinController = TextEditingController(text: '1234');
  bool _obscurePin = true;
  bool _rememberMe = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    final phone = _phoneController.text.trim();
    final pin = _pinController.text.trim();

    if (phone.isEmpty || pin.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mohon isi nomor HP dan 4 angka PIN rahasia Anda.'),
          backgroundColor: AppColors.errorKit,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Text('Selamat Datang Kembali, Pak Salam! Mengalihkan ke Kandang...'),
          ],
        ),
        backgroundColor: AppColors.tertiaryKit,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceWarm,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.onSurfaceWarm),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            children: [
              // Circular Logo
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryContainerKit,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    width: 74,
                    height: 74,
                    decoration: const BoxDecoration(
                      color: AppColors.primaryKit,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.agriculture_rounded,
                      color: Colors.white,
                      size: 42,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.tertiaryKit,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.verified_rounded, color: Colors.white, size: 16),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Aplikasi Sapi Madura',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurfaceWarm,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Bantu Peternak Rawat & Jual Sapi Lebih Untung',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.onSurfaceVariantWarm,
                ),
              ),
              const SizedBox(height: 20),

              // Form Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.borderEarthenware),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0F2A170F),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Masuk Akun Peternak',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurfaceWarm,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Masukkan nomor HP yang terdaftar untuk melihat sapi Anda',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.onSurfaceVariantWarm,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Phone Input
                    const Row(
                      children: [
                        Icon(Icons.phone_android_rounded, size: 18, color: AppColors.primaryKit),
                        SizedBox(width: 6),
                        Text(
                          'Nomor HP Peternak',
                          style: TextStyle(
                            fontSize: 13,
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
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.onSurfaceWarm,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Contoh: 0812-3456-7890',
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Pastikan nomor aktif untuk terima laporan sapi',
                      style: TextStyle(fontSize: 11, color: AppColors.onSurfaceVariantWarm),
                    ),
                    const SizedBox(height: 16),

                    // PIN Input
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.lock_rounded, size: 18, color: AppColors.primaryKit),
                            SizedBox(width: 6),
                            Text(
                              'PIN Rahasia (4 Angka)',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.onSurfaceWarm,
                              ),
                            ),
                          ],
                        ),
                        InkWell(
                          onTap: () => setState(() => _obscurePin = !_obscurePin),
                          child: Row(
                            children: [
                              Icon(
                                _obscurePin ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                                size: 16,
                                color: AppColors.primaryKit,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _obscurePin ? 'Lihat' : 'Tutup',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryKit,
                                ),
                              ),
                            ],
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
                        controller: _pinController,
                        keyboardType: TextInputType.number,
                        obscureText: _obscurePin,
                        maxLength: 4,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 8,
                          color: AppColors.onSurfaceWarm,
                        ),
                        decoration: const InputDecoration(
                          counterText: '',
                          hintText: '••••',
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Sama seperti PIN ATM desa yang mudah diingat',
                      style: TextStyle(fontSize: 11, color: AppColors.onSurfaceVariantWarm),
                    ),
                    const SizedBox(height: 14),

                    // Remember Me Checkbox
                    InkWell(
                      onTap: () => setState(() => _rememberMe = !_rememberMe),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Checkbox(
                              value: _rememberMe,
                              onChanged: (val) => setState(() => _rememberMe = val ?? false),
                              activeColor: AppColors.primaryKit,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            ),
                            const SizedBox(width: 6),
                            const Expanded(
                              child: Text(
                                'Ingat saya di HP ini (tidak perlu ketik ulang tiap buka)',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.onSurfaceWarm,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _handleLogin,
                        icon: _isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                              )
                            : const Icon(Icons.arrow_forward_rounded, size: 20),
                        label: Text(
                          _isLoading ? 'MEMBUKA KANDANG...' : 'MASUK KE KANDANG SAYA',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryKit,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Divider
                    Row(
                      children: [
                        Expanded(child: Container(height: 1, color: AppColors.borderEarthenware)),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            'ATAU MASUK PRAKTIS',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppColors.onSurfaceVariantWarm,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        Expanded(child: Container(height: 1, color: AppColors.borderEarthenware)),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Practical Options
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Kode masuk cepat dikirim ke WhatsApp Anda!'),
                              backgroundColor: AppColors.tertiaryKit,
                            ),
                          );
                        },
                        icon: const Icon(Icons.chat_rounded, size: 18),
                        label: const Text(
                          'Masuk Cepat Lewat WhatsApp',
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
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Membuka formulir pendaftaran kandang baru...')),
                          );
                        },
                        icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                        label: const Text(
                          'Belum Punya Akun? Daftar Kandang Baru',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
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
              ),
              const SizedBox(height: 18),

              // Support Box
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderEarthenware),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.secondaryContainerKit,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.support_agent_rounded,
                        color: AppColors.onSecondaryContainerKit,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Butuh Bantuan Masuk?',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.onSurfaceWarm,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Hubungi Mantri Ternak Desa atau Call Center Penyuluh Pertanian Madura (Bebas Pulsa / WhatsApp).',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.onSurfaceVariantWarm,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              OutlinedButton.icon(
                                onPressed: () {},
                                icon: const Icon(Icons.call_rounded, size: 14),
                                label: const Text('Telpon Mantri', style: TextStyle(fontSize: 11)),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primaryKit,
                                  side: const BorderSide(color: AppColors.borderEarthenware),
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton.icon(
                                onPressed: () {},
                                icon: const Icon(Icons.chat_rounded, size: 14),
                                label: const Text('Tanya WA', style: TextStyle(fontSize: 11)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.tertiaryFixedKit,
                                  foregroundColor: AppColors.onTertiaryFixedVariantKit,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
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
              const SizedBox(height: 16),

              // Footer Security Badge
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.security_rounded, size: 16, color: AppColors.tertiaryKit),
                  SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'Data Sapi & Ternak Dijamin Aman oleh Dinas Ketahanan Pangan',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.onSurfaceVariantWarm,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

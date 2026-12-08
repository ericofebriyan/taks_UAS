import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../prediction/providers/cattle_provider.dart';
import 'dashboard_screen.dart';
import '../../prediction/presentation/prediction_form_screen.dart';
import '../../consultation/presentation/consultation_screen.dart';
import '../../triage/presentation/expert_system_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  String _consultationTag = 'MDR-2024-004';

  void _handleNavigateTab(int index, [String? cattleTag]) {
    if (cattleTag != null && cattleTag.isNotEmpty) {
      try {
        final prov = context.read<CattleProvider>();
        if (index == 1) {
          prov.setPendingPrefillPredictionTag(cattleTag);
        } else if (index == 2) {
          prov.setPendingTriageTag(cattleTag);
        }
      } catch (_) {}
    }
    setState(() {
      _currentIndex = index;
      if (cattleTag != null && cattleTag.isNotEmpty) {
        _consultationTag = cattleTag;
      }
    });
    try {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(
        onNavigateTab: _handleNavigateTab,
      ),
      PredictionFormScreen(
        onNavigateTab: _handleNavigateTab,
      ),
      ExpertSystemScreen(
        initialTag: _consultationTag,
        onNavigateTab: _handleNavigateTab,
      ),
      ConsultationScreen(
        initialTag: _consultationTag,
        onNavigateTab: _handleNavigateTab,
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.surfaceWarm,
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          border: Border(
            top: BorderSide(
              color: AppColors.borderEarthenware,
              width: 1.0,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Color(0x142A170F),
              blurRadius: 12,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 66,
            child: Row(
              children: [
                _buildNavItem(
                  index: 0,
                  icon: Icons.cottage_rounded,
                  label: 'Kandang',
                ),
                _buildNavItem(
                  index: 1,
                  icon: Icons.calculate_rounded,
                  label: 'Panen',
                ),
                _buildNavItem(
                  index: 2,
                  icon: Icons.medical_services_rounded,
                  label: 'Penyakit',
                ),
                _buildNavItem(
                  index: 3,
                  icon: Icons.support_agent_rounded,
                  label: 'Mantri Vet',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isSelected = _currentIndex == index;
    final color = isSelected ? AppColors.secondaryKit : AppColors.onSurfaceVariantWarm;

    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _currentIndex = index;
          });
        },
        splashColor: AppColors.secondaryContainerKit.withValues(alpha: 0.3),
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 25,
              color: color,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

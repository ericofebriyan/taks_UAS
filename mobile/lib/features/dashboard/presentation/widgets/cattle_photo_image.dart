import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

/// Widget serbaguna menampilkan foto sapi dari Data URL Web, asset lokal, atau URL jaringan.
class CattlePhotoImage extends StatelessWidget {
  final String? photoUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final double fallbackIconSize;

  const CattlePhotoImage({
    super.key,
    required this.photoUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.fallbackIconSize = 40,
  });

  Widget _buildFallback() {
    return Container(
      width: width,
      height: height,
      color: AppColors.surfaceContainer,
      alignment: Alignment.center,
      child: Icon(
        Icons.pets_rounded,
        size: fallbackIconSize,
        color: AppColors.secondaryKit,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final src = photoUrl;
    if (src != null && src.startsWith('data:image')) {
      final commaIdx = src.indexOf(',');
      if (commaIdx != -1) {
        try {
          final bytes = base64Decode(src.substring(commaIdx + 1));
          return Image.memory(
            bytes,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (context, error, stackTrace) => _buildFallback(),
          );
        } catch (_) {}
      }
    }
    if (src != null && src.startsWith('assets/')) {
      return Image.asset(
        src,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _buildFallback(),
      );
    }
    if (src != null && src.startsWith('http')) {
      return Image.network(
        src,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _buildFallback(),
      );
    }
    return Image.asset(
      'assets/images/sapi_arjuna.jpg',
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stackTrace) => _buildFallback(),
    );
  }
}

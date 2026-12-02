import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/app_theme.dart';

/// Iconiță SVG încărcată din URL (din API).
/// Dacă nu există internet sau URL-ul e invalid, folosește un asset local.
class NetworkIcon extends StatelessWidget {
  const NetworkIcon({
    super.key,
    required this.url,
    required this.size,
    this.fallbackAsset,
  });

  final String url;
  final double size;
  final String? fallbackAsset;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return _fallback();
    return SvgPicture.network(
      url,
      width: size,
      height: size,
      placeholderBuilder: (_) => SizedBox(width: size, height: size),
      errorBuilder: (_, _, _) => _fallback(),
    );
  }

  Widget _fallback() {
    const icon = Icon(Icons.medical_services_outlined, color: AppColors.teal);
    if (fallbackAsset == null) return icon;
    return Image.asset(
      fallbackAsset!,
      width: size,
      height: size,
      errorBuilder: (_, _, _) => icon,
    );
  }
}

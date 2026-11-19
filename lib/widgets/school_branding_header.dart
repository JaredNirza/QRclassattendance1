import 'package:flutter/material.dart';
import '../core/configs/theme/app_colors.dart';

class SchoolBrandingHeader extends StatelessWidget {
  final bool compact;
  final bool onDark;

  static const String schoolLogoPath = 'assets/images/school_logo.png';
  static const String citeLogoPath = 'assets/images/cite_logo.png';

  const SchoolBrandingHeader({
    super.key,
    this.compact = false,
    this.onDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final logoSize = compact ? 44.0 : 56.0;
    final titleColor = onDark ? Colors.white : AppColors.textDark;
    final deptColor = onDark
        ? Colors.white.withValues(alpha: 0.95)
        : AppColors.textMuted;
    final badgeBg = onDark
        ? Colors.white.withValues(alpha: 0.1)
        : AppColors.pastelLilac.withValues(alpha: 0.6);
    final badgeText = onDark ? Colors.white70 : AppColors.textDark;

    return Column(
      children: [
        // Logos Row: JMCFI School Crest & CITE Department Emblem
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // JMCFI School Logo
            _buildLogoItem(
              assetPath: schoolLogoPath,
              fallbackLabel: 'JMCFI',
              fallbackIcon: Icons.school_rounded,
              fallbackColor: const Color(0xFF2E7D32),
              size: logoSize + 4,
              isCenter: true,
            ),
            const SizedBox(width: 18),

            // CITE Department Logo
            _buildLogoItem(
              assetPath: citeLogoPath,
              fallbackLabel: 'CITE',
              fallbackIcon: Icons.computer_rounded,
              fallbackColor: const Color(0xFF1E88E5),
              size: logoSize + 4,
            ),
          ],
        ),
        SizedBox(height: compact ? 10 : 16),

        // School Title
        Text(
          'JOSE MARIA COLLEGE\nFOUNDATION INC.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: compact ? 15 : 20,
            fontWeight: FontWeight.w800,
            color: titleColor,
            letterSpacing: 0.8,
            height: 1.2,
            fontFamily: 'serif',
          ),
        ),
        const SizedBox(height: 6),

        // Department Title (CITE)
        Text(
          'College of Information Technology Education',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: compact ? 12 : 14,
            fontWeight: FontWeight.w700,
            color: deptColor,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 8),

        // Academic Year & System Subtitle
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: onDark ? Colors.white12 : AppColors.pastelLilac,
              width: 1,
            ),
          ),
          child: Text(
            'Classroom QR Attendance System • AY 2026-2027',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: badgeText,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLogoItem({
    required String assetPath,
    required String fallbackLabel,
    required IconData fallbackIcon,
    required Color fallbackColor,
    required double size,
    bool isCenter = false,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: isCenter ? const Color(0xFF4CAF50) : AppColors.primaryButton,
          width: isCenter ? 2.0 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        assetPath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.white,
            padding: const EdgeInsets.all(4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  fallbackIcon,
                  size: size * 0.42,
                  color: fallbackColor,
                ),
                const SizedBox(height: 1),
                Text(
                  fallbackLabel,
                  style: TextStyle(
                    fontSize: compact ? 7 : 8,
                    fontWeight: FontWeight.w900,
                    color: fallbackColor,
                    height: 1,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/configs/theme/app_colors.dart';
import '../providers/attendance_provider.dart';
import '../widgets/school_branding_header.dart';
import '../widgets/summary_card.dart';
import 'registration_screen.dart';
import 'scanner_screen.dart';
import 'roster_screen.dart';
import 'catalog_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: Consumer<AttendanceProvider>(
          builder: (context, provider, child) {
            return RefreshIndicator(
              color: AppColors.primaryButton,
              backgroundColor: Colors.white,
              onRefresh: () => provider.refresh(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 10),

                    // Top School & Event Branding Header (in dark text for pastel theme)
                    const SchoolBrandingHeader(),

                    const SizedBox(height: 24),

                    // Real-time Firestore Status Banner
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cardContainer,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.pastelLilac,
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryButton.withValues(
                              alpha: 0.06,
                            ),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: AppColors.success,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Firebase Cloud Firestore • Live Sync Active',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.successPastel,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'ONLINE',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                color: AppColors.success,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 3 Dynamic Summary Cards Row
                    Row(
                      children: [
                        Expanded(
                          child: SummaryCard(
                            title: 'Enrolled',
                            value: provider.totalEnrolled.toString(),
                            icon: Icons.people_alt_rounded,
                            accentColor: AppColors.primaryButton,
                            subtitle: 'In Firestore',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SummaryCard(
                            title: 'Present',
                            value: provider.presentToday.toString(),
                            icon: Icons.check_circle_rounded,
                            accentColor: AppColors.success,
                            subtitle: 'Today',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SummaryCard(
                            title: 'Absent',
                            value: provider.absentCount.toString(),
                            icon: Icons.person_off_rounded,
                            accentColor: AppColors.danger,
                            subtitle: 'Unchecked',
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Navigation Action 1: Register Student
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RegistrationScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.secondaryAccent,
                        foregroundColor: AppColors.textDark,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        elevation: 2,
                        shadowColor: AppColors.secondaryAccent.withValues(
                          alpha: 0.4,
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.person_add_alt_1_rounded,
                            size: 22,
                            color: AppColors.textDark,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Register Student',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Navigation Action 2: Scan Attendance
                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ScannerScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryButton,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        elevation: 3,
                        shadowColor: AppColors.primaryButton.withValues(
                          alpha: 0.4,
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.qr_code_scanner_rounded,
                            size: 22,
                            color: Colors.white,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'QR Scanner',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 6),
                    const Center(
                      child: Text(
                        '*for Admin use only',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Navigation Action 3: Class Roster & Records
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RosterScreen(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.table_chart_rounded,
                        size: 20,
                        color: AppColors.primaryButton,
                      ),
                      label: const Text(
                        'Class Roster & Records',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.cardContainer,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(
                          color: AppColors.pastelLilac,
                          width: 1.8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 1,
                        shadowColor: Colors.black.withValues(alpha: 0.05),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Navigation Action 4: Service Catalog (JSON REST API)
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CatalogScreen(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.storefront_rounded,
                        size: 20,
                        color: AppColors.textDark,
                      ),
                      label: const Text(
                        'CITE Service Catalog (API)',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.pastelLilac,
                        foregroundColor: AppColors.textDark,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 1,
                      ),
                    ),

                    const SizedBox(height: 36),

                    // Footer branding
                    const Center(
                      child: Text(
                        'College of Information Technology Education • QR Attendance',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                          letterSpacing: 0.3,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

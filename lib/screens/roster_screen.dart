import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/configs/theme/app_colors.dart';
import '../models/student.dart';
import '../providers/attendance_provider.dart';
import 'badge_screen.dart';
import 'registration_screen.dart';

class RosterScreen extends StatefulWidget {
  const RosterScreen({super.key});

  @override
  State<RosterScreen> createState() => _RosterScreenState();
}

class _RosterScreenState extends State<RosterScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _filterStatus = 'All';
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _confirmDelete(BuildContext context, Student student) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Delete Student Record?',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.danger,
          ),
        ),
        content: Text(
          'Remove ${student.fullName} from roster? This will permanently update attendance history.',
          style: const TextStyle(
            fontSize: 14,
            height: 1.4,
            color: AppColors.textDark,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textMuted),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              final provider = Provider.of<AttendanceProvider>(
                context,
                listen: false,
              );
              await provider.deleteStudent(student.id);

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Removed ${student.fullName} from roster.'),
                    backgroundColor: AppColors.danger,
                  ),
                );
              }
            },
            child: const Text(
              'Delete',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Class Roster & Records',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.person_add_alt_1,
              color: AppColors.primaryButton,
            ),
            tooltip: 'Add Student',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const RegistrationScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Consumer<AttendanceProvider>(
          builder: (context, provider, child) {
            final allStudents = provider.students;

            // Apply search filter and status filter
            final filtered = allStudents.where((student) {
              final query = _searchQuery.toLowerCase();
              final matchesQuery =
                  query.isEmpty ||
                  student.fullName.toLowerCase().contains(query) ||
                  student.id.toLowerCase().contains(query) ||
                  student.course.toLowerCase().contains(query);

              if (!matchesQuery) return false;

              final isPresent = provider.isStudentPresentToday(student.id);
              if (_filterStatus == 'Present') return isPresent;
              if (_filterStatus == 'Absent') return !isPresent;
              return true;
            }).toList();

            return Column(
              children: [
                // Search Bar & Filter Chips Header
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
                  child: Column(
                    children: [
                      // Search TextField
                      TextField(
                        controller: _searchController,
                        onChanged: (val) {
                          setState(() {
                            _searchQuery = val.trim();
                          });
                        },
                        style: const TextStyle(color: AppColors.textDark),
                        decoration: InputDecoration(
                          hintText: 'Search by Student ID or Name...',
                          hintStyle: const TextStyle(
                            color: AppColors.textSubtle,
                            fontSize: 13,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: AppColors.textMuted,
                          ),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.clear,
                                    color: AppColors.textMuted,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {
                                      _searchQuery = '';
                                    });
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: AppColors.cardContainer,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: AppColors.pastelLilac,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: AppColors.pastelLilac,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(
                              color: AppColors.primaryButton,
                              width: 1.8,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Filter Chips Row
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip('All', allStudents.length),
                            const SizedBox(width: 8),
                            _buildFilterChip(
                              'Present',
                              provider.presentToday,
                              color: AppColors.success,
                            ),
                            const SizedBox(width: 8),
                            _buildFilterChip(
                              'Absent',
                              provider.absentCount,
                              color: AppColors.danger,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Active List of Students
                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.people_outline,
                                size: 54,
                                color: AppColors.pastelLilac,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                _searchQuery.isNotEmpty
                                    ? 'No students match "$_searchQuery"'
                                    : 'No students enrolled yet.',
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (_searchQuery.isEmpty) ...[
                                const SizedBox(height: 14),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const RegistrationScreen(),
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.add,
                                    color: AppColors.textDark,
                                  ),
                                  label: const Text(
                                    'Register First Student',
                                    style: TextStyle(
                                      color: AppColors.textDark,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.secondaryAccent,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final student = filtered[index];
                            final isPresent = provider.isStudentPresentToday(
                              student.id,
                            );

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: AppColors.cardContainer,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isPresent
                                      ? AppColors.success.withValues(
                                          alpha: 0.35,
                                        )
                                      : AppColors.pastelLilac,
                                  width: 1.2,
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
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                leading: _buildAvatar(student),
                                title: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        student.fullName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isPresent
                                            ? AppColors.successPastel
                                            : AppColors.dangerPastel,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        isPresent ? 'Present' : 'Absent',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: isPresent
                                              ? AppColors.success
                                              : AppColors.danger,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(
                                      'ID: ${student.id} • ${student.course} - ${student.section}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textMuted,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      student.email,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textSubtle,
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // View Badge Button
                                    IconButton(
                                      icon: const Icon(
                                        Icons.badge_outlined,
                                        color: AppColors.primaryButton,
                                        size: 22,
                                      ),
                                      tooltip: 'View Badge',
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                BadgeScreen(student: student),
                                          ),
                                        );
                                      },
                                    ),

                                    // Drop / Delete Action Button
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline_rounded,
                                        color: AppColors.danger,
                                        size: 22,
                                      ),
                                      tooltip: 'Remove from Roster',
                                      onPressed: () =>
                                          _confirmDelete(context, student),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildAvatar(Student student) {
    if (student.photoPath.isNotEmpty &&
        !kIsWeb &&
        File(student.photoPath).existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Image.file(File(student.photoPath), fit: BoxFit.cover),
        ),
      );
    }

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.cardPastel,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.pastelLilac),
      ),
      child: Center(
        child: Text(
          student.firstName.isNotEmpty
              ? student.firstName[0].toUpperCase()
              : 'S',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.primaryButton,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, int count, {Color? color}) {
    final isSelected = _filterStatus == label;
    final themeColor = color ?? AppColors.primaryButton;

    return ChoiceChip(
      label: Text('$label ($count)'),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _filterStatus = label;
          });
        }
      },
      selectedColor: themeColor.withValues(alpha: 0.18),
      backgroundColor: AppColors.cardContainer,
      side: BorderSide(
        color: isSelected ? themeColor : AppColors.pastelLilac,
        width: 1.2,
      ),
      labelStyle: TextStyle(
        color: isSelected ? themeColor : AppColors.textDark,
        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
        fontSize: 12,
      ),
    );
  }
}

import '../widgets/authenticated_content.dart';
import '../widgets/responsive_content.dart';

import 'package:flutter/material.dart';

import '../models/school_info_model.dart';
import '../services/sample_data_service.dart';
import '../theme/app_colors.dart';
import 'school_info_detail_screen.dart';

class SchoolInfoScreen extends StatelessWidget {
  const SchoolInfoScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      AuthenticatedContent(builder: _buildContent);

  Widget _buildContent(BuildContext context) {
    final infos = SampleDataService.schoolInformation;

    final aboutInfos = infos.where((info) => info.category == 'About').toList();

    final identityInfos = infos
        .where((info) => info.category == 'Institutional Identity')
        .toList();

    final departmentInfos = infos
        .where((info) => info.category == 'College Departments')
        .toList();

    final campusInfos = infos
        .where((info) => info.category == 'Campus')
        .toList();

    final contactInfos = infos
        .where((info) => info.category == 'Contact')
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ResponsiveContent(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ========================================================
                // HEADER
                // ========================================================

                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.school_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'School Information',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Davao del Norte State College',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // ========================================================
                // HERO CARD
                // ========================================================
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 45,
                        height: 45,
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.info_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Know your school',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Find important information about DNSC, its institutes, programs, and campus.',
                              style: TextStyle(
                                color: Color(0xFFD7E8E1),
                                fontSize: 13,
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 26),

                // ========================================================
                // INFORMATION CENTER
                // ========================================================
                const Text(
                  'Information Center',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  'Browse important information for students.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 20),

                if (infos.isEmpty)
                  const _NoSchoolInfo()
                else ...[
                  // ======================================================
                  // ABOUT
                  // ======================================================

                  if (aboutInfos.isNotEmpty) ...[
                    const _SectionTitle(title: 'About the School'),
                    const SizedBox(height: 10),
                    ...aboutInfos.map(
                      (info) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _SchoolInfoCard(information: info),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],

                  // ======================================================
                  // VISION, MISSION, CORE VALUES
                  // ONE SECTION ONLY
                  // ======================================================
                  if (identityInfos.isNotEmpty) ...[
                    const _SectionTitle(title: 'Vision, Mission & Core Values'),
                    const SizedBox(height: 10),

                    // Vision appears once
                    ..._uniqueByTitle(identityInfos, 'Vision').map(
                      (info) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _SchoolInfoCard(information: info),
                      ),
                    ),

                    // Mission appears once
                    ..._uniqueByTitle(identityInfos, 'Mission').map(
                      (info) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _SchoolInfoCard(information: info),
                      ),
                    ),

                    // Core Values appears once
                    ..._uniqueByTitle(identityInfos, 'Core Values').map(
                      (info) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _SchoolInfoCard(information: info),
                      ),
                    ),

                    const SizedBox(height: 8),
                  ],

                  // ======================================================
                  // COLLEGE DEPARTMENTS
                  // ======================================================
                  if (departmentInfos.isNotEmpty) ...[
                    const _SectionTitle(title: 'College Departments'),
                    const SizedBox(height: 10),
                    ..._uniqueByTitleList(departmentInfos).map(
                      (info) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _SchoolInfoCard(information: info),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],

                  // ======================================================
                  // CAMPUS
                  // ======================================================
                  if (campusInfos.isNotEmpty) ...[
                    const _SectionTitle(title: 'Campus'),
                    const SizedBox(height: 10),
                    ..._uniqueByTitleList(campusInfos).map(
                      (info) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _SchoolInfoCard(information: info),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],

                  // ======================================================
                  // CONTACT
                  // ======================================================
                  if (contactInfos.isNotEmpty) ...[
                    const _SectionTitle(title: 'Contact'),
                    const SizedBox(height: 10),
                    ..._uniqueByTitleList(contactInfos).map(
                      (info) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _SchoolInfoCard(information: info),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================================================================
  // RETURN ONE ITEM ONLY FOR A SPECIFIC TITLE
  // ================================================================

  static List<SchoolInfoModel> _uniqueByTitle(
    List<SchoolInfoModel> items,
    String title,
  ) {
    final result = <SchoolInfoModel>[];
    final seen = <String>{};

    for (final item in items) {
      if (item.title == title && seen.add(item.title)) {
        result.add(item);
      }
    }

    return result;
  }

  // ================================================================
  // REMOVE DUPLICATE TITLES FROM OTHER SECTIONS
  // ================================================================

  static List<SchoolInfoModel> _uniqueByTitleList(List<SchoolInfoModel> items) {
    final result = <SchoolInfoModel>[];
    final seen = <String>{};

    for (final item in items) {
      if (seen.add(item.title)) {
        result.add(item);
      }
    }

    return result;
  }
}

// ============================================================
// SECTION TITLE
// ============================================================

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

// ============================================================
// SCHOOL INFO CARD
// ============================================================

class _SchoolInfoCard extends StatelessWidget {
  final SchoolInfoModel information;

  const _SchoolInfoCard({required this.information});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(21),
      child: InkWell(
        borderRadius: BorderRadius.circular(21),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) {
                return SchoolInfoDetailScreen(information: information);
              },
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(21),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              // ======================================================
              // ICON
              // ======================================================

              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.mint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  _getCategoryIcon(information.category),
                  color: AppColors.primary,
                  size: 26,
                ),
              ),

              const SizedBox(width: 13),

              // ======================================================
              // CONTENT
              // ======================================================
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      information.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      information.category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      information.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // ======================================================
              // ARROW
              // ======================================================
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.surfaceSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.textMuted,
                  size: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // CATEGORY ICON
  // ============================================================

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'about':
        return Icons.school_outlined;

      case 'institutional identity':
        return Icons.flag_outlined;

      case 'college departments':
        return Icons.account_balance_outlined;

      case 'campus':
        return Icons.location_city_outlined;

      case 'services':
        return Icons.support_agent_outlined;

      case 'offices':
        return Icons.business_outlined;

      case 'contact':
        return Icons.contact_phone_outlined;

      case 'important':
        return Icons.priority_high_rounded;

      default:
        return Icons.info_outline_rounded;
    }
  }
}

// ============================================================
// EMPTY STATE
// ============================================================

class _NoSchoolInfo extends StatelessWidget {
  const _NoSchoolInfo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 46,
            color: AppColors.textMuted,
          ),
          SizedBox(height: 12),
          Text(
            'No school information available',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Information will appear here when available.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../widgets/authenticated_content.dart';
import '../widgets/campus_ui.dart';
import '../services/sample_data_service.dart';
import 'school_info_detail_screen.dart';

class SchoolInfoScreen extends StatefulWidget {
  const SchoolInfoScreen({super.key});
  @override
  State<SchoolInfoScreen> createState() => _SchoolInfoScreenState();
}

class _SchoolInfoScreenState extends State<SchoolInfoScreen> {
  String _category = 'All';
  @override
  Widget build(BuildContext context) => AuthenticatedContent(
    builder: (context) {
      final records = SampleDataService.schoolInformation;
      final categories = records.map((x) => x.category).toSet();
      return CampusPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PageIntro(
              eyebrow: 'The place you belong',
              title: 'School Information',
              description: 'The history, identity and people behind DNSC.',
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in ['All', ...categories])
                  ChoiceChip(
                    label: Text(c),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
              ],
            ),
            for (final category in categories.where(
              (x) => _category == 'All' || x == _category,
            )) ...[
              SectionHeading(category),
              ResourceList(
                children: [
                  for (final info in records.where(
                    (x) => x.category == category,
                  ))
                    ResourceTile(
                      title: info.title,
                      subtitle: 'Read about ${info.title.toLowerCase()}',
                      icon: category == 'Contact'
                          ? Icons.alternate_email_rounded
                          : Icons.auto_stories_outlined,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              SchoolInfoDetailScreen(information: info),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      );
    },
  );
}

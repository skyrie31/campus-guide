import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/authenticated_content.dart';
import '../widgets/campus_ui.dart';
import '../models/school_info_model.dart';
import '../widgets/campus_source_note.dart';

class SchoolInfoDetailScreen extends StatelessWidget {
  final SchoolInfoModel information;
  const SchoolInfoDetailScreen({super.key, required this.information});
  @override
  Widget build(BuildContext context) => AuthenticatedContent(
    builder: (context) {
      final links = RegExp(r'https?://[^\s]+')
          .allMatches(information.content)
          .map((x) => x.group(0)!)
          .toList();
      return Scaffold(
        appBar: AppBar(title: const Text('School information')),
        body: CampusPage(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PageIntro(
                eyebrow: information.category,
                title: information.title,
                description: '',
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Divider(),
              ),
              SelectableText(
                information.content,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              if (links.isNotEmpty) ...[
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  icon: const Icon(Icons.copy_outlined),
                  label: const Text('Copy website link'),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: links.first));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Website link copied.')),
                      );
                    }
                  },
                ),
              ],
              const SizedBox(height: 24),
              CampusSourceNote(contentId: information.id),
            ],
          ),
        ),
      );
    },
  );
}

import '../widgets/authenticated_content.dart';
import '../widgets/responsive_content.dart';

import 'package:flutter/material.dart';

import '../models/school_info_model.dart';

class SchoolInfoDetailScreen extends StatelessWidget {
  final SchoolInfoModel information;

  const SchoolInfoDetailScreen({super.key, required this.information});

  @override
  Widget build(BuildContext context) =>
      AuthenticatedContent(builder: _buildContent);

  Widget _buildContent(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(information.title)),
      body: ResponsiveContent(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  Icons.info_outline,
                  size: 32,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),

              const SizedBox(height: 20),

              Text(
                information.title,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                information.category,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 24),

              Card(
                elevation: 0,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    information.content,
                    style: const TextStyle(fontSize: 16, height: 1.6),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

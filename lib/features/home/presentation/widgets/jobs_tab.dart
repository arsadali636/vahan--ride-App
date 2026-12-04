import 'package:flutter/material.dart';

import '../../../jobs/presentation/pages/jobs_page.dart';

/// Opportunities and jobs discovery tab in the primary DocConnect navigation shell.
///
/// Embeds the full Jobs feature (categories, search, filters, details, apply, save).
class JobsTab extends StatelessWidget {
  const JobsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const JobsPage();
  }
}

import 'package:flutter/material.dart';

import '../../../doctor_network/presentation/pages/doctor_search_page.dart';

/// Network tab in the primary DocConnect navigation shell.
///
/// Embeds the full doctor discovery directory, search, filters,
/// and connection management directly into the primary tab.
class NetworkTab extends StatelessWidget {
  const NetworkTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const DoctorSearchPage();
  }
}

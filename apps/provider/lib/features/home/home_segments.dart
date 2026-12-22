import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mano_session/mano_session.dart';
import 'package:mano_ui/mano_ui.dart';

import '../projects/my_quotes_section.dart';
import '../projects/open_projects_section.dart';
import 'requests_section.dart';

enum _Segment { requests, projects, quotes }

/// Inicio's work: Solicitudes, plus Proyectos and Mis cotizaciones if on.
class HomeSegments extends ConsumerStatefulWidget {
  const HomeSegments({super.key});

  @override
  ConsumerState<HomeSegments> createState() => _HomeSegmentsState();
}

class _HomeSegmentsState extends ConsumerState<HomeSegments> {
  _Segment _segment = _Segment.requests;

  @override
  Widget build(BuildContext context) {
    // Without projects Inicio is the requests alone.
    if (!ref.watch(projectsEnabledProvider)) return const RequestsSection();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ManoProjectFilterTabs(
          labels: const ['Solicitudes', 'Proyectos', 'Mis cotizaciones'],
          selectedIndex: _segment.index,
          onSelected: (i) => setState(() => _segment = _Segment.values[i]),
        ),
        const SizedBox(height: ManoSpacing.md),
        switch (_segment) {
          _Segment.requests => const RequestsSection(),
          _Segment.projects => const OpenProjectsSection(),
          _Segment.quotes => MyQuotesSection(
            onBrowse: () => setState(() => _segment = _Segment.projects),
          ),
        },
      ],
    );
  }
}

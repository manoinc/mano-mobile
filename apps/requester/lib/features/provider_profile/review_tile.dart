import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mano_session/mano_session.dart';
import 'package:mano_ui/mano_ui.dart';

import '../profile/report_sheet.dart';

/// One review, which can be reported; a reviewer without a name is "Cliente".
class ReviewTile extends ConsumerWidget {
  const ReviewTile(this.review, {super.key});

  final Review review;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = review.reviewer.photoUrl;
    return ManoReviewTile(
      name: review.reviewer.nameOr('Cliente'),
      photoUrl: photo.isEmpty ? null : photo,
      stars: review.stars,
      dateLabel: ManoFormat.dayMonth(review.date),
      text: review.text,
      onReport: () => showReportSheet(
        context,
        ref,
        title: 'Reportar esta reseña',
        target: ReportTarget.review(review),
      ),
    );
  }
}

import 'package:widgetbook/widgetbook.dart';

import 'src/actions.dart';
import 'src/brand.dart';
import 'src/cards.dart';
import 'src/chat.dart';
import 'src/feedback.dart';
import 'src/foundations.dart';
import 'src/home_sections.dart';
import 'src/inputs.dart';
import 'src/navigation.dart';
import 'src/openings.dart';
import 'src/openings_v2.dart';
import 'src/overlays.dart';
import 'src/steps.dart';
import 'src/profile.dart';
import 'src/wallet.dart';

/// Every mano_ui component, grouped the way docs/design describes them.
List<WidgetbookNode> catalogue() => [
  foundations(),
  brand(),
  openings(),
  openingsV2(),
  actions(),
  inputs(),
  cards(),
  homeSections(),
  feedback(),
  overlays(),
  navigation(),
  steps(),
  chat(),
  profile(),
  wallet(),
];

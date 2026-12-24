import 'package:flutter/material.dart';
import 'package:mano_ui/mano_ui.dart';

/// [asset] in the shared logo box; the card icon when null.
class PaymentLogo extends StatelessWidget {
  const PaymentLogo({required this.asset, super.key});

  final String? asset;

  @override
  Widget build(BuildContext context) =>
      ManoPaymentLogo(logo: asset == null ? null : Image.asset(asset!));
}

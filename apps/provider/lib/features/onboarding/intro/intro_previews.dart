import 'package:flutter/material.dart';
import 'package:mano_ui/mano_ui.dart';

// Invented stand-ins: the slides show the shape of the product, not real requests.

void _noop() {}

class RequestsPreview extends StatelessWidget {
  const RequestsPreview({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    spacing: ManoSpacing.md,
    children: [
      ManoRequestCard(
        clientName: 'Laura',
        clientPhotoUrl: '',
        title: 'Instalación de TV en pared',
        message: 'Es de 55 pulgadas y ya tengo el soporte.',
        scheduleLabel: 'Mañana, 9:00 a. m.',
        amountLabel: r'$85.000',
        rateLabel: 'precio fijo',
        onTap: _noop,
      ),
      ManoRequestCard(
        clientName: 'Camilo',
        clientPhotoUrl: '',
        title: 'Arreglo de fuga en el baño',
        message: 'Gotea debajo del lavamanos.',
        scheduleLabel: 'Hoy, 4:00 p. m.',
        amountLabel: r'$45.000',
        rateLabel: '/hora',
        onTap: _noop,
      ),
    ],
  );
}

class OffersPreview extends StatelessWidget {
  const OffersPreview({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    spacing: ManoSpacing.md,
    children: [
      ManoOfferCard(
        title: 'Armado de clóset',
        subtitle: 'Muebles',
        amountLabel: r'$120.000',
        rateLabel: 'por servicio',
        zone: 'Chapinero',
      ),
      ManoOfferCard(
        title: 'Instalación de TV en pared',
        subtitle: 'Instalaciones',
        amountLabel: r'$85.000',
        rateLabel: 'por servicio',
        zone: 'Usaquén',
      ),
    ],
  );
}

class TrustPreview extends StatelessWidget {
  const TrustPreview({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    spacing: ManoSpacing.md,
    children: [
      ManoInfoCard(
        icon: Icons.verified_user_outlined,
        title: 'Identidad verificada',
        message: 'Confirmamos quién eres antes de que publiques servicios.',
      ),
      ManoInfoCard(
        icon: Icons.payments_outlined,
        title: 'Pagos por la app',
        message: 'El cliente paga en Mano y tú recibes tu dinero.',
      ),
    ],
  );
}

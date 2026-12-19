import 'package:material_ui/material_ui.dart';
import 'package:qr/qr.dart';

import '../tokens/kaba_tokens.dart';
import 'kaba_widgets.dart';

enum KabaVehicleGlyph { moto, tricycle, fourgon, camionnette, pickup, camion }

class KabaCurvedHeader extends StatelessWidget {
  const KabaCurvedHeader({
    super.key,
    required this.child,
    this.color = KabaColors.header,
    this.padding,
  });

  final Widget child;
  final Color color;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.fromLTRB(20, 16, 20, 36),
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(KabaRadii.header)),
      ),
      child: child,
    );
  }
}

class KabaVehicleArt extends StatelessWidget {
  const KabaVehicleArt({super.key, required this.glyph, this.size = 88});

  final KabaVehicleGlyph glyph;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.72,
      child: CustomPaint(painter: _VehiclePainter(glyph)),
    );
  }
}

class _VehiclePainter extends CustomPainter {
  _VehiclePainter(this.glyph);

  final KabaVehicleGlyph glyph;

  @override
  void paint(Canvas canvas, Size size) {
    final body = Paint()..color = KabaColors.primary;
    final accent = Paint()..color = KabaColors.action;
    final dark = Paint()..color = KabaColors.onSurface;
    final wheel = Paint()..color = KabaColors.inverseSurface;
    final hub = Paint()..color = KabaColors.surfaceContainerLowest;
    final parcel = Paint()..color = KabaColors.tertiaryFixed;

    final w = size.width;
    final h = size.height;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.08, h * 0.08, w * 0.28, h * 0.28), const Radius.circular(6)),
      parcel,
    );

    switch (glyph) {
      case KabaVehicleGlyph.moto:
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.28, h * 0.42, w * 0.42, h * 0.16), const Radius.circular(8)),
          accent,
        );
        canvas.drawCircle(Offset(w * 0.28, h * 0.72), h * 0.16, wheel);
        canvas.drawCircle(Offset(w * 0.74, h * 0.72), h * 0.16, wheel);
        canvas.drawCircle(Offset(w * 0.28, h * 0.72), h * 0.06, hub);
        canvas.drawCircle(Offset(w * 0.74, h * 0.72), h * 0.06, hub);
        canvas.drawLine(Offset(w * 0.62, h * 0.42), Offset(w * 0.78, h * 0.22), dark..strokeWidth = 3);
      case KabaVehicleGlyph.tricycle:
      case KabaVehicleGlyph.pickup:
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.18, h * 0.34, w * 0.5, h * 0.28), const Radius.circular(8)),
          glyph == KabaVehicleGlyph.pickup ? body : accent,
        );
        canvas.drawCircle(Offset(w * 0.3, h * 0.74), h * 0.14, wheel);
        canvas.drawCircle(Offset(w * 0.7, h * 0.74), h * 0.14, wheel);
      case KabaVehicleGlyph.fourgon:
      case KabaVehicleGlyph.camionnette:
      case KabaVehicleGlyph.camion:
        final tall = glyph == KabaVehicleGlyph.camion;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.12, h * (tall ? 0.22 : 0.32), w * 0.52, h * (tall ? 0.4 : 0.3)),
            const Radius.circular(8),
          ),
          glyph == KabaVehicleGlyph.fourgon ? accent : body,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.62, h * 0.4, w * 0.22, h * 0.22), const Radius.circular(6)),
          accent,
        );
        canvas.drawCircle(Offset(w * 0.3, h * 0.76), h * 0.12, wheel);
        canvas.drawCircle(Offset(w * 0.72, h * 0.76), h * 0.12, wheel);
    }
  }

  @override
  bool shouldRepaint(covariant _VehiclePainter oldDelegate) => oldDelegate.glyph != glyph;
}

class KabaVehicleCard extends StatelessWidget {
  const KabaVehicleCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.glyph,
    required this.background,
    required this.onTap,
    this.tall = false,
  });

  final String title;
  final String subtitle;
  final KabaVehicleGlyph glyph;
  final Color background;
  final VoidCallback onTap;
  final bool tall;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(KabaRadii.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(KabaRadii.lg),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: KabaType.headlineSm()),
              const SizedBox(height: 2),
              Text(subtitle, style: KabaType.bodySm(color: KabaColors.onSurfaceVariant)),
              SizedBox(height: tall ? 28 : 12),
              Align(
                alignment: Alignment.centerRight,
                child: KabaVehicleArt(glyph: glyph, size: tall ? 120 : 84),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class KabaAddressBar extends StatelessWidget {
  const KabaAddressBar({
    super.key,
    required this.onPressed,
    this.title = 'Où livrer ?',
    this.subtitle = 'Choisir l’adresse',
    this.action = 'Voir le prix',
  });

  final VoidCallback onPressed;
  final String title;
  final String subtitle;
  final String action;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: KabaColors.surfaceContainerLowest,
      elevation: 0,
      borderRadius: BorderRadius.circular(KabaRadii.full),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(KabaRadii.full),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(KabaRadii.full),
            boxShadow: KabaElevation.level2,
          ),
          child: Row(
            children: [
              const Icon(Icons.place_outlined, color: KabaColors.action),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: KabaType.titleMd()),
                    Text(subtitle, style: KabaType.bodySm(color: KabaColors.onSurfaceVariant)),
                  ],
                ),
              ),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: KabaColors.action,
                    borderRadius: BorderRadius.circular(KabaRadii.full),
                  ),
                  child: Text(
                    '$action →',
                    overflow: TextOverflow.ellipsis,
                    style: KabaType.labelLg(color: KabaColors.onPrimary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class KabaFabOption {
  const KabaFabOption({
    required this.label,
    required this.subtitle,
    required this.glyph,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final KabaVehicleGlyph glyph;
  final VoidCallback onTap;
}

class KabaVehicleFab extends StatelessWidget {
  const KabaVehicleFab({
    super.key,
    required this.open,
    required this.onToggle,
    required this.options,
  });

  final bool open;
  final VoidCallback onToggle;
  final List<KabaFabOption> options;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (open) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: KabaColors.inverseSurface,
              borderRadius: BorderRadius.circular(KabaRadii.full),
            ),
            child: Text('Quel véhicule ?', style: KabaType.labelLg(color: KabaColors.inverseOnSurface)),
          ),
          for (final option in options.reversed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: KabaColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(KabaRadii.full),
                child: InkWell(
                  onTap: option.onTap,
                  borderRadius: BorderRadius.circular(KabaRadii.full),
                  child: Container(
                    width: 220,
                    padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(KabaRadii.full),
                      boxShadow: KabaElevation.level2,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(option.label, style: KabaType.titleMd()),
                              Text(option.subtitle, style: KabaType.bodySm(color: KabaColors.onSurfaceVariant)),
                            ],
                          ),
                        ),
                        KabaVehicleArt(glyph: option.glyph, size: 52),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
        FloatingActionButton(
          key: const Key('ride-fab'),
          onPressed: onToggle,
          backgroundColor: KabaColors.action,
          foregroundColor: KabaColors.onPrimary,
          child: Icon(open ? Icons.close : Icons.add),
        ),
      ],
    );
  }
}

class KabaActiveRideCard extends StatelessWidget {
  const KabaActiveRideCard({
    super.key,
    required this.title,
    required this.route,
    required this.onFollow,
    this.caption = 'Course en cours',
  });

  final String title;
  final String route;
  final String caption;
  final VoidCallback onFollow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: KabaColors.primary,
        borderRadius: BorderRadius.circular(KabaRadii.lg),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(caption, style: KabaType.labelMd(color: KabaColors.primaryFixed)),
                const SizedBox(height: 4),
                Text(title, style: KabaType.headlineSm(color: KabaColors.onPrimary)),
                const SizedBox(height: 8),
                Text(route, style: KabaType.bodySm(color: KabaColors.primaryFixed)),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: onFollow,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: KabaColors.tertiaryFixed,
                      borderRadius: BorderRadius.circular(KabaRadii.full),
                    ),
                    child: Text('Suivre →', style: KabaType.labelLg(color: KabaColors.onTertiaryFixed)),
                  ),
                ),
              ],
            ),
          ),
          const KabaVehicleArt(glyph: KabaVehicleGlyph.moto, size: 92),
        ],
      ),
    );
  }
}

class KabaRideTimeline extends StatelessWidget {
  const KabaRideTimeline({super.key, required this.currentIndex});

  final int currentIndex;

  static const steps = ['Recherche', 'Trouvé', 'Départ', 'Livraison', 'Livré'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          if (i > 0)
            Expanded(
              child: Container(
                height: 2,
                margin: const EdgeInsets.only(bottom: 16),
                color: i <= currentIndex ? KabaColors.primaryFixed : KabaColors.primaryFixedDim.withValues(alpha: 0.4),
              ),
            ),
          Expanded(
            flex: 2,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i <= currentIndex ? KabaColors.surfaceContainerLowest : Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(color: KabaColors.primaryFixed, width: 1.5),
                  ),
                  child: Text(
                    '${i + 1}',
                    style: KabaType.labelSm(
                      color: i <= currentIndex ? KabaColors.primary : KabaColors.primaryFixed,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    steps[i],
                    textAlign: TextAlign.center,
                    style: KabaType.labelSm(color: KabaColors.onPrimary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class KabaQrCode extends StatelessWidget {
  const KabaQrCode({super.key, required this.data, this.size = 168});

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) {
    final image = QrImage(QrCode(payload: QrPayload.fromString(data)));
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: KabaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(KabaRadii.md),
      ),
      child: CustomPaint(painter: _QrPainter(image)),
    );
  }
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.image);

  final QrImage image;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = KabaColors.onSurface;
    final cell = size.width / image.moduleCount;
    for (var row = 0; row < image.moduleCount; row++) {
      for (var col = 0; col < image.moduleCount; col++) {
        if (image.isDark(row, col)) {
          canvas.drawRect(Rect.fromLTWH(col * cell, row * cell, cell, cell), paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrPainter oldDelegate) => oldDelegate.image != image;
}

class KabaPickupCard extends StatelessWidget {
  const KabaPickupCard({
    super.key,
    required this.qrData,
    required this.pin,
    this.onCancel,
  });

  final String qrData;
  final String pin;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    return KabaCard(
      child: Column(
        children: [
          Text('Code QR de pick-up', style: KabaType.headlineSm()),
          const SizedBox(height: 4),
          Text(
            'Le livreur scanne ce code, ou saisit le PIN.',
            style: KabaType.bodySm(color: KabaColors.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          KabaQrCode(data: qrData),
          const SizedBox(height: 12),
          Text('PIN de pick-up', style: KabaType.labelMd(color: KabaColors.onSurfaceVariant)),
          const SizedBox(height: 4),
          Text(pin, style: KabaType.displayLg()),
          if (onCancel != null) ...[
            const SizedBox(height: 8),
            KabaButton.ghost(label: 'Annuler la course', onPressed: onCancel),
          ],
        ],
      ),
    );
  }
}

class KabaKpiCard extends StatelessWidget {
  const KabaKpiCard({
    super.key,
    required this.label,
    required this.value,
    required this.background,
  });

  final String label;
  final String value;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(KabaRadii.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: KabaType.labelMd(color: KabaColors.onSurfaceVariant)),
          const SizedBox(height: 6),
          Text(value, style: KabaType.headlineLg()),
        ],
      ),
    );
  }
}

class KabaRoutePreview extends StatelessWidget {
  const KabaRoutePreview({
    super.key,
    required this.durationLabel,
    required this.distanceLabel,
  });

  final String durationLabel;
  final String distanceLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 168,
      decoration: BoxDecoration(
        color: KabaColors.pastelSky,
        borderRadius: BorderRadius.circular(KabaRadii.lg),
      ),
      child: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _RoutePainter())),
          Positioned(
            left: 12,
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: KabaColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(KabaRadii.full),
              ),
              child: Text('$durationLabel · $distanceLabel', style: KabaType.labelMd()),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final road = Paint()
      ..color = KabaColors.surfaceContainerLowest
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(size.width * 0.16, size.height * 0.72)
      ..quadraticBezierTo(size.width * 0.4, size.height * 0.2, size.width * 0.62, size.height * 0.48)
      ..quadraticBezierTo(size.width * 0.78, size.height * 0.68, size.width * 0.86, size.height * 0.28);
    canvas.drawPath(path, road);
    canvas.drawCircle(Offset(size.width * 0.16, size.height * 0.72), 7, Paint()..color = KabaColors.secondary);
    canvas.drawCircle(Offset(size.width * 0.86, size.height * 0.28), 7, Paint()..color = KabaColors.action);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

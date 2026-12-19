import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kaba_core/kaba_core.dart';
import 'package:kaba_design_system/kaba_design_system.dart';

import '../auth/session_controller.dart';
import 'rides_controller.dart';

class NewRideScreen extends ConsumerStatefulWidget {
  const NewRideScreen({super.key, required this.vehicle});

  final RideVehicle vehicle;

  @override
  ConsumerState<NewRideScreen> createState() => _NewRideScreenState();
}

class _NewRideScreenState extends ConsumerState<NewRideScreen> {
  late RideVehicle _vehicle = widget.vehicle;
  final _pickup = TextEditingController(text: 'Tokoin');
  final _dropoff = TextEditingController(text: 'Adidogomé');
  var _sending = false;
  String? _error;

  @override
  void dispose() {
    _pickup.dispose();
    _dropoff.dispose();
    super.dispose();
  }

  RideQuote get _quote => ref.read(kabaGatewayProvider).quoteRide(
        vehicle: _vehicle,
        pickup: _pickup.text.trim().isEmpty ? 'Tokoin' : _pickup.text.trim(),
        dropoff: _dropoff.text.trim().isEmpty ? 'Adidogomé' : _dropoff.text.trim(),
      );

  Future<void> _order() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref.read(ridesProvider.notifier).create(
            vehicle: _vehicle,
            pickup: _pickup.text.trim(),
            dropoff: _dropoff.text.trim(),
          );
      if (!mounted) return;
      context.go('/suivi');
    } on KabaApiException catch (error) {
      setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final quote = _quote;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(KabaSpacing.margin),
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => context.go('/home'),
                        icon: const Icon(Icons.arrow_back),
                      ),
                      Text('Nouvelle course', style: KabaType.headlineMd()),
                    ],
                  ),
                  const SizedBox(height: KabaSpacing.sm),
                  KabaTextField(
                    label: 'Départ',
                    controller: _pickup,
                    hint: 'Tokoin',
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: KabaSpacing.sm),
                  KabaTextField(
                    label: 'Arrivée',
                    controller: _dropoff,
                    hint: 'Adidogomé',
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: KabaSpacing.md),
                  KabaRoutePreview(
                    durationLabel: '${quote.durationMin} min',
                    distanceLabel: '${quote.distanceKm.toStringAsFixed(1).replaceAll('.', ',')} km',
                  ),
                  const SizedBox(height: KabaSpacing.lg),
                  Text('Estimation de la course', style: KabaType.labelMd(color: KabaColors.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  KabaPrice(quote.priceFcfa),
                  Text(
                    '${_vehicle.label} · ${quote.durationMin} min · ${quote.distanceKm.toStringAsFixed(1).replaceAll('.', ',')} km',
                    style: KabaType.bodySm(color: KabaColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: KabaSpacing.lg),
                  Text('Véhicule', style: KabaType.headlineSm()),
                  const SizedBox(height: KabaSpacing.sm),
                  SizedBox(
                    height: 108,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: RideVehicle.values.length,
                      separatorBuilder: (context, index) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final vehicle = RideVehicle.values[index];
                        final selected = vehicle == _vehicle;
                        final price = ref.read(kabaGatewayProvider).quoteRide(
                              vehicle: vehicle,
                              pickup: _pickup.text,
                              dropoff: _dropoff.text,
                            );
                        return GestureDetector(
                          onTap: () => setState(() => _vehicle = vehicle),
                          child: Container(
                            width: 148,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: selected ? KabaColors.onSurface : KabaColors.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(KabaRadii.lg),
                              border: Border.all(color: selected ? KabaColors.onSurface : KabaColors.cardBorder),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  vehicle.label,
                                  style: KabaType.titleMd(
                                    color: selected ? KabaColors.onPrimary : KabaColors.onSurface,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  KabaPrice.format(price.priceFcfa),
                                  style: KabaType.labelMd(
                                    color: selected ? KabaColors.primaryFixed : KabaColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: KabaSpacing.sm),
                    Text(_error!, style: KabaType.bodySm(color: KabaColors.error)),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: KabaButton.primary(
                key: const Key('order-ride'),
                label: _sending ? 'Envoi…' : 'Commander · ${KabaPrice.format(quote.priceFcfa)}',
                icon: Icons.arrow_forward,
                onPressed: _sending ? null : _order,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

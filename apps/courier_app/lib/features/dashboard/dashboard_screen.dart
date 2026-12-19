import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kaba_core/kaba_core.dart';
import 'package:kaba_design_system/kaba_design_system.dart';

import '../auth/courier_session.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  List<Ride> _rides = const [];
  final _pin = TextEditingController();
  String? _pinError;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final rides = await ref.read(kabaGatewayProvider).rides();
    if (mounted) setState(() => _rides = rides);
  }

  Ride? get _active {
    for (final ride in _rides) {
      if (ride.isActive) return ride;
    }
    return null;
  }

  Future<void> _confirm(Ride ride) async {
    try {
      await ref.read(kabaGatewayProvider).confirmPickup(rideId: ride.id, pin: _pin.text);
      _pin.clear();
      setState(() => _pinError = null);
      await _load();
    } on KabaApiException catch (error) {
      setState(() => _pinError = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shift = ref.watch(courierSessionProvider);
    if (shift == null) return const SizedBox.shrink();
    final account = shift.account;
    final zone = zoneByCode(account.zoneCode ?? '');
    final onDuty = shift.onDuty;
    final employee = account.employmentType == EmploymentType.employee;
    final active = onDuty ? _active : null;

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          KabaCurvedHeader(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        account.fullName,
                        style: KabaType.headlineSm(color: KabaColors.onHeader),
                      ),
                    ),
                    KabaGpsIndicator(sharing: onDuty, online: true),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  account.employeeNo ?? 'Partenaire freelance',
                  style: KabaType.bodyMd(color: KabaColors.primaryFixed),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(KabaSpacing.margin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: KabaKpiCard(
                        label: 'Courses du jour',
                        value: '${_rides.length}',
                        background: KabaColors.pastelPeach,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: KabaKpiCard(
                        label: 'Zone',
                        value: zone?.code ?? '—',
                        background: KabaColors.pastelSky,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                KabaCard(
                  color: onDuty ? KabaColors.pastelMint : KabaColors.pastelSand,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              onDuty ? 'En service' : 'Hors service',
                              style: KabaType.headlineSm(
                                color: onDuty ? KabaColors.secondary : KabaColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'La position n’est partagée qu’en service.',
                              style: KabaType.bodySm(color: KabaColors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        key: const Key('duty-switch'),
                        value: onDuty,
                        activeThumbColor: KabaColors.secondary,
                        onChanged: (value) => ref.read(courierSessionProvider.notifier).setDuty(value),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                KabaCard(
                  color: KabaColors.pastelSky,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Zone d’attache', style: KabaType.labelMd(color: KabaColors.onSurfaceVariant)),
                      const SizedBox(height: KabaSpacing.xs),
                      KabaZoneBadge(code: zone?.code ?? '—', name: zone?.name ?? 'Non affectée'),
                      const SizedBox(height: KabaSpacing.sm),
                      Text(zone?.hubName ?? '', style: KabaType.bodyMd()),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                KabaCard(
                  color: KabaColors.pastelAmber,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Moto', style: KabaType.labelMd(color: KabaColors.onSurfaceVariant)),
                      const SizedBox(height: KabaSpacing.xs),
                      Text(account.plate ?? 'Moto personnelle', style: KabaType.headlineSm()),
                      Text(
                        employee
                            ? (account.vehicleModel ?? 'Moto de la flotte')
                            : 'Partenaire freelance · véhicule personnel',
                        style: KabaType.bodySm(color: KabaColors.onSurfaceVariant),
                      ),
                      const SizedBox(height: KabaSpacing.sm),
                      KabaStatusBadge(
                        kind: employee ? KabaDeliveryBadge.confirmee : KabaDeliveryBadge.express,
                        label: employee ? 'Salarié flotte' : 'Partenaire freelance',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: KabaSpacing.lg),
                Text('Course active', style: KabaType.headlineSm()),
                const SizedBox(height: KabaSpacing.sm),
                if (!onDuty)
                  Text(
                    'Prenez votre service pour recevoir des missions.',
                    style: KabaType.bodyMd(color: KabaColors.onSurfaceVariant),
                  )
                else if (active == null)
                  Text(
                    'Aucune mission assignée pour le moment.',
                    style: KabaType.bodyMd(color: KabaColors.onSurfaceVariant),
                  )
                else ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: KabaColors.primary,
                      borderRadius: BorderRadius.circular(KabaRadii.lg),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(active.statusLabel, style: KabaType.headlineSm(color: KabaColors.onPrimary)),
                        const SizedBox(height: 4),
                        Text(
                          '${active.pickup} → ${active.dropoff}',
                          style: KabaType.bodySm(color: KabaColors.primaryFixed),
                        ),
                        const SizedBox(height: 12),
                        KabaRideTimeline(currentIndex: active.timelineIndex),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  KabaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Validation du pick-up', style: KabaType.titleMd()),
                        const SizedBox(height: 4),
                        Text(
                          'Scannez le QR client ou saisissez le PIN à 6 chiffres.',
                          style: KabaType.bodySm(color: KabaColors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 8),
                        KabaTextField(
                          label: 'PIN de pick-up',
                          controller: _pin,
                          hint: '482910',
                          keyboardType: TextInputType.number,
                        ),
                        if (_pinError != null) ...[
                          const SizedBox(height: 6),
                          Text(_pinError!, style: KabaType.bodySm(color: KabaColors.error)),
                        ],
                        const SizedBox(height: 8),
                        KabaButton.primary(
                          label: 'Valider le pick-up',
                          onPressed: () => _confirm(active),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: KabaSpacing.xl),
                KabaButton.outline(
                  label: 'Me déconnecter',
                  onPressed: () => ref.read(courierSessionProvider.notifier).signOut(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

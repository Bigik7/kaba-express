import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kaba_core/kaba_core.dart';
import 'package:kaba_design_system/kaba_design_system.dart';

import '../auth/staff_session.dart';

enum ZoneScope { all, own }

class ZonesScreen extends ConsumerStatefulWidget {
  const ZonesScreen({super.key, required this.scope});

  final ZoneScope scope;

  @override
  ConsumerState<ZonesScreen> createState() => _ZonesScreenState();
}

class _ZonesScreenState extends ConsumerState<ZonesScreen> {
  List<CourierProfile> _couriers = const [];
  List<ZoneAdminAccount> _admins = const [];
  List<Ride> _rides = const [];
  var _section = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final account = ref.read(staffSessionProvider);
    final gateway = ref.read(kabaGatewayProvider);
    final zone = zoneByCode(account?.zoneCode ?? '');
    final couriers = await gateway.couriers(zoneId: widget.scope == ZoneScope.own ? zone?.id : null);
    final rides = await gateway.rides(zoneCode: widget.scope == ZoneScope.own ? account?.zoneCode : null);
    final admins = account?.role == UserRole.superAdmin ? await gateway.zoneAdmins() : <ZoneAdminAccount>[];
    if (!mounted) return;
    setState(() {
      _couriers = couriers;
      _rides = rides;
      _admins = admins;
    });
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(staffSessionProvider);
    final zones = widget.scope == ZoneScope.all
        ? lomeZones
        : lomeZones.where((zone) => zone.code == account?.zoneCode).toList();
    final superAdmin = account?.role == UserRole.superAdmin;

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: _section,
            backgroundColor: KabaColors.surfaceContainerLowest,
            labelType: NavigationRailLabelType.all,
            onDestinationSelected: (value) => setState(() => _section = value),
            destinations: const [
              NavigationRailDestination(icon: Icon(Icons.map_outlined), label: Text('Zones')),
              NavigationRailDestination(icon: Icon(Icons.two_wheeler), label: Text('Livreurs')),
              NavigationRailDestination(icon: Icon(Icons.route), label: Text('Courses')),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(KabaSpacing.marginLg),
              children: [
                KabaCurvedHeader(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              superAdmin ? 'Vue consolidée' : 'Ma zone',
                              style: KabaType.headlineLg(color: KabaColors.onHeader),
                            ),
                            Text(
                              account?.fullName ?? '',
                              style: KabaType.bodyMd(color: KabaColors.primaryFixed),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => ref.read(staffSessionProvider.notifier).signOut(),
                        child: Text('Déconnexion', style: KabaType.labelLg(color: KabaColors.onHeader)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: KabaSpacing.md),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: 180,
                      child: KabaKpiCard(
                        label: 'Zones',
                        value: '${zones.length}',
                        background: KabaColors.pastelPeach,
                      ),
                    ),
                    SizedBox(
                      width: 180,
                      child: KabaKpiCard(
                        label: 'Livreurs',
                        value: '${_couriers.length}',
                        background: KabaColors.pastelMint,
                      ),
                    ),
                    SizedBox(
                      width: 180,
                      child: KabaKpiCard(
                        label: 'Courses',
                        value: '${_rides.length}',
                        background: KabaColors.pastelAmber,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: KabaSpacing.md),
                KabaCard(
                  child: Text(
                    superAdmin
                        ? 'Toutes les zones du Grand Lomé. Le découpage, les admins et les transferts définitifs sont réservés au Super Admin.'
                        : 'Périmètre limité à votre zone. Le cloisonnement est appliqué côté serveur : un admin ne peut pas gérer la zone d’un collègue.',
                    style: KabaType.bodyMd(),
                  ),
                ),
                const SizedBox(height: KabaSpacing.lg),
                if (_section == 0) ...[
                  for (final zone in zones) ...[
                    KabaCard(
                      color: KabaColors.pastelSky,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          KabaZoneBadge(code: zone.code, name: zone.name),
                          const SizedBox(height: KabaSpacing.sm),
                          Text(zone.hubName, style: KabaType.titleMd()),
                          const SizedBox(height: 4),
                          Text(
                            zone.neighborhoods.join(' · '),
                            style: KabaType.bodySm(color: KabaColors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: KabaSpacing.sm),
                  ],
                  if (superAdmin) ...[
                    const SizedBox(height: KabaSpacing.md),
                    Text('Admins de zone', style: KabaType.headlineSm()),
                    const SizedBox(height: KabaSpacing.sm),
                    for (final admin in _admins) ...[
                      KabaCard(
                        child: Row(
                          children: [
                            Expanded(child: Text(admin.fullName ?? admin.phone, style: KabaType.titleMd())),
                            KabaZoneBadge(code: admin.zoneCode, name: admin.zoneName),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ] else if (_section == 1) ...[
                  Text('Livreurs', style: KabaType.headlineSm()),
                  const SizedBox(height: KabaSpacing.sm),
                  for (final courier in _couriers) ...[
                    KabaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(courier.fullName ?? courier.phone, style: KabaType.titleMd()),
                          Text(
                            courier.employmentType.label,
                            style: KabaType.bodySm(color: KabaColors.onSurfaceVariant),
                          ),
                          const SizedBox(height: 6),
                          KabaZoneBadge(
                            code: courier.homeZoneCode ?? '—',
                            name: courier.homeZoneName ?? 'Non affectée',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ] else ...[
                  Text('Suivi des courses', style: KabaType.headlineSm()),
                  const SizedBox(height: KabaSpacing.sm),
                  for (final ride in _rides) ...[
                    KabaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              KabaStatusBadge(
                                kind: ride.isActive ? KabaDeliveryBadge.enRoute : KabaDeliveryBadge.livre,
                                label: ride.statusLabel,
                              ),
                              const Spacer(),
                              Text(ride.id, style: KabaType.labelMd()),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('${ride.pickup} → ${ride.dropoff}', style: KabaType.titleMd()),
                          Text(
                            '${ride.vehicle.label} · ${ride.zoneCode} · ${KabaPrice.format(ride.priceFcfa)}',
                            style: KabaType.bodySm(color: KabaColors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

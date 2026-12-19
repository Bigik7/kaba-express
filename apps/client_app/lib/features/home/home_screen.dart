import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kaba_core/kaba_core.dart';
import 'package:kaba_design_system/kaba_design_system.dart';

import '../auth/session_controller.dart';
import '../rides/rides_controller.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, this.initialTab = 0});

  final int initialTab;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late int _index = widget.initialTab;
  var _fabOpen = false;
  var _rideFilter = 0;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(ridesProvider.notifier).refresh());
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openRide(RideVehicle vehicle) {
    setState(() => _fabOpen = false);
    context.go('/nouvelle-course?vehicule=${vehicle.wire}');
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final rides = ref.watch(ridesProvider);
    return Scaffold(
      body: Stack(
        children: [
          switch (_index) {
            1 => _TrackingTab(
                rides: rides,
                onChanged: () => ref.read(ridesProvider.notifier).refresh(),
              ),
            2 => _RidesTab(
                rides: rides,
                filter: _rideFilter,
                search: _search,
                onFilter: (value) => setState(() => _rideFilter = value),
                onSearch: () => setState(() {}),
              ),
            3 => _ProfilePage(
                name: session?.fullName ?? 'Client Kaba',
                phone: session?.phone ?? '',
                onSignOut: () => ref.read(sessionProvider.notifier).signOut(),
              ),
            _ => _HomeBody(
                greeting: session?.greetingName ?? 'à Lomé',
                rides: rides,
                onRide: _openRide,
                onFollow: () => setState(() => _index = 1),
              ),
          },
          if (_index == 0 || (_index == 1 && activeRideOf(rides) == null))
            Positioned(
              right: 16,
              bottom: 16,
              child: KabaVehicleFab(
                open: _fabOpen,
                onToggle: () => setState(() => _fabOpen = !_fabOpen),
                options: [
                  for (final vehicle in RideVehicle.values)
                    KabaFabOption(
                      label: vehicle.label,
                      subtitle: vehicle.subtitle,
                      glyph: _glyph(vehicle),
                      onTap: () => _openRide(vehicle),
                    ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: KabaBottomNav(
        currentIndex: _index,
        onTap: (value) => setState(() {
          _index = value;
          _fabOpen = false;
        }),
        items: const [
          KabaNavItem(icon: Icons.home, label: 'Accueil'),
          KabaNavItem(icon: Icons.near_me, label: 'Suivi'),
          KabaNavItem(icon: Icons.inventory_2_outlined, label: 'Courses'),
          KabaNavItem(icon: Icons.person, label: 'Profil'),
        ],
      ),
    );
  }
}

KabaVehicleGlyph _glyph(RideVehicle vehicle) => switch (vehicle) {
      RideVehicle.moto => KabaVehicleGlyph.moto,
      RideVehicle.tricycle => KabaVehicleGlyph.tricycle,
      RideVehicle.fourgon => KabaVehicleGlyph.fourgon,
      RideVehicle.camionnette => KabaVehicleGlyph.camionnette,
      RideVehicle.pickup => KabaVehicleGlyph.pickup,
      RideVehicle.camion => KabaVehicleGlyph.camion,
    };

Color _pastel(RideVehicle vehicle) => switch (vehicle) {
      RideVehicle.moto => KabaColors.pastelPeach,
      RideVehicle.tricycle => KabaColors.pastelAmber,
      RideVehicle.fourgon => KabaColors.pastelMint,
      RideVehicle.camionnette => KabaColors.pastelSky,
      RideVehicle.pickup => KabaColors.pastelSand,
      RideVehicle.camion => KabaColors.pastelClay,
    };

class _HomeBody extends StatelessWidget {
  const _HomeBody({
    required this.greeting,
    required this.rides,
    required this.onRide,
    required this.onFollow,
  });

  final String greeting;
  final List<Ride> rides;
  final ValueChanged<RideVehicle> onRide;
  final VoidCallback onFollow;

  @override
  Widget build(BuildContext context) {
    final active = activeRideOf(rides);
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        KabaCurvedHeader(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: KabaColors.tertiaryFixed,
                    child: Text(
                      greeting.isEmpty ? 'K' : greeting.characters.first.toUpperCase(),
                      style: KabaType.titleMd(color: KabaColors.onTertiaryFixed),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Bonjour, $greeting',
                      style: KabaType.titleMd(color: KabaColors.onHeader),
                    ),
                  ),
                  const Icon(Icons.notifications_none, color: KabaColors.onHeader),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Un colis à envoyer ?',
                      style: KabaType.displayLg(color: KabaColors.onHeader),
                    ),
                  ),
                  const KabaVehicleArt(glyph: KabaVehicleGlyph.moto, size: 108),
                ],
              ),
              const SizedBox(height: 18),
              KabaAddressBar(onPressed: () => onRide(RideVehicle.moto)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (active != null) ...[
                KabaActiveRideCard(
                  caption: active.id,
                  title: active.statusLabel,
                  route: '${active.pickup} → ${active.dropoff}',
                  onFollow: onFollow,
                ),
                const SizedBox(height: 20),
              ],
              Text('Choisissez un véhicule', style: KabaType.headlineSm()),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        KabaVehicleCard(
                          key: const Key('vehicle-moto'),
                          title: RideVehicle.moto.label,
                          subtitle: RideVehicle.moto.subtitle,
                          glyph: KabaVehicleGlyph.moto,
                          background: _pastel(RideVehicle.moto),
                          tall: true,
                          onTap: () => onRide(RideVehicle.moto),
                        ),
                        const SizedBox(height: 12),
                        KabaVehicleCard(
                          title: RideVehicle.fourgon.label,
                          subtitle: RideVehicle.fourgon.subtitle,
                          glyph: KabaVehicleGlyph.fourgon,
                          background: _pastel(RideVehicle.fourgon),
                          onTap: () => onRide(RideVehicle.fourgon),
                        ),
                        const SizedBox(height: 12),
                        KabaVehicleCard(
                          title: RideVehicle.camion.label,
                          subtitle: RideVehicle.camion.subtitle,
                          glyph: KabaVehicleGlyph.camion,
                          background: _pastel(RideVehicle.camion),
                          onTap: () => onRide(RideVehicle.camion),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      children: [
                        KabaVehicleCard(
                          title: RideVehicle.tricycle.label,
                          subtitle: RideVehicle.tricycle.subtitle,
                          glyph: KabaVehicleGlyph.tricycle,
                          background: _pastel(RideVehicle.tricycle),
                          onTap: () => onRide(RideVehicle.tricycle),
                        ),
                        const SizedBox(height: 12),
                        KabaVehicleCard(
                          title: RideVehicle.camionnette.label,
                          subtitle: RideVehicle.camionnette.subtitle,
                          glyph: KabaVehicleGlyph.camionnette,
                          background: _pastel(RideVehicle.camionnette),
                          onTap: () => onRide(RideVehicle.camionnette),
                        ),
                        const SizedBox(height: 12),
                        KabaVehicleCard(
                          title: RideVehicle.pickup.label,
                          subtitle: RideVehicle.pickup.subtitle,
                          glyph: KabaVehicleGlyph.pickup,
                          background: _pastel(RideVehicle.pickup),
                          onTap: () => onRide(RideVehicle.pickup),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TrackingTab extends ConsumerWidget {
  const _TrackingTab({required this.rides, required this.onChanged});

  final List<Ride> rides;
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = activeRideOf(rides);
    if (active == null) {
      return ListView(
        padding: const EdgeInsets.all(KabaSpacing.marginLg),
        children: [
          const SizedBox(height: 48),
          const Icon(Icons.near_me_outlined, size: 48, color: KabaColors.action),
          const SizedBox(height: 12),
          Text('Aucune course à suivre', style: KabaType.headlineMd(), textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            'Dès qu’un livreur prend une course, son avancement s’affiche ici.',
            style: KabaType.bodyMd(color: KabaColors.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      );
    }
    return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: KabaColors.primary,
            borderRadius: BorderRadius.circular(KabaRadii.xl),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('EN DIRECT', style: KabaType.labelSm(color: KabaColors.primaryFixed)),
                  const Spacer(),
                  Text(active.id, style: KabaType.labelMd(color: KabaColors.onPrimary)),
                ],
              ),
              const SizedBox(height: 8),
              Text(active.statusLabel, style: KabaType.headlineLg(color: KabaColors.onPrimary)),
              const SizedBox(height: 4),
              Text(
                'Votre demande est envoyée.',
                style: KabaType.bodySm(color: KabaColors.primaryFixed),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  _LiveChip(KabaPrice.format(active.priceFcfa)),
                  _LiveChip('${active.durationMin} min'),
                ],
              ),
              const SizedBox(height: 16),
              KabaRideTimeline(currentIndex: active.timelineIndex),
            ],
          ),
        ),
        const SizedBox(height: 16),
        KabaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Départ', style: KabaType.labelMd(color: KabaColors.onSurfaceVariant)),
              Text(active.pickup, style: KabaType.titleMd()),
              const SizedBox(height: 8),
              Text('Arrivée', style: KabaType.labelMd(color: KabaColors.onSurfaceVariant)),
              Text(active.dropoff, style: KabaType.titleMd()),
              const SizedBox(height: 8),
              Text(
                active.courierName == null
                    ? 'Recherche d’un livreur'
                    : '${active.courierName} · ${active.vehicle.label}',
                style: KabaType.bodyMd(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        KabaButton.primary(
          label: 'Voir sur la carte →',
          onPressed: () {},
        ),
        const SizedBox(height: 12),
        KabaPickupCard(
          qrData: active.qrPayload,
          pin: active.pin,
          onCancel: () async {
            await ref.read(ridesProvider.notifier).cancel(active.id);
            await onChanged();
          },
        ),
        if (kabaDemoMode) ...[
          const SizedBox(height: 12),
          KabaButton.secondary(
            key: const Key('demo-advance'),
            label: 'Étape suivante',
            onPressed: () async {
              await ref.read(ridesProvider.notifier).advance(active.id);
              await onChanged();
            },
          ),
        ],
      ],
    );
  }
}

class _LiveChip extends StatelessWidget {
  const _LiveChip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: KabaColors.primaryContainer,
        borderRadius: BorderRadius.circular(KabaRadii.full),
      ),
      child: Text(label, style: KabaType.labelMd(color: KabaColors.onPrimary)),
    );
  }
}

class _RidesTab extends StatelessWidget {
  const _RidesTab({
    required this.rides,
    required this.filter,
    required this.search,
    required this.onFilter,
    required this.onSearch,
  });

  final List<Ride> rides;
  final int filter;
  final TextEditingController search;
  final ValueChanged<int> onFilter;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final query = search.text.trim().toLowerCase();
    final visible = rides.where((ride) {
      final matchesFilter = switch (filter) {
        1 => ride.isActive,
        2 => !ride.isActive,
        _ => true,
      };
      final haystack = '${ride.pickup} ${ride.dropoff} ${ride.id} ${ride.statusLabel}'.toLowerCase();
      return matchesFilter && (query.isEmpty || haystack.contains(query));
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(KabaSpacing.margin),
      children: [
        Text('Courses', style: KabaType.headlineLg()),
        const SizedBox(height: 12),
        TextField(
          controller: search,
          onChanged: (_) => onSearch(),
          decoration: InputDecoration(
            hintText: 'Rechercher une course…',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: KabaColors.surfaceContainerLowest,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(KabaRadii.full),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            for (final entry in ['Toutes', 'En cours', 'Terminées'].indexed)
              KabaFilterChip(
                label: entry.$2,
                selected: filter == entry.$1,
                onSelected: (_) => onFilter(entry.$1),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (visible.isEmpty)
          Text('Aucune course pour ce filtre.', style: KabaType.bodyMd(color: KabaColors.onSurfaceVariant)),
        for (final ride in visible) ...[
          KabaCard(
            child: Row(
              children: [
                KabaVehicleArt(glyph: _glyph(ride.vehicle), size: 64),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      KabaStatusBadge(
                        kind: ride.isActive ? KabaDeliveryBadge.enRoute : KabaDeliveryBadge.livre,
                        label: ride.statusLabel,
                      ),
                      const SizedBox(height: 6),
                      Text('${ride.pickup} → ${ride.dropoff}', style: KabaType.titleMd()),
                      Text(ride.vehicle.label, style: KabaType.bodySm(color: KabaColors.onSurfaceVariant)),
                    ],
                  ),
                ),
                KabaPrice(ride.priceFcfa, compact: true),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage({required this.name, required this.phone, required this.onSignOut});

  final String name;
  final String phone;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(KabaSpacing.margin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Profil', style: KabaType.headlineLg()),
          const SizedBox(height: KabaSpacing.md),
          KabaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: KabaType.headlineSm()),
                const SizedBox(height: 4),
                Text(phone, style: KabaType.bodyMd(color: KabaColors.onSurfaceVariant)),
                const SizedBox(height: KabaSpacing.sm),
                const KabaZoneBadge(code: 'LOM', name: 'Grand Lomé'),
              ],
            ),
          ),
          const Spacer(),
          KabaButton.outline(label: 'Se déconnecter', onPressed: onSignOut),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:kaba_design_system/kaba_design_system.dart';

void main() {
  runApp(const KabaGalleryApp());
}

class KabaGalleryApp extends StatelessWidget {
  const KabaGalleryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Charte Lomé Urban Courier',
      theme: KabaTheme.light(),
      debugShowCheckedModeBanner: false,
      home: const GalleryScreen(),
    );
  }
}

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  var _nav = 0;
  var _chip = 0;
  final _field = TextEditingController();

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Charte Lomé Urban Courier')),
      body: ListView(
        padding: const EdgeInsets.all(KabaSpacing.margin),
        children: [
          Text('KABA Express', style: KabaType.displayLg()),
          Text(
            'Vitrine des composants de la charte.',
            style: KabaType.bodyMd(color: KabaColors.onSurfaceVariant),
          ),
          const SizedBox(height: KabaSpacing.lg),
          Text('Boutons', style: KabaType.headlineSm()),
          const SizedBox(height: KabaSpacing.sm),
          KabaButton.primary(label: 'Confirmer la course', onPressed: () {}),
          const SizedBox(height: KabaSpacing.sm),
          KabaButton.secondary(label: 'Appeler le livreur', onPressed: () {}),
          const SizedBox(height: KabaSpacing.sm),
          KabaButton.outline(label: 'Modifier l’adresse', onPressed: () {}),
          const SizedBox(height: KabaSpacing.sm),
          KabaButton.ghost(label: 'Annuler', onPressed: () {}),
          const SizedBox(height: KabaSpacing.lg),
          Text('Champ et OTP', style: KabaType.headlineSm()),
          const SizedBox(height: KabaSpacing.sm),
          KabaTextField(label: 'Adresse', controller: _field, hint: 'Tokoin, Lomé'),
          const SizedBox(height: KabaSpacing.md),
          const KabaOtpField(),
          const SizedBox(height: KabaSpacing.lg),
          Text('Statuts', style: KabaType.headlineSm()),
          const SizedBox(height: KabaSpacing.sm),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              KabaStatusBadge(kind: KabaDeliveryBadge.enRoute),
              KabaStatusBadge(kind: KabaDeliveryBadge.livre),
              KabaStatusBadge(kind: KabaDeliveryBadge.express),
              KabaZoneBadge(code: 'LOM-TOK', name: 'Tokoin / Hédzranawoé'),
              KabaGpsIndicator(sharing: true),
              KabaGpsIndicator(sharing: false),
            ],
          ),
          const SizedBox(height: KabaSpacing.lg),
          Text('Prix', style: KabaType.headlineSm()),
          const KabaPrice(1750),
          const SizedBox(height: KabaSpacing.lg),
          Text('Filtres', style: KabaType.headlineSm()),
          const SizedBox(height: KabaSpacing.sm),
          Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < 3; i++)
                KabaFilterChip(
                  label: ['Colis', 'Repas', 'Pharmacie'][i],
                  selected: _chip == i,
                  onSelected: (_) => setState(() => _chip = i),
                ),
            ],
          ),
          const SizedBox(height: KabaSpacing.lg),
          const KabaCard(
            child: Text('Carte niveau 1 — résumé de course'),
          ),
          const SizedBox(height: KabaSpacing.lg),
          Text('Parcours course', style: KabaType.headlineSm()),
          const SizedBox(height: KabaSpacing.sm),
          KabaCurvedHeader(
            child: Text('Un colis à envoyer ?', style: KabaType.headlineLg(color: KabaColors.onHeader)),
          ),
          const SizedBox(height: KabaSpacing.sm),
          KabaAddressBar(onPressed: () {}),
          const SizedBox(height: KabaSpacing.sm),
          KabaVehicleCard(
            title: 'Moto',
            subtitle: 'Petit colis, rapide',
            glyph: KabaVehicleGlyph.moto,
            background: KabaColors.pastelPeach,
            tall: true,
            onTap: () {},
          ),
          const SizedBox(height: KabaSpacing.sm),
          KabaActiveRideCard(
            title: 'Recherche livreur',
            route: 'Tokoin → Adidogomé',
            onFollow: () {},
          ),
          const SizedBox(height: KabaSpacing.sm),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: KabaColors.primary,
              borderRadius: BorderRadius.circular(KabaRadii.lg),
            ),
            child: const KabaRideTimeline(currentIndex: 1),
          ),
          const SizedBox(height: KabaSpacing.sm),
          const KabaPickupCard(qrData: 'KABA-PICKUP:KB-16:482910', pin: '482910'),
          const SizedBox(height: 80),
        ],
      ),
      bottomNavigationBar: KabaBottomNav(
        currentIndex: _nav,
        onTap: (value) => setState(() => _nav = value),
        items: const [
          KabaNavItem(icon: Icons.home, label: 'Accueil'),
          KabaNavItem(icon: Icons.near_me, label: 'Suivi'),
          KabaNavItem(icon: Icons.person, label: 'Profil'),
        ],
      ),
    );
  }
}

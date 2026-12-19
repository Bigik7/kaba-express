import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:kaba_design_system/kaba_design_system.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(KabaSpacing.margin),
          child: Column(
            children: [
              const Spacer(),
              const _Mark(),
              const SizedBox(height: KabaSpacing.sm),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: 'KABA ', style: KabaType.displayLg()),
                    TextSpan(
                      text: 'Express',
                      style: KabaType.displayLg(color: KabaColors.primaryContainer),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: KabaSpacing.xs),
              Text(
                'Livreurs salariés et partenaires certifiés à Lomé',
                style: KabaType.bodyMd(color: KabaColors.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: KabaSpacing.lg),
              const _PromiseCard(),
              const Spacer(),
              KabaButton.primary(
                key: const Key('welcome-start'),
                label: 'Commencer',
                icon: Icons.arrow_forward,
                pill: true,
                onPressed: () => context.go('/auth?mode=signup'),
              ),
              const SizedBox(height: KabaSpacing.xs),
              KabaButton.ghost(
                label: 'J’ai déjà un compte',
                onPressed: () => context.go('/auth?mode=login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: KabaColors.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Icon(Icons.bolt, color: KabaColors.onPrimary, size: 36),
    );
  }
}

class _PromiseCard extends StatelessWidget {
  const _PromiseCard();

  @override
  Widget build(BuildContext context) {
    return const KabaCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              KabaStatusBadge(kind: KabaDeliveryBadge.express, label: 'Lomé Express'),
              KabaStatusBadge(kind: KabaDeliveryBadge.livre, label: '< 25 min'),
            ],
          ),
          SizedBox(height: KabaSpacing.md),
          Icon(Icons.two_wheeler, size: 64, color: KabaColors.onSurface),
          SizedBox(height: KabaSpacing.sm),
          _Districts(),
          SizedBox(height: KabaSpacing.sm),
          Text(
            'Salariés de la flotte et partenaires certifiés, mêmes standards de formation et de tenue.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              package: 'kaba_design_system',
              fontSize: 13,
              height: 18 / 13,
              color: KabaColors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _Districts extends StatelessWidget {
  const _Districts();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Tokoin', style: KabaType.labelSm(color: KabaColors.onSurfaceVariant)),
        const Icon(Icons.arrow_forward, size: 14, color: KabaColors.primaryContainer),
        Text('Adidogomé', style: KabaType.labelSm(color: KabaColors.onSurfaceVariant)),
        const Icon(Icons.arrow_forward, size: 14, color: KabaColors.primaryContainer),
        Text('Bè', style: KabaType.labelSm(color: KabaColors.onSurfaceVariant)),
      ],
    );
  }
}

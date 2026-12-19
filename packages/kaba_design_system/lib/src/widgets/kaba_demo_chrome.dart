import 'package:material_ui/material_ui.dart';

import '../tokens/kaba_tokens.dart';

class KabaDemoBanner extends StatelessWidget {
  const KabaDemoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: KabaColors.primaryFixed,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            'Mode démo — code OTP : 123456',
            textAlign: TextAlign.center,
            style: KabaType.labelSm(color: KabaColors.onPrimaryFixed),
          ),
        ),
      ),
    );
  }
}

class KabaDemoAccounts extends StatelessWidget {
  const KabaDemoAccounts({super.key, required this.lines});

  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: KabaColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(KabaRadii.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Comptes de test', style: KabaType.labelSm(color: KabaColors.onSurfaceVariant)),
          const SizedBox(height: 4),
          for (final line in lines)
            Text(line, style: KabaType.bodySm(color: KabaColors.onSurface)),
        ],
      ),
    );
  }
}

/// Sur un grand écran, centre l’app mobile dans un cadre de téléphone.
class KabaPhoneFrame extends StatelessWidget {
  const KabaPhoneFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 520) return child;
        final height = constraints.maxHeight > 940 ? 900.0 : constraints.maxHeight - 32;
        return ColoredBox(
          color: KabaColors.surfaceDim,
          child: Center(
            child: Container(
              width: 400,
              height: height,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: KabaColors.surface,
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: KabaColors.cardBorder),
                boxShadow: KabaElevation.level3,
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

Widget kabaDemoShell({required Widget? child, bool phoneFrame = false}) {
  final framed = Column(
    children: [
      const KabaDemoBanner(),
      Expanded(child: child ?? const SizedBox.shrink()),
    ],
  );
  if (!phoneFrame) return framed;
  return KabaPhoneFrame(child: framed);
}

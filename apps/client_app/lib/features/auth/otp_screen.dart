import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kaba_core/kaba_core.dart';
import 'package:kaba_design_system/kaba_design_system.dart';

import 'session_controller.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _code = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final error = await ref.read(sessionProvider.notifier).verify(_code.text);
    if (!mounted) return;
    setState(() => _error = error);
    if (error == null) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final phone = ref.watch(sessionProvider.notifier).pendingPhone ?? 'votre numéro';
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Modifier le numéro',
          onPressed: () => context.go('/auth'),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(KabaSpacing.margin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Vérification', style: KabaType.headlineLg()),
              const SizedBox(height: KabaSpacing.xs),
              Text(
                'Saisissez le code à 6 chiffres envoyé au $phone.',
                style: KabaType.bodyMd(color: KabaColors.onSurfaceVariant),
              ),
              const SizedBox(height: KabaSpacing.lg),
              KabaOtpField(controller: _code, onCompleted: (_) => _verify()),
              if (_error != null) ...[
                const SizedBox(height: KabaSpacing.sm),
                Text(_error!, style: KabaType.bodySm(color: KabaColors.error)),
              ],
              const SizedBox(height: KabaSpacing.md),
              if (!kabaDemoMode)
                Text(
                  'Mode développement : le code est ${DevOtp.code}.',
                  style: KabaType.bodySm(color: KabaColors.onSurfaceVariant),
                ),
              const Spacer(),
              KabaButton.secondary(
                label: 'Renvoyer par SMS',
                onPressed: () => setState(() => _error = null),
              ),
              const SizedBox(height: KabaSpacing.sm),
              KabaButton.secondary(
                label: 'Renvoyer par WhatsApp',
                onPressed: () => setState(() => _error = null),
              ),
              const SizedBox(height: KabaSpacing.sm),
              KabaButton.primary(
                key: const Key('verify-otp'),
                label: 'Vérifier',
                onPressed: _verify,
              ),
              TextButton(
                onPressed: () => context.go('/auth'),
                child: Text('Modifier le numéro', style: KabaType.labelMd(color: KabaColors.action)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

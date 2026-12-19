import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kaba_core/kaba_core.dart';
import 'package:kaba_design_system/kaba_design_system.dart';

import 'courier_session.dart';

class CourierLoginScreen extends ConsumerStatefulWidget {
  const CourierLoginScreen({super.key});

  @override
  ConsumerState<CourierLoginScreen> createState() => _CourierLoginScreenState();
}

class _CourierLoginScreenState extends ConsumerState<CourierLoginScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  var _asked = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _request() async {
    final error = await ref.read(courierSessionProvider.notifier).start(_phone.text);
    if (!mounted) return;
    setState(() {
      _error = error;
      _asked = error == null;
    });
  }

  Future<void> _verify() async {
    final error = await ref.read(courierSessionProvider.notifier).verify(_code.text);
    if (!mounted) return;
    setState(() => _error = error);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(KabaSpacing.marginLg),
          children: [
            const SizedBox(height: KabaSpacing.xl),
            Text('Kaba Livreur', style: KabaType.displayLg()),
            const SizedBox(height: KabaSpacing.xs),
            Text(
              'Salariés de la flotte et partenaires freelances.',
              style: KabaType.bodyMd(color: KabaColors.onSurfaceVariant),
            ),
            if (kabaDemoMode) ...[
              const SizedBox(height: KabaSpacing.md),
              const KabaDemoAccounts(
                lines: [
                  'Salarié flotte : 90 10 00 01 (Kodjo Afanou)',
                  'Partenaire : 90 10 00 02 (Afi Dosseh)',
                ],
              ),
            ],
            const SizedBox(height: KabaSpacing.lg),
            KabaTextField(
              label: 'Numéro de téléphone',
              controller: _phone,
              hint: '90 10 00 01',
              keyboardType: TextInputType.phone,
              prefix: Text('+228', style: KabaType.labelLg()),
            ),
            const SizedBox(height: KabaSpacing.md),
            if (_asked) ...[
              Text('Code à 6 chiffres', style: KabaType.labelMd()),
              const SizedBox(height: KabaSpacing.xs),
              KabaOtpField(controller: _code),
              const SizedBox(height: KabaSpacing.sm),
              if (!kabaDemoMode)
                Text(
                  'Mode développement : ${DevOtp.code}',
                  style: KabaType.bodySm(color: KabaColors.onSurfaceVariant),
                ),
            ],
            if (_error != null) ...[
              const SizedBox(height: KabaSpacing.sm),
              Text(_error!, style: KabaType.bodySm(color: KabaColors.error)),
            ],
            const SizedBox(height: KabaSpacing.lg),
            KabaButton.primary(
              key: const Key('courier-continue'),
              label: _asked ? 'Prendre mon service' : 'Recevoir le code',
              onPressed: _asked ? _verify : _request,
            ),
          ],
        ),
      ),
    );
  }
}

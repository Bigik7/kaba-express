import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kaba_core/kaba_core.dart';
import 'package:kaba_design_system/kaba_design_system.dart';

import 'staff_session.dart';

class StaffLoginScreen extends ConsumerStatefulWidget {
  const StaffLoginScreen({super.key});

  @override
  ConsumerState<StaffLoginScreen> createState() => _StaffLoginScreenState();
}

class _StaffLoginScreenState extends ConsumerState<StaffLoginScreen> {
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
    final error = await ref.read(staffSessionProvider.notifier).start(_phone.text);
    if (!mounted) return;
    setState(() {
      _error = error;
      _asked = error == null;
    });
  }

  Future<void> _verify() async {
    final error = await ref.read(staffSessionProvider.notifier).verify(_code.text);
    if (!mounted) return;
    setState(() => _error = error);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: ListView(
            padding: const EdgeInsets.all(KabaSpacing.marginLg),
            children: [
              const SizedBox(height: 48),
              Text('Back-office', style: KabaType.displayLg()),
              const SizedBox(height: KabaSpacing.xs),
              Text(
                'Super Admin : vue multi-zones. Admin de zone : périmètre cloisonné.',
                style: KabaType.bodyMd(color: KabaColors.onSurfaceVariant),
              ),
              if (kabaDemoMode) ...[
                const SizedBox(height: KabaSpacing.md),
                const KabaDemoAccounts(
                  lines: [
                    'Super Admin : 90 00 00 01 (Ama Seka)',
                    'Admin Tokoin : 90 00 00 12 (Esi Lawson)',
                  ],
                ),
              ],
              const SizedBox(height: KabaSpacing.lg),
              KabaTextField(
                label: 'Numéro de téléphone',
                controller: _phone,
                hint: '90 00 00 01',
                keyboardType: TextInputType.phone,
                prefix: Text('+228', style: KabaType.labelLg()),
              ),
              if (_asked) ...[
                const SizedBox(height: KabaSpacing.md),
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
                key: const Key('staff-continue'),
                label: _asked ? 'Entrer' : 'Recevoir le code',
                onPressed: _asked ? _verify : _request,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

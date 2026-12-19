import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kaba_core/kaba_core.dart';
import 'package:kaba_design_system/kaba_design_system.dart';

import 'session_controller.dart';

class PhoneScreen extends ConsumerStatefulWidget {
  const PhoneScreen({super.key, required this.signup});

  final bool signup;

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends ConsumerState<PhoneScreen> {
  late bool _signup = widget.signup;
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _referral = TextEditingController();
  String? _error;
  var _whatsapp = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _referral.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final error = await ref.read(sessionProvider.notifier).start(
          rawPhone: _phone.text,
          signup: _signup,
          fullName: _signup ? _name.text : null,
          channel: _whatsapp ? 'whatsapp' : 'sms',
        );
    if (!mounted) return;
    setState(() => _error = error);
    if (error == null) {
      context.go('/otp');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Retour',
          onPressed: () => context.go('/'),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(KabaSpacing.margin),
          children: [
            Text(
              _signup ? 'Créer un compte' : 'Se connecter',
              style: KabaType.headlineLg(),
            ),
            const SizedBox(height: KabaSpacing.xs),
            Text(
              'Entrez votre numéro togolais pour recevoir un code par SMS ou WhatsApp.',
              style: KabaType.bodyMd(color: KabaColors.onSurfaceVariant),
            ),
            if (kabaDemoMode) ...[
              const SizedBox(height: KabaSpacing.md),
              const KabaDemoAccounts(
                lines: [
                  'Client : 90 20 00 01 (Mawuli Abalo)',
                  'Un autre numéro à 8 chiffres crée un compte.',
                ],
              ),
            ],
            const SizedBox(height: KabaSpacing.lg),
            _ModeTabs(
              signup: _signup,
              onChanged: (value) => setState(() {
                _signup = value;
                _error = null;
              }),
            ),
            const SizedBox(height: KabaSpacing.lg),
            if (_signup) ...[
              KabaTextField(label: 'Nom complet', controller: _name, hint: 'Ama Mensah'),
              const SizedBox(height: KabaSpacing.md),
            ],
            KabaTextField(
              key: const Key('phone-field'),
              label: 'Numéro de téléphone',
              controller: _phone,
              hint: '90 00 00 00',
              keyboardType: TextInputType.phone,
              errorText: _error,
              prefix: Text('+228', style: KabaType.labelLg()),
            ),
            if (_signup) ...[
              const SizedBox(height: KabaSpacing.md),
              KabaTextField(
                label: 'Code de parrainage (facultatif)',
                controller: _referral,
                hint: 'KABA24',
              ),
            ],
            const SizedBox(height: KabaSpacing.lg),
            KabaButton.primary(
              key: const Key('continue-auth'),
              label: _signup ? 'Créer mon compte KABA' : 'Recevoir le code',
              onPressed: _submit,
            ),
            const SizedBox(height: KabaSpacing.sm),
            KabaButton.secondary(
              label: _whatsapp ? 'Code demandé via WhatsApp' : 'Recevoir le code via WhatsApp',
              onPressed: () => setState(() => _whatsapp = true),
            ),
            const SizedBox(height: KabaSpacing.lg),
            Text(
              'En continuant, vous acceptez les conditions d’utilisation de Kaba Express.',
              style: KabaType.bodySm(color: KabaColors.onSurfaceVariant),
            ),
            const SizedBox(height: KabaSpacing.md),
            TextButton(
              onPressed: () {
                showDialog<void>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text('Devenir livreur', style: KabaType.headlineSm()),
                    content: Text(
                      'Kaba recrute des salariés de la flotte et des partenaires freelances certifiés. Les deux statuts suivent les mêmes standards de formation et de tenue.',
                      style: KabaType.bodyMd(),
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer')),
                    ],
                  ),
                );
              },
              child: Text('Devenir livreur', style: KabaType.labelLg(color: KabaColors.action)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeTabs extends StatelessWidget {
  const _ModeTabs({required this.signup, required this.onChanged});

  final bool signup;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: KabaColors.surfaceContainer,
        borderRadius: BorderRadius.circular(KabaRadii.md),
      ),
      child: Row(
        children: [
          _Tab(label: 'Se connecter', selected: !signup, onTap: () => onChanged(false)),
          _Tab(label: 'Créer un compte', selected: signup, onTap: () => onChanged(true)),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Material(
          color: selected ? KabaColors.surfaceContainerLowest : Colors.transparent,
          borderRadius: BorderRadius.circular(KabaRadii.base),
          child: InkWell(
            borderRadius: BorderRadius.circular(KabaRadii.base),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(label, textAlign: TextAlign.center, style: KabaType.labelMd()),
            ),
          ),
        ),
      ),
    );
  }
}

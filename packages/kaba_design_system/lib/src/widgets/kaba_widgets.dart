import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../tokens/kaba_tokens.dart';

enum KabaButtonVariant { primary, secondary, outline, ghost }

class KabaButton extends StatelessWidget {
  const KabaButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
    this.pill = true,
  }) : variant = KabaButtonVariant.primary;

  const KabaButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
    this.pill = true,
  }) : variant = KabaButtonVariant.secondary;

  const KabaButton.outline({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
    this.pill = true,
  }) : variant = KabaButtonVariant.outline;

  const KabaButton.ghost({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
    this.pill = true,
  }) : variant = KabaButtonVariant.ghost;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;
  final bool pill;
  final KabaButtonVariant variant;

  double get _height => switch (variant) {
        KabaButtonVariant.primary => KabaSpacing.buttonPrimary,
        KabaButtonVariant.ghost => KabaSpacing.buttonGhost,
        _ => KabaSpacing.buttonSecondary,
      };

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(pill ? KabaRadii.full : KabaRadii.md);
    final enabled = onPressed != null;
    final (bg, fg, border) = switch (variant) {
      KabaButtonVariant.primary => (KabaColors.action, KabaColors.onPrimary, KabaColors.action),
      KabaButtonVariant.secondary => (
          KabaColors.surfaceContainerLowest,
          KabaColors.onSurface,
          KabaColors.cardBorder,
        ),
      KabaButtonVariant.outline => (
          Colors.transparent,
          KabaColors.action,
          KabaColors.action,
        ),
      KabaButtonVariant.ghost => (Colors.transparent, KabaColors.action, Colors.transparent),
    };

    final child = _TapScale(
      onPressed: onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        height: _height,
        width: expand ? double.infinity : null,
        padding: EdgeInsets.symmetric(horizontal: expand ? 16 : 16),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: enabled ? bg : bg.withValues(alpha: 0.5),
          borderRadius: radius,
          border: Border.all(
            color: variant == KabaButtonVariant.secondary || variant == KabaButtonVariant.outline
                ? border
                : Colors.transparent,
            width: variant == KabaButtonVariant.secondary ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (expand)
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: KabaType.labelLg(color: enabled ? fg : fg.withValues(alpha: 0.5)),
                ),
              )
            else
              Text(label, style: KabaType.labelLg(color: enabled ? fg : fg.withValues(alpha: 0.5))),
            if (icon != null) ...[
              const SizedBox(width: 8),
              Icon(icon, size: 20, color: enabled ? fg : fg.withValues(alpha: 0.5)),
            ],
          ],
        ),
      ),
    );
    return Semantics(button: true, enabled: enabled, label: label, child: child);
  }
}

class _TapScale extends StatefulWidget {
  const _TapScale({required this.onPressed, required this.child});

  final VoidCallback? onPressed;
  final Widget child;

  @override
  State<_TapScale> createState() => _TapScaleState();
}

class _TapScaleState extends State<_TapScale> {
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.onPressed == null ? null : (_) => setState(() => _pressed = true),
      onTapUp: widget.onPressed == null ? null : (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onPressed,
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1,
        duration: const Duration(milliseconds: 80),
        child: widget.child,
      ),
    );
  }
}

class KabaTextField extends StatelessWidget {
  const KabaTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.errorText,
    this.keyboardType,
    this.prefix,
    this.onChanged,
    this.textInputAction,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? errorText;
  final TextInputType? keyboardType;
  final Widget? prefix;
  final ValueChanged<String>? onChanged;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: KabaType.labelMd()),
        const SizedBox(height: KabaSpacing.xs),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          onChanged: onChanged,
          textInputAction: textInputAction,
          style: KabaType.bodyLg(),
          cursorColor: KabaColors.action,
          decoration: InputDecoration(
            hintText: hint,
            errorText: errorText,
            prefixIcon: prefix == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(left: 12, right: 8),
                    child: prefix,
                  ),
            prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
            filled: true,
            fillColor: KabaColors.inputFill,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            constraints: const BoxConstraints(minHeight: KabaSpacing.input),
            border: _border(KabaColors.cardBorder),
            enabledBorder: _border(Colors.transparent),
            focusedBorder: _border(KabaColors.action),
            errorBorder: _border(KabaColors.error),
            focusedErrorBorder: _border(KabaColors.error),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(KabaRadii.md),
      borderSide: BorderSide(color: color),
    );
  }
}

class KabaOtpField extends StatefulWidget {
  const KabaOtpField({
    super.key,
    this.length = 6,
    this.controller,
    this.onChanged,
    this.onCompleted,
  });

  final int length;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;

  @override
  State<KabaOtpField> createState() => _KabaOtpFieldState();
}

class _KabaOtpFieldState extends State<KabaOtpField> {
  late final TextEditingController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(_onChanged);
  }

  void _onChanged() {
    final value = _controller.text;
    widget.onChanged?.call(value);
    if (value.length == widget.length) {
      widget.onCompleted?.call(value);
    }
    setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = _controller.text;
    return SizedBox(
      height: 56,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            children: [
              for (var i = 0; i < widget.length; i++)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i == widget.length - 1 ? 0 : 8),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: KabaColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(KabaRadii.md),
                        border: Border.all(
                          color: i == value.length ? KabaColors.action : KabaColors.cardBorder,
                          width: i == value.length ? 1.5 : 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          i < value.length ? value[i] : '',
                          style: KabaType.headlineMd(),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          TextField(
            key: const Key('kaba-otp-input'),
            controller: _controller,
            keyboardType: TextInputType.number,
            maxLength: widget.length,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            showCursor: false,
            enableInteractiveSelection: false,
            style: const TextStyle(color: Colors.transparent, fontSize: 1),
            cursorColor: Colors.transparent,
            decoration: const InputDecoration(
              counterText: '',
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}

class KabaCard extends StatelessWidget {
  const KabaCard({
    super.key,
    required this.child,
    this.level = 1,
    this.padding,
    this.color,
  });

  final Widget child;
  final int level;
  final EdgeInsetsGeometry? padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final shadow = switch (level) {
      3 => KabaElevation.level3,
      2 => KabaElevation.level2,
      _ => KabaElevation.level1,
    };
    final pad = padding ??
        EdgeInsets.all(level >= 2 ? KabaSpacing.lg : KabaSpacing.md);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? KabaColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(KabaRadii.lg),
        border: Border.all(color: color == null ? KabaColors.cardBorder : color!.withValues(alpha: 0)),
        boxShadow: shadow,
      ),
      child: Padding(padding: pad, child: child),
    );
  }
}

enum KabaDeliveryBadge { enRoute, livre, express, confirmee, annulee }

class KabaStatusBadge extends StatelessWidget {
  const KabaStatusBadge({super.key, required this.kind, this.label});

  final KabaDeliveryBadge kind;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, fallback) = switch (kind) {
      KabaDeliveryBadge.enRoute => (
          KabaColors.badgeEnRouteBg,
          KabaColors.badgeEnRouteText,
          'En route',
        ),
      KabaDeliveryBadge.livre => (
          KabaColors.badgeLivreBg,
          KabaColors.badgeLivreText,
          'Livré',
        ),
      KabaDeliveryBadge.express => (
          KabaColors.badgeExpressBg,
          KabaColors.badgeExpressText,
          'Express',
        ),
      KabaDeliveryBadge.confirmee => (
          KabaColors.secondaryContainer,
          KabaColors.onSecondaryContainer,
          'Confirmée',
        ),
      KabaDeliveryBadge.annulee => (
          KabaColors.errorContainer,
          KabaColors.onErrorContainer,
          'Annulée',
        ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(KabaRadii.full)),
      child: Text(label ?? fallback, style: KabaType.labelSm(color: fg)),
    );
  }
}

class KabaZoneBadge extends StatelessWidget {
  const KabaZoneBadge({
    super.key,
    required this.code,
    required this.name,
    this.active = true,
  });

  final String code;
  final String name;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final fg = active ? KabaColors.onSecondaryContainer : KabaColors.onSurfaceVariant;
    final bg = active ? KabaColors.secondaryContainer : KabaColors.surfaceContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(KabaRadii.full)),
      child: Text('$code · $name', style: KabaType.labelSm(color: fg)),
    );
  }
}

class KabaNavItem {
  const KabaNavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

class KabaBottomNav extends StatelessWidget {
  const KabaBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<KabaNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: KabaColors.surfaceContainerLowest,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: KabaColors.cardBorder)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: KabaSpacing.navBar,
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: InkWell(
                      onTap: () => onTap(i),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            items[i].icon,
                            size: 24,
                            color: i == currentIndex ? KabaColors.action : KabaColors.navInactive,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            items[i].label,
                            style: KabaType.labelSm(
                              color: i == currentIndex ? KabaColors.action : KabaColors.navInactive,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            width: 4,
                            height: 4,
                            decoration: BoxDecoration(
                              color: i == currentIndex ? KabaColors.action : Colors.transparent,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class KabaGpsIndicator extends StatelessWidget {
  const KabaGpsIndicator({super.key, required this.sharing, this.online = true});

  final bool sharing;
  final bool online;

  @override
  Widget build(BuildContext context) {
    final String label;
    final Color color;
    if (!online) {
      label = 'Hors ligne';
      color = KabaColors.navInactive;
    } else if (sharing) {
      label = 'Position partagée';
      color = KabaColors.secondary;
    } else {
      label = 'Position non partagée';
      color = KabaColors.navInactive;
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: KabaType.labelSm(color: color)),
      ],
    );
  }
}

class KabaFilterChip extends StatelessWidget {
  const KabaFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? KabaColors.action : KabaColors.surfaceContainerLowest,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? KabaColors.action : KabaColors.cardBorder),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => onSelected(!selected),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: KabaSpacing.chip),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: KabaType.labelMd(
                  color: selected ? KabaColors.onPrimary : KabaColors.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class KabaPrice extends StatelessWidget {
  const KabaPrice(this.amountXof, {super.key, this.compact = false});

  final int amountXof;
  final bool compact;

  static String format(int amount) {
    final negative = amount < 0;
    final digits = amount.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write('\u00A0');
      }
      buffer.write(digits[i]);
    }
    return '${negative ? '-' : ''}$buffer\u00A0FCFA';
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      format(amountXof),
      style: compact ? KabaType.titleMd() : KabaType.currency(),
    );
  }
}

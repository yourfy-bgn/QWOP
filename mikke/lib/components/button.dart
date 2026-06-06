import 'package:flutter/material.dart';

enum ShadButtonVariant { primary, secondary, destructive, ghost }

class ShadButton extends StatelessWidget {
  const ShadButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = ShadButtonVariant.primary,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final ShadButtonVariant variant;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final style = switch (variant) {
      ShadButtonVariant.primary => FilledButton.styleFrom(
          backgroundColor: const Color(0xFF111111),
          foregroundColor: Colors.white,
        ),
      ShadButtonVariant.secondary => OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF111111),
          side: const BorderSide(color: Color(0xFFE5E5E5)),
        ),
      ShadButtonVariant.destructive => OutlinedButton.styleFrom(
          foregroundColor: colors.error,
          side: BorderSide(color: colors.error.withValues(alpha: 0.35)),
        ),
      ShadButtonVariant.ghost => TextButton.styleFrom(
          foregroundColor: const Color(0xFF111111),
        ),
    };

    final child = icon == null
        ? Text(label)
        : label.isEmpty
            ? Icon(icon, size: 18)
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18),
              const SizedBox(width: 8),
              Text(label),
            ],
          );

    final button = switch (variant) {
      ShadButtonVariant.primary => FilledButton(onPressed: onPressed, style: style, child: child),
      ShadButtonVariant.ghost => TextButton(onPressed: onPressed, style: style, child: child),
      _ => OutlinedButton(onPressed: onPressed, style: style, child: child),
    };

    return SizedBox(
      width: expand ? double.infinity : null,
      height: 44,
      child: button,
    );
  }
}

class ShadIconButton extends StatelessWidget {
  const ShadIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.variant = ShadButtonVariant.primary,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final ShadButtonVariant variant;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isPrimary = variant == ShadButtonVariant.primary;
    final isDestructive = variant == ShadButtonVariant.destructive;

    final button = Material(
      color: isPrimary ? const Color(0xFF111111) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: isDestructive ? colors.error.withValues(alpha: 0.35) : const Color(0xFFE5E5E5),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onPressed,
        child: Center(
          child: Icon(
            icon,
            size: 20,
            color: isPrimary ? Colors.white : isDestructive ? colors.error : const Color(0xFF111111),
          ),
        ),
      ),
    );

    final sized = SizedBox(width: 48, height: 48, child: button);
    if (tooltip == null) return sized;
    return Tooltip(message: tooltip!, child: sized);
  }
}

import 'package:flutter/material.dart';

// -------------------------------------------------------------
// Page Wrapper (equivalent to full screen container)
// -------------------------------------------------------------
class Page extends StatelessWidget {
  final Widget child;
  final String? className;

  const Page({super.key, required this.child, this.className});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(child: child);
  }
}

// -------------------------------------------------------------
// Toast
// -------------------------------------------------------------
enum ToastType { success, error }

class Toast extends StatelessWidget {
  final bool visible;
  final String message;
  final ToastType type;

  const Toast({
    super.key,
    required this.visible,
    required this.message,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = type == ToastType.success
        ? const Color(0xFF22C55E)
        : const Color(0xFFEF4444);

    if (!visible) return const SizedBox.shrink();

    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: const Duration(milliseconds: 300),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.25),
              blurRadius: 12,
            )
          ],
        ),
        child: Row(
          children: [
            Icon(
              type == ToastType.success ? Icons.check_circle : Icons.error,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------
// Bottom Sheet
// -------------------------------------------------------------
class BottomSheetX extends StatelessWidget {
  final bool isOpen;
  final VoidCallback onClose;
  final String title;
  final Widget child;

  const BottomSheetX({
    super.key,
    required this.isOpen,
    required this.onClose,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (!isOpen) return const SizedBox.shrink();

    return Stack(
      children: [
        GestureDetector(
          onTap: onClose,
          child: Container(
            color: Colors.black.withValues(alpha: 0.4),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxHeight: 600),
            padding: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(28),
                topRight: Radius.circular(28),
              ),
              boxShadow: [
                BoxShadow(
                  offset: const Offset(0, -6),
                  blurRadius: 30,
                  color: Colors.black.withValues(alpha: 0.15),
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                      ),
                      IconButton(
                        onPressed: onClose,
                        icon: const Icon(Icons.close, color: Color(0xFF9CA3AF)),
                      )
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: child,
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// -------------------------------------------------------------
// Card
// -------------------------------------------------------------
class Card extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final bool active;
  final EdgeInsets padding;
  final EdgeInsets margin;

  const Card({
    super.key,
    required this.child,
    this.onTap,
    this.active = false,
    this.padding = const EdgeInsets.all(20),
    this.margin = const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: margin,
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: active
                ? const Color(0xFF3FBF7F).withValues(alpha: 0.3)
                : const Color(0xFFE5E7EB),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: active ? 0.08 : 0.04),
              blurRadius: active ? 12 : 8,
              offset: const Offset(0, 3),
            )
          ],
        ),
        child: child,
      ),
    );
  }
}

// -------------------------------------------------------------
// Button
// -------------------------------------------------------------
enum ButtonVariant { primary, secondary, outline, ghost }

class Button extends StatelessWidget {
  final String label;
  final ButtonVariant variant;
  final bool loading;
  final bool danger;
  final IconData? icon;
  final VoidCallback? onTap;

  const Button({
    super.key,
    required this.label,
    this.variant = ButtonVariant.primary,
    this.onTap,
    this.loading = false,
    this.icon,
    this.danger = false,
  });

  Color _variantColor() {
    if (danger) return const Color(0xFFE11D48);
    switch (variant) {
      case ButtonVariant.primary:
        return const Color(0xFF3FBF7F);
      case ButtonVariant.secondary:
        return Colors.white;
      case ButtonVariant.outline:
        return Colors.white;
      case ButtonVariant.ghost:
        return Colors.transparent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = variant == ButtonVariant.primary
        ? _variantColor()
        : variant == ButtonVariant.secondary
            ? Colors.white
            : Colors.transparent;

    final fg = variant == ButtonVariant.primary
        ? Colors.white
        : variant == ButtonVariant.ghost
            ? const Color(0xFF9CA3AF)
            : Colors.black;

    return GestureDetector(
      onTap: loading ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: variant == ButtonVariant.outline
              ? Border.all(color: const Color(0xFF3FBF7F), width: 2)
              : null,
          boxShadow: variant == ButtonVariant.primary
              ? [
                  BoxShadow(
                    color: _variantColor().withValues(alpha: 0.3),
                    blurRadius: 12,
                  )
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            else if (icon != null) ...[
              Icon(icon, size: 18, color: fg),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: fg,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------
// Input
// -------------------------------------------------------------
class Input extends StatelessWidget {
  final String? label;
  final Widget? right;
  final TextEditingController controller;

  const Input({
    super.key,
    this.label,
    this.right,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(label!,
                style: const TextStyle(
                    color: Color(0xFF9CA3AF),
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
          ),
        Stack(
          children: [
            TextField(
              controller: controller,
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFF3F4F6),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide:
                      const BorderSide(color: Color(0xFF3FBF7F), width: 2),
                ),
              ),
            ),
            if (right != null)
              Positioned(
                right: 12,
                top: 12,
                child: right!,
              )
          ],
        ),
      ],
    );
  }
}

// -------------------------------------------------------------
// Select Dropdown
// -------------------------------------------------------------
class Select extends StatelessWidget {
  final String? label;
  final List<Map<String, String>> options;
  final String value;
  final ValueChanged<String> onChanged;

  const Select({
    super.key,
    this.label,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(label!,
                style: const TextStyle(
                    color: Color(0xFF9CA3AF),
                    fontSize: 13,
                    fontWeight: FontWeight.w500)),
          ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(14),
          ),
          child: DropdownButton<String>(
            value: value,
            items: options
                .map((opt) => DropdownMenuItem(
                      value: opt["value"],
                      child: Text(opt["label"]!),
                    ))
                .toList(),
            onChanged: (val) {
              if (val != null) onChanged(val);
            },
            underline: const SizedBox(),
            style: const TextStyle(fontSize: 14, color: Colors.black),
          ),
        )
      ],
    );
  }
}

// -------------------------------------------------------------
// Header
// -------------------------------------------------------------
class Header extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final IconData? leftIcon;
  final IconData? rightIcon;
  final VoidCallback? onLeftClick;
  final VoidCallback? onRightClick;

  const Header({
    super.key,
    this.title,
    this.subtitle,
    this.leftIcon,
    this.rightIcon,
    this.onLeftClick,
    this.onRightClick,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          if (leftIcon != null)
            GestureDetector(
              onTap: onLeftClick,
              child: Icon(leftIcon, size: 24),
            ),
          Expanded(
            child: Column(
              children: [
                if (title != null)
                  Text(
                    title!,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
              ],
            ),
          ),
          if (rightIcon != null)
            GestureDetector(
              onTap: onRightClick,
              child: Icon(rightIcon, size: 22),
            ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------
// Badge
// -------------------------------------------------------------
class Badge extends StatelessWidget {
  final String status;

  const Badge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final colorMap = {
      "pending": [Colors.orange.shade100, Colors.orange.shade700],
      "approved": [Colors.green.shade100, Colors.green.shade700],
      "rejected": [Colors.red.shade100, Colors.red.shade700],
      "paid": [Colors.blue.shade100, Colors.blue.shade700],
    };

    final colors = colorMap[status]!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: colors[0],
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: colors[1],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------
// Segmented Control
// -------------------------------------------------------------
class SegmentedOption {
  final String value;
  final String label;

  const SegmentedOption(this.value, this.label);
}

class SegmentedControl extends StatelessWidget {
  final List<SegmentedOption> options;
  final String value;
  final ValueChanged<String> onChanged;

  const SegmentedControl({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: options.map((opt) {
          final active = opt.value == value;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(opt.value),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 5,
                          )
                        ]
                      : null,
                ),
                child: Text(
                  opt.label,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: active
                        ? const Color(0xFF111827)
                        : const Color(0xFF9CA3AF),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

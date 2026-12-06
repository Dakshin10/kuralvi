import 'package:flutter/material.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// Crisp two-figure collective emblem used in the forest top bar.
class KuralviCollectiveMark extends StatelessWidget {
  const KuralviCollectiveMark({this.size = 28, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      excludeSemantics: true,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _CollectiveMarkPainter()),
      ),
    );
  }
}

class _CollectiveMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final coral = Paint()
      ..color = const Color(0xFFE07A5F)
      ..style = PaintingStyle.fill;
    final turmeric = Paint()
      ..color = const Color(0xFFF2B340)
      ..style = PaintingStyle.fill;

    // Back figure (coral) on the left.
    canvas.drawCircle(Offset(w * 0.34, h * 0.25), w * 0.14, coral);
    final leftBody = Path()
      ..moveTo(w * 0.10, h * 0.88)
      ..quadraticBezierTo(w * 0.10, h * 0.44, w * 0.36, h * 0.44)
      ..quadraticBezierTo(w * 0.54, h * 0.44, w * 0.56, h * 0.88)
      ..close();
    canvas.drawPath(leftBody, coral);

    // Front figure (turmeric) slightly right and forward.
    final rightBody = Path()
      ..moveTo(w * 0.38, h * 0.90)
      ..quadraticBezierTo(w * 0.40, h * 0.47, w * 0.64, h * 0.47)
      ..quadraticBezierTo(w * 0.88, h * 0.47, w * 0.88, h * 0.90)
      ..close();
    canvas
      ..drawCircle(Offset(w * 0.64, h * 0.29), w * 0.14, turmeric)
      ..drawPath(rightBody, turmeric);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// One tab option inside [KuralviUnderlineTabs].
class KuralviUnderlineTabItem<T> {
  const KuralviUnderlineTabItem({required this.value, required this.label});

  final T value;
  final String label;
}

/// Clean underline tab strip matching the redesigned Leader screens:
/// equal-width 48dp tabs, crisp 2.5dp forest active underline and hairline.
class KuralviUnderlineTabs<T> extends StatelessWidget {
  const KuralviUnderlineTabs({
    required this.selected,
    required this.items,
    required this.onChanged,
    super.key,
  });

  final T selected;
  final List<KuralviUnderlineTabItem<T>> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        textScaler: media.textScaler.clamp(maxScaleFactor: 1.35),
      ),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: KuralviColors.border)),
        ),
        child: Row(
          children: [
            for (final item in items)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: item.value == selected,
                  label: item.label,
                  excludeSemantics: true,
                  child: InkWell(
                    onTap: () => onChanged(item.value),
                    child: Container(
                      constraints: const BoxConstraints(
                        minHeight: KuralviSpacing.minTouchTarget,
                      ),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                        horizontal: KuralviSpacing.s4,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            width: 2.5,
                            color: item.value == selected
                                ? KuralviColors.primary
                                : KuralviColors.transparent,
                          ),
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          item.label,
                          maxLines: 1,
                          style: KuralviTypography.label.copyWith(
                            fontSize: 15,
                            fontWeight: item.value == selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: item.value == selected
                                ? KuralviColors.primary
                                : KuralviColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

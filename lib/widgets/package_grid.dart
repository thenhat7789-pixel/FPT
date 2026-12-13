import 'package:flutter/material.dart';

/// Lưới thẻ gói cước tự co giãn theo bề rộng màn hình.
class PackageGrid<T> extends StatelessWidget {
  const PackageGrid({
    super.key,
    required this.packages,
    required this.builder,
    this.maxColumns = 3,
    this.spacing = 16,
  });

  final List<T> packages;
  final Widget Function(BuildContext, T) builder;
  final int maxColumns;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 980
            ? maxColumns
            : width >= 640
                ? (maxColumns >= 2 ? 2 : 1)
                : 1;
        final itemWidth = (width - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in packages)
              SizedBox(
                width: itemWidth,
                child: builder(context, item),
              ),
          ],
        );
      },
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CustomSvgWidget extends StatelessWidget {
  final Color? color;
  final String icon; // asset path OR URL
  final double? height;
  final Function()? onTap;
  final EdgeInsetsGeometry padding;
  final double? width;
  final BoxFit fit;
  final bool isColorFiltered;

  const CustomSvgWidget({
    super.key,
    this.color,
    required this.icon,
    this.height,
    this.onTap,
    this.padding = EdgeInsets.zero,
    this.isColorFiltered = true,
    this.width,
    this.fit = BoxFit.contain,
  });

  bool get _isNetwork =>
      icon.startsWith('http://') || icon.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    final ColorFilter? filter = isColorFiltered
        ? ColorFilter.mode(color ?? Colors.white, BlendMode.srcIn)
        : null;

    final Widget svg = _isNetwork
        ? SvgPicture.network(
            icon,
            height: height,
            width: width,
            fit: fit,
            colorFilter: filter,
          )
        : SvgPicture.asset(
            icon,
            height: height,
            width: width,
            fit: fit,
            colorFilter: filter,
          );

    final Widget svgWidget = Padding(padding: padding, child: svg);

    if (onTap == null) {
      return svgWidget;
    }

    return InkWell(onTap: onTap, child: svgWidget);
  }
}

import 'package:material_ui/material_ui.dart';

import '../../core/constants/colors.dart';
import '../../core/constants/dimensions.dart';
import '../../core/constants/enums.dart';
import '../../core/constants/icons.dart';
import '../../core/constants/typography.dart';
import 'custom_svg_widget.dart';
import 'custom_text.dart';

class CustomButton extends StatelessWidget {
  final ButtonType type;
  final EdgeInsetsGeometry? padding;
  final String title;
  final bool isDisable;
  final String? icon;
  final VoidCallback onPressed;
  final Color? color;
  final Color? textColor;
  final Color? borderColor;
  final Color? iconColor;
  final double? width;
  final double? height;
  final double? borderRadius;
  final double iconSize;
  final double? fontSize;
  final FontWeight? fontWeight;
  final bool isIconAtFirst;
  final bool isLoading;

  final bool isColorFiltered;

  const CustomButton({
    super.key,
    this.padding,
    required this.type,
    this.title = "",
    this.isIconAtFirst = false,
    this.isDisable = false,
    this.icon,
    required this.onPressed,
    this.color,
    this.fontWeight,
    this.textColor,
    this.borderColor,
    this.iconColor,
    this.width,
    this.height,
    this.borderRadius = 15,
    this.iconSize = 10.0,
    this.fontSize = 18.0,
    this.isColorFiltered = true,
    this.isLoading = false,
  }) : assert(
          (type == ButtonType.icon && icon != null) ||
              (type != ButtonType.icon),
          'Icon is required for icon button, text is required for text/outline button',
        );

  @override
  Widget build(BuildContext context) {
    switch (type) {
      case ButtonType.text:
        return _NobigoButton(
          padding: padding,
          isColorFiltered: isColorFiltered,
          title: title,
          onPressed: onPressed,
          isDisable: isDisable || isLoading,
          textColor: textColor ?? AppColors.kWhite,
          color: color ?? AppColors.kBlack,
          width: width ?? double.infinity,
          height: height ?? 55,
          borderRadius: 12,
          fontSize: fontSize ?? FontSize.kS16,
          fontWeight: fontWeight ?? FontWeight.w700,
          isLoading: isLoading,
        );

      case ButtonType.outline:
        final outlineColor = (isDisable || isLoading)
            ? (color ?? AppColors.kBlack).withAlpha(80)
            : (color ?? AppColors.kBlack);
        return SizedBox(
          width: width,
          height: height ?? 48,
          child: OutlinedButton(
            onPressed: (isDisable || isLoading) ? null : onPressed,
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: outlineColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius!),
              ),
            ),
            child: isLoading
                ? const CircularProgressIndicator(
                    strokeWidth: 4,
                    color: AppColors.kPrimary,
                  )
                : CustomText(
                    text: title,
                    style: customTextStyle(
                      color: textColor != null
                          ? ((isDisable || isLoading)
                              ? textColor!.withAlpha(80)
                              : textColor!)
                          : outlineColor,
                      fontSize: fontSize,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        );

      case ButtonType.icon:
        return _NobigoButton(
          padding: padding,
          isColorFiltered: isColorFiltered,
          title: title,
          onPressed: onPressed,
          isDisable: isDisable || isLoading,
          color: (isDisable || isLoading)
              ? (color ?? AppColors.kBlack).withAlpha(80)
              : (color ?? AppColors.kBlack),
          textColor: textColor ?? AppColors.kWhite,
          width: width ?? double.infinity,
          height: height ?? 50,
          borderRadius: borderRadius ?? 12,
          fontSize: fontSize ?? FontSize.kS14,
          fontWeight: fontWeight ?? FontWeight.w700,
          icon: icon,
          iconSize: iconSize,
          iconColor: iconColor ?? Colors.white,
          isIconAtFirst: isIconAtFirst,
          isLoading: isLoading,
        );

      case ButtonType.progress:
        return _ProgressButton(
          title: title,
          onPressed: onPressed,
          background: color ?? AppColors.kBlack,
          textColor: textColor ?? AppColors.kWhite,
          width: width ?? double.infinity,
          height: height ?? 50,
          radius: borderRadius ?? 12,
        );

      case ButtonType.round:
        return _RoundButton(
          onPressed: onPressed,
          isDisable: isDisable || isLoading,
          isLoading: isLoading,
          background: (isDisable || isLoading)
              ? (color ?? AppColors.kBlack).withAlpha(80)
              : (color ?? AppColors.kBlack),
          contentColor: textColor ?? AppColors.kWhite,
          size: width ?? height ?? 88,
          icon: icon,
          iconSize: iconSize <= 10 ? 16 : iconSize,
          arrowText: title.isEmpty ? "➜" : title,
          fontSize: FontSize.kS14,
        );
    }
  }
}

class _NobigoButton extends StatefulWidget {
  final String title;
  final bool isColorFiltered;
  final VoidCallback onPressed;
  final bool isDisable;
  final Color color;
  final Color textColor;
  final double width;
  final double height;
  final double borderRadius;
  final double fontSize;
  final FontWeight fontWeight;
  final String? icon;
  final double iconSize;
  final bool isIconAtFirst;
  final Color iconColor;
  final bool isLoading;
  final EdgeInsetsGeometry? padding;

  const _NobigoButton({
    required this.title,
    required this.onPressed,
    required this.isDisable,
    required this.color,
    this.isColorFiltered = true,
    required this.textColor,
    required this.width,
    required this.height,
    required this.borderRadius,
    required this.fontSize,
    required this.fontWeight,
    this.icon,
    this.iconSize = 10.0,
    this.iconColor = Colors.white,
    this.isIconAtFirst = false,
    this.isLoading = false,
    this.padding,
  });

  @override
  State<_NobigoButton> createState() => _NobigoButtonState();
}

class _NobigoButtonState extends State<_NobigoButton> {
  bool get _isInteractionDisabled => widget.isDisable || widget.isLoading;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _isInteractionDisabled ? null : widget.onPressed,
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: _isInteractionDisabled
              ? widget.color.withAlpha(128)
              : widget.color,
          borderRadius: BorderRadius.circular(widget.borderRadius),
        ),
        alignment: Alignment.center,
        padding: widget.padding ?? const EdgeInsets.symmetric(horizontal: 15),
        child: IgnorePointer(
          child: widget.isLoading
              ? const CircularProgressIndicator(
                  strokeWidth: 4,
                  color: AppColors.kWhite,
                )
              : _buildContent(),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (widget.icon == null) {
      return CustomText(
        text: widget.title,
        style: customTextStyle(
          color: widget.textColor,
          fontSize: widget.fontSize,
          fontWeight: widget.fontWeight,
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.isIconAtFirst) ...[
          CustomSvgWidget(
            padding: EdgeInsets.zero,
            icon: widget.icon ?? "",
            height: widget.iconSize,
            isColorFiltered: widget.isColorFiltered,
            color: widget.iconColor,
          ),
          Gap.sh0,
        ],
        CustomText(
          text: widget.title,
          style: customTextStyle(
            color: widget.textColor,
            fontSize: widget.fontSize,
            fontWeight: widget.fontWeight,
          ),
        ),
        Gap.sh1,
        if (!widget.isIconAtFirst)
          CustomSvgWidget(
            icon: widget.icon ?? "",
            height: widget.iconSize,
            color: widget.iconColor,
          ),
      ],
    );
  }
}

class _ProgressButton extends StatefulWidget {
  final String title;
  final VoidCallback onPressed;
  final Color background;
  final Color textColor;
  final double width;
  final double height;
  final double radius;

  const _ProgressButton({
    required this.title,
    required this.onPressed,
    required this.background,
    required this.textColor,
    required this.width,
    required this.height,
    required this.radius,
  });

  @override
  State<_ProgressButton> createState() => _ProgressButtonState();
}

class _ProgressButtonState extends State<_ProgressButton>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  bool isEnabled = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        if (mounted) {
          setState(() {
            isEnabled = true;
          });
        }
      }
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isInteractionDisabled => !isEnabled;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _isInteractionDisabled ? null : widget.onPressed,
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: Stack(
          children: [
            Container(
              width: widget.width,
              height: widget.height,
              decoration: BoxDecoration(
                color: AppColors.kTransparent,
                borderRadius: BorderRadius.circular(widget.radius),
              ),
              alignment: Alignment.center,
              child: Text(
                widget.title,
                style: TextStyle(
                  color: widget.textColor.withValues(alpha: .5),
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(widget.radius),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    widthFactor: _animation.value,
                    child: Container(
                      width: widget.width,
                      height: widget.height,
                      decoration: BoxDecoration(
                        color: widget.background,
                        borderRadius: BorderRadius.circular(widget.radius),
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            widget.title,
                            style: TextStyle(
                              color: widget.textColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          Gap.sh1,
                          IgnorePointer(
                            child: CustomSvgWidget(
                              icon: kRightArrowIcon,
                              height: 12,
                              color: AppColors.kWhite,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundButton extends StatefulWidget {
  final VoidCallback onPressed;
  final bool isDisable;
  final bool isLoading;
  final Color background;
  final Color contentColor;
  final double size;
  final String? icon;
  final double iconSize;
  final String arrowText;
  final double fontSize;

  const _RoundButton({
    required this.onPressed,
    required this.isDisable,
    required this.isLoading,
    required this.background,
    required this.contentColor,
    required this.size,
    required this.icon,
    required this.iconSize,
    required this.arrowText,
    required this.fontSize,
  });

  @override
  State<_RoundButton> createState() => _RoundButtonState();
}

class _RoundButtonState extends State<_RoundButton> {
  bool get _isInteractionDisabled => widget.isDisable || widget.isLoading;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _isInteractionDisabled ? null : widget.onPressed,
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.background,
        ),
        alignment: Alignment.center,
        child: IgnorePointer(
          child: widget.isLoading
              ? const CircularProgressIndicator(
                  strokeWidth: 4,
                  color: AppColors.kWhite,
                )
              : widget.icon != null
                  ? CustomSvgWidget(
                      icon: widget.icon!,
                      height: widget.iconSize,
                      width: widget.iconSize,
                      color: widget.contentColor,
                    )
                  : CustomText(
                      text: widget.arrowText,
                      color: widget.contentColor,
                      fontSize: widget.fontSize,
                      fontWeight: FontWeight.w700,
                      textHeight: 0.85,
                    ),
        ),
      ),
    );
  }
}

import 'package:blood_link/themes/colors.dart';
import 'package:material_ui/material_ui.dart';

class CustomDropdownWidget extends StatelessWidget {
  final String? label;
  final List<String> items;
  final String? value;
  final String? hint;
  final ValueChanged<String?>? onChanged;
  final Widget? icon;
  final double? padding;

  const CustomDropdownWidget({
    super.key,
    this.label,
    required this.items,
    this.value,
    this.hint,
    this.onChanged,
    this.icon,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label ?? "",
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: value,
          hint: hint != null
              ? Text(hint!, style: const TextStyle(fontSize: 14))
              : null,
          onChanged: onChanged,
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item, style: const TextStyle(fontSize: 14)),
            );
          }).toList(),
          decoration: InputDecoration(
            prefixIcon: icon != null
                ? Padding(
                    padding: EdgeInsets.symmetric(horizontal: padding ?? 12.0),
                    child: SizedBox(
                      height: 20,
                      width: 20,
                      child: icon,
                    ),
                  )
                : null,
            prefixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 0,
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: MyColors.primaryColor),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

/// خانة بحث موحدة فوق القوايم.
class SearchBox extends StatelessWidget {
  final String hint;
  final ValueChanged<String> onChanged;
  final double width;
  const SearchBox({super.key, required this.hint, required this.onChanged, this.width = 260});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        child: TextField(
          onChanged: onChanged,
          decoration: InputDecoration(
              hintText: hint,
              prefixIcon: const Icon(Icons.search, size: 20),
              isDense: true,
              border: const OutlineInputBorder()),
        ),
      );
}

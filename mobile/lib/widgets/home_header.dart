import 'package:material_ui/material_ui.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.searchController,
    required this.searchFocusNode,
    this.compact = false,
  });

  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          height: compact ? 72 : 178,
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF9867E9), Color(0xFF6654CD)],
            ),
            borderRadius: BorderRadius.only(bottomLeft: Radius.circular(32)),
          ),
          child: compact
              ? null
              : const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hi Guy!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Where are you going next?',
                      style: TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ],
                ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(24, compact ? 12 : 142, 24, 8),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x08000000),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: TextField(
              controller: searchController,
              focusNode: searchFocusNode,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => FocusScope.of(context).unfocus(),
              style: const TextStyle(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Search your destination',
                hintStyle: const TextStyle(color: Color(0xFF9999A5)),
                prefixIcon: const Icon(Icons.search, size: 22),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: searchController,
                  builder: (context, value, child) => value.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: searchController.clear,
                          icon: const Icon(Icons.close, size: 18),
                        ),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 18),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

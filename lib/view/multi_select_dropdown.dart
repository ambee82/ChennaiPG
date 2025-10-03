import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:who_we/constants/colorconstants.dart';

class MultiSelectDropdown<T> extends StatefulWidget {
  final String title;
  final List<T> values;
  final List<T> initialSelected;
  final String Function(T) itemLabel;
  final ValueChanged<List<T>> onChanged;
  final double? padding;

  const MultiSelectDropdown({
    super.key,
    required this.title,
    required this.values,
    this.initialSelected = const [],
    required this.itemLabel,
    this.padding,
    required this.onChanged,
  });

  @override
  State<MultiSelectDropdown<T>> createState() => _MultiSelectDropdownState<T>();
}

class _MultiSelectDropdownState<T> extends State<MultiSelectDropdown<T>> {
  late List<T> selectedItems;
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool isDropdownOpen = false;

  @override
  void initState() {
    super.initState();
    selectedItems = List.from(widget.initialSelected);
  }

  void _toggleDropdown() {
    if (isDropdownOpen) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  void _openDropdown() {
    final overlay = Overlay.of(context);
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(builder: (context) {
      return Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => _closeDropdown(),
            ),
          ),
          CompositedTransformFollower(
            link: _layerLink,
            showWhenUnlinked: false,
            offset: const Offset(0, 52),
            child: SizedBox(
              width: widget.padding != null ? size.width - 31 : size.width,
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: StatefulBuilder(
                    builder: (context, setStateOverlay) {
                      return ListView(
                        shrinkWrap: true,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        children: widget.values.map((item) {
                          final label = widget.itemLabel(item);
                          return CheckboxListTile(
                            tileColor: Colors.white,
                            value: selectedItems.contains(item),
                            onChanged: (checked) {
                              setState(() {
                                if (checked == true) {
                                  selectedItems.add(item);
                                } else {
                                  selectedItems.remove(item);
                                }
                                widget.onChanged(selectedItems);
                              });
                              setStateOverlay(() {});
                            },
                            title: Text(
                              label,
                              style: GoogleFonts.nunito(fontSize: 16),
                            ),
                            activeColor: AppColors.app_primary_color,
                            controlAffinity: ListTileControlAffinity.leading,
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    });

    overlay.insert(_overlayEntry!);
    setState(() => isDropdownOpen = true);
  }

  void _closeDropdown() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    setState(() => isDropdownOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    String displayText = selectedItems.isEmpty
        ? "Select"
        : selectedItems.map(widget.itemLabel).join(", ");

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: widget.padding ?? 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          Row(
            children: [
              Text(widget.title,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  )),
              const Text("*", style: TextStyle(color: Colors.red)),
            ],
          ),
          const SizedBox(height: 6),
          CompositedTransformTarget(
            link: _layerLink,
            child: GestureDetector(
              onTap: _toggleDropdown,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: const Color(0XFFC7D5FF)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        displayText,
                        style: GoogleFonts.nunito(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: selectedItems.isEmpty
                              ? Colors.grey
                              : Colors.black,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(
                      isDropdownOpen
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: const Color(0XFF9BADE0),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

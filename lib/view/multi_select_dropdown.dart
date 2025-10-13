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
  State<MultiSelectDropdown<T>> createState() => MultiSelectDropdownState<T>();
}

class MultiSelectDropdownState<T> extends State<MultiSelectDropdown<T>> {
  late List<T> selectedItems;
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool isDropdownOpen = false;
  ScrollPosition? _scrollPosition;

  @override
  void initState() {
    super.initState();
    selectedItems = List.from(widget.initialSelected);
  }

  @override
  void dispose() {
    closeDropdown(fromDispose: true);
    super.dispose();
  }

  void _removeScrollListener() {
    _scrollPosition?.removeListener(_onScroll);
    _scrollPosition = null;
  }

  void _onScroll() {
    if (isDropdownOpen) {
      closeDropdown();
    }
  }

  void _toggleDropdown() {
    if (isDropdownOpen) {
      closeDropdown();
    } else {
      openDropdown();
    }
  }

  void openDropdown() {
    final overlay = Overlay.of(context);
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    _removeScrollListener();
    try {
      final scrollableState = Scrollable.maybeOf(context);
      if (scrollableState != null) {
        _scrollPosition = scrollableState.position;
        _scrollPosition!.addListener(_onScroll);
      }
    } catch (e) {
      debugPrint('Could not attach scroll listener: $e');
    }

    _overlayEntry = OverlayEntry(builder: (overlayContext) {
      return NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollUpdateNotification ||
              notification is ScrollStartNotification) {
            closeDropdown();
          }
          return false;
        },
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => closeDropdown(),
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
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: StatefulBuilder(
                      builder: (context, setStateOverlay) {
                        return ListView(
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          children: widget.values.map((item) {
                            return InkWell(
                              onTap: () {
                                final checked = !selectedItems.contains(item);
                                setState(() {
                                  if (checked) {
                                    selectedItems.add(item);
                                  } else {
                                    selectedItems.remove(item);
                                  }
                                  widget.onChanged(selectedItems);
                                });
                                setStateOverlay(() {});
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 0),
                                child: Row(
                                  children: [
                                    Checkbox(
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
                                      activeColor: AppColors.app_primary_color,
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        widget.itemLabel(item),
                                        style: GoogleFonts.nunito(fontSize: 14),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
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
        ),
      );
    });

    overlay.insert(_overlayEntry!);
    setState(() => isDropdownOpen = true);
  }

  void closeDropdown({bool fromDispose = false}) {
    _removeScrollListener();
    _overlayEntry?.remove();
    _overlayEntry = null;
    if (!fromDispose && mounted) {
      setState(() => isDropdownOpen = false);
    } else {
      isDropdownOpen = false;
    }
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

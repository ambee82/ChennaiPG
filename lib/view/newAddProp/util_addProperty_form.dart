import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/appconfigModal.dart';
import 'package:who_we/utils/app_theme.dart';

class PropertyForm<T> extends StatefulWidget {
  final String title;
  final List<T> list;

  final TextEditingController controller;
  final TextEditingController? nameController;
  final String Function(T) displayValue;
  final int Function(T) getId;
  final Function(String)? onvalueUpdate;
  final T? initialValue;
  final TextEditingController? forOthers;
  final bool isPg;

  //final onTapped;

  PropertyForm(
      {Key? key,
      required this.title,
      required this.list,
      required this.controller,
      required this.displayValue,
      required this.getId,
      this.nameController,
      this.onvalueUpdate,
      this.initialValue,
      this.forOthers,
      this.isPg = false
      //this.onTapped,
      })
      : super(key: key);

  @override
  _PropertyFormState<T> createState() => _PropertyFormState<T>();
}

class _PropertyFormState<T> extends State<PropertyForm<T>> {
  T? selectedValue;
  int? selectedId;
  String? displayText;

  bool updateFromParent = true;

  @override
  void initState() {
    super.initState();

    updateFromParent = true;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.initialValue != null && updateFromParent) {
      selectedValue = widget.initialValue;
      selectedId = widget.getId(widget.initialValue!);
      displayText = widget.displayValue(widget.initialValue!);
      widget.controller.text = selectedId.toString();
      if (widget.nameController != null) {
        widget.nameController!.text = displayText!;
      }
    }
    updateFromParent = true;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 2),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5.0),
            child: Row(
              children: [
                Text(widget.title, style: AppTextStyles.inputForm),
                Text('*', style: AppTextStyles.isMandatory)
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5.0),
            child: TextFormField(
              textInputAction: TextInputAction.done,
              controller: TextEditingController(text: displayText),
              decoration: InputDecoration(
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 15),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: const BorderSide(color: Color(0XFFC7D5FF)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide: const BorderSide(color: Color(0XFFC7D5FF)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                  borderSide:
                      const BorderSide(color: Color(0XFFC7D5FF), width: 2),
                ),
                fillColor: Colors.white,
                filled: true,
                hintText: "Select",
                suffixIcon: widget.isPg
                    ? null
                    : const Icon(
                        Icons.keyboard_arrow_down,
                        color: Color(0XFFC7D5FF),
                      ),
              ),
              readOnly: true,
              onTap: () async {
                if (widget.isPg) {
                  return null;
                }
                final result = await showModalBottomSheet<T>(
                  backgroundColor: Colors.transparent,
                  context: context,
                  builder: (BuildContext context) {
                    return StatefulBuilder(
                      builder: (BuildContext context, StateSetter setState) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 30),
                          child: Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.topCenter,
                            children: [
                              Container(
                                padding: const EdgeInsets.only(top: 35),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    color: Colors.white,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SizedBox(
                                        height:
                                            MediaQuery.sizeOf(context).height *
                                                0.05,
                                      ),
                                      ListView.builder(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        itemCount: widget.list.length,
                                        itemBuilder: (context, index) {
                                          T item = widget.list[index];
                                          return Theme(
                                            data: ThemeData(
                                                visualDensity:
                                                    const VisualDensity(
                                                        horizontal: -4,
                                                        vertical: -4)),
                                            child: RadioListTile<T>(
                                              title: Text(
                                                  widget.displayValue(item),
                                                  style: AppTextStyles
                                                      .dropDownValue()),
                                              value: item,
                                              groupValue: selectedValue,
                                              onChanged: (T? value) {
                                                updateFromParent = false;
                                                setState(() {
                                                  selectedValue = value!;

                                                  displayText = widget
                                                      .displayValue(value);
                                                  widget.controller.text =
                                                      widget
                                                          .getId(value)
                                                          .toString();
                                                });
                                                Navigator.pop(context, value);
                                              },
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 0,
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.pop(context);
                                  },
                                  child: Material(
                                    color: Colors.transparent,
                                    child: Card(
                                      shape: const StadiumBorder(),
                                      elevation: 10.0,
                                      child: CircleAvatar(
                                        radius: 30,
                                        backgroundColor: Colors.white,
                                        child: CircleAvatar(
                                          radius: 20,
                                          backgroundColor: AppColors
                                              .secondary_color
                                              .withOpacity(0.5),
                                          child: const Icon(
                                            Icons.close,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                );

                if (result != null) {
                  updateFromParent = false;
                  setState(() {
                    selectedValue = result;
                    displayText = widget.displayValue(result);
                    if (widget.nameController != null) {
                      widget.onvalueUpdate!(
                          widget.displayValue(result).toString());
                      widget.nameController!.text =
                          widget.displayValue(result).toString();
                    }
                    if (widget.forOthers != null) {
                      widget.onvalueUpdate!(
                          widget.displayValue(result).toString());
                      widget.forOthers!.text =
                          widget.displayValue(result).toString();
                    }
                    widget.controller.text = widget.getId(result).toString();
                  });
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class PGPropertyForm<T> extends StatefulWidget {
  final String title;
  final List<T> list;
  final TextEditingController controller;
  final TextEditingController? nameController;
  final String Function(T) displayValue;
  final int Function(T) getId;
  final Function(List<String>)? onValuesUpdated;
  final List<T>? initialValues;

  PGPropertyForm({
    Key? key,
    required this.title,
    required this.list,
    required this.controller,
    required this.displayValue,
    required this.getId,
    this.nameController,
    this.onValuesUpdated,
    this.initialValues,
  }) : super(key: key);

  @override
  _PGPropertyFormState<T> createState() => _PGPropertyFormState<T>();
}

class _PGPropertyFormState<T> extends State<PGPropertyForm<T>> {
  List<T> selectedValues = [];
  List<String> displayTexts = [];

  @override
  void initState() {
    super.initState();
    if (widget.initialValues != null) {
      selectedValues = widget.initialValues!;
      displayTexts = selectedValues.map((e) => widget.displayValue(e)).toList();
      widget.controller.text =
          selectedValues.map((e) => widget.getId(e).toString()).join(', ');

      if (widget.nameController != null) {
        widget.nameController!.text = displayTexts.join(', ');
      }
    }
  }

  void removeSelectedValue(T value) {
    setState(() {
      selectedValues.remove(value);
      displayTexts = selectedValues.map((e) => widget.displayValue(e)).toList();
      widget.controller.text =
          selectedValues.map((e) => widget.getId(e).toString()).join(', ');

      if (widget.nameController != null) {
        widget.nameController!.text = displayTexts.join(', ');
      }

      if (widget.onValuesUpdated != null) {
        widget.onValuesUpdated!(displayTexts);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5.0),
            child: Row(
              children: [
                Text(
                  widget.title,
                  style: GoogleFonts.nunito(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                Text('*', style: AppTextStyles.isMandatory),
              ],
            ),
          ),
          // TextField displaying selected values inside it as chips
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5.0),
            child: GestureDetector(
              onTap: () async {
                final result = await showModalBottomSheet<List<T>>(
                  enableDrag: false,
                  isDismissible: false,
                  showDragHandle: false,
                  backgroundColor: Colors.transparent,
                  context: context,
                  builder: (BuildContext context) {
                    return StatefulBuilder(
                      builder: (BuildContext context, StateSetter setState) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 30),
                          child: Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.topCenter,
                            children: [
                              Container(
                                padding: const EdgeInsets.only(top: 35),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    color: Colors.white,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SizedBox(
                                        height:
                                            MediaQuery.sizeOf(context).height *
                                                0.05,
                                      ),
                                      ListView.builder(
                                        shrinkWrap: true,
                                        itemCount: widget.list.length,
                                        itemBuilder: (context, index) {
                                          T item = widget.list[index];
                                          return Theme(
                                            data: ThemeData(
                                                visualDensity:
                                                    const VisualDensity(
                                                        horizontal: -4,
                                                        vertical: -4)),
                                            child: CheckboxListTile(
                                              activeColor:
                                                  AppColors.secondary_color,
                                              side: WidgetStateBorderSide
                                                  .resolveWith(
                                                (Set<WidgetState> states) {
                                                  if (states.contains(
                                                      WidgetState.selected)) {
                                                    return const BorderSide(
                                                        color: AppColors
                                                            .secondary_color);
                                                  }
                                                  return BorderSide(
                                                      width: 1.5,
                                                      color: Colors.grey
                                                          .withOpacity(0.8));
                                                },
                                              ),
                                              title: Text(
                                                  widget.displayValue(item),
                                                  style: AppTextStyles
                                                      .dropDownValue()),
                                              value:
                                                  selectedValues.contains(item),
                                              onChanged: (bool? value) {
                                                setState(() {
                                                  if (value == true) {
                                                    selectedValues.add(item);
                                                  } else {
                                                    selectedValues.remove(item);
                                                  }
                                                });
                                              },
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 0,
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.pop(context, selectedValues);
                                  },
                                  child: Material(
                                    color: Colors.transparent,
                                    child: Card(
                                      shape: const StadiumBorder(),
                                      elevation: 10.0,
                                      child: CircleAvatar(
                                        radius: 30,
                                        backgroundColor: Colors.white,
                                        child: CircleAvatar(
                                          radius: 20,
                                          backgroundColor: AppColors
                                              .secondary_color
                                              .withOpacity(0.5),
                                          child: Icon(
                                            selectedValues.length > 0
                                                ? Icons.check
                                                : Icons.close,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                );

                if (result != null) {
                  setState(() {
                    selectedValues = result;
                    displayTexts = selectedValues
                        .map((e) => widget.displayValue(e))
                        .toList();
                    widget.controller.text = selectedValues
                        .map((e) => widget.getId(e).toString())
                        .join(', ');

                    if (widget.nameController != null) {
                      widget.nameController!.text = displayTexts.join(', ');
                    }

                    if (widget.onValuesUpdated != null) {
                      widget.onValuesUpdated!(displayTexts);
                    }
                  });
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                height: 55,
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: const Color.fromRGBO(217, 217, 217, 0.2),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    // spacing: 8.0,
                    // runSpacing: 4.0,
                    mainAxisAlignment: selectedValues.isEmpty
                        ? MainAxisAlignment.spaceBetween
                        : MainAxisAlignment.start,
                    children: selectedValues.isEmpty
                        ? [
                            Text("Select",
                                style: AppTextStyles.dropDownValue()),
                            SizedBox(
                                width:
                                    MediaQuery.of(context).size.width * 0.55),
                            const Align(
                                alignment: Alignment.centerRight,
                                child: Icon(Icons.keyboard_arrow_down))
                          ]
                        : selectedValues
                            .map((value) => Container(
                                  margin: const EdgeInsets.only(right: 10),
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondary_color
                                        .withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(widget.displayValue(value)),
                                      const SizedBox(
                                        width: 5,
                                      ),
                                      InkWell(
                                        onTap: () {
                                          setState(() {
                                            removeSelectedValue(value);
                                          });
                                        },
                                        child: const Icon(
                                          Icons.close,
                                          size: 18,
                                        ),
                                      )
                                    ],
                                  ),
                                ))
                            .toList(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CustomAddProperty extends StatefulWidget implements PreferredSizeWidget {
  final int currentStep;
  final Future<bool> Function()? onBackPressed;

  CustomAddProperty({
    required this.currentStep,
    this.onBackPressed,
  });

  @override
  State<CustomAddProperty> createState() => _CustomAddPropertyState();

  @override
  // TODO: implement preferredSize
  Size get preferredSize => const Size.fromHeight(120);
}

class _CustomAddPropertyState extends State<CustomAddProperty> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToCurrentStep();
    });
  }

  @override
  void didUpdateWidget(CustomAddProperty oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentStep != widget.currentStep) {
      _scrollToCurrentStep();
    }
  }

  void _scrollToCurrentStep() {
    double position =
        widget.currentStep * 100.0; // Adjust the value based on your design
    _scrollController.animateTo(
      position,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios,
          color: AppColors.app_primary_color,
        ),
        onPressed: () {
          if (widget.onBackPressed != null) {
            widget.onBackPressed!();
          }
        },
      ),
      backgroundColor: Colors.white,
      //toolbarHeight: 200, // Set the height of the AppBar to 300
      bottom: PreferredSize(
        preferredSize: Size(MediaQuery.of(context).size.width, 100),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 20.0, left: 10, right: 10),
          child: SingleChildScrollView(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildStepIcon(1),
                _buildStepDivider(0),
                _buildStepIcon(2),
                _buildStepDivider(1),
                _buildStepIcon(3),
                _buildStepDivider(2),
                // _buildStepIcon(4),
                // _buildStepDivider(3),
                _buildStepIcon(4),
              ],
            ),
          ),
        ),
      ),
      centerTitle: true,
      title: Text(
        'List Your Property',
        style: GoogleFonts.nunito(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: AppColors.app_primary_color,
        ),
      ),
    );
  }

  Widget _buildStepIcon(int step) {
    bool isCurrent = (step - 1) == widget.currentStep;
    bool isCompleted = (step - 1) < widget.currentStep;

    Color color = isCurrent
        ? AppColors.app_primary_color
        : isCompleted
            ? AppColors.app_primary_color
            : const Color(0XFF848484);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: CircularPercentIndicator(
        radius: 20.0,
        lineWidth: 30,
        percent: isCompleted || isCurrent ? 1.0 : 0.0,
        center: isCompleted
            ? const Icon(Icons.check, color: Colors.white)
            : Text(
                '${step}/4',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
        progressColor: color,
        backgroundColor: color,
      ),
    );
  }

  Widget _buildStepDivider(int step) {
    return Container(
      width: 50,
      height: 4,
      decoration: BoxDecoration(
          color: widget.currentStep >= step
              ? const Color(0XFF0024A5)
              : const Color(0XFF848484)),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(120);
}

class NewverifyFormField extends StatefulWidget {
  final String title;
  final bool isMandatory;
  final List<dynamic> list;
  final TextEditingController controller;
  String selectedValue;
  final Function(dynamic)? onChanged;
  final Color? titleColor;
  final bool? isResubmit;

  NewverifyFormField({
    Key? key,
    required this.title,
    required this.isMandatory,
    required this.list,
    required this.controller,
    this.onChanged,
    this.titleColor,
    required this.selectedValue,
    this.isResubmit,
  }) : super(key: key);

  @override
  State<NewverifyFormField> createState() => _NewverifyFormFieldState();
}

class _NewverifyFormFieldState extends State<NewverifyFormField> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Title Row
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5.0),
            child: Row(
              children: [
                Flexible(
                  child: Padding(
                    padding: EdgeInsets.only(
                        left: widget.titleColor != null ? 12 : 0),
                    child: Text(
                      widget.title,
                      maxLines: 2,
                      style: AppTextStyles.wowId(),
                    ),
                  ),
                ),
                if (widget.isMandatory)
                  Text('*', style: AppTextStyles.isMandatory),
              ],
            ),
          ),

          /// Dropdown below textfield style
          DropdownButtonFormField<dynamic>(
            dropdownColor: Colors.white,
            value:
                widget.selectedValue.isNotEmpty ? widget.selectedValue : null,
            items: widget.list
                .map((item) => DropdownMenuItem(
                      value: item,
                      child: Text(item.toString(),
                          style: AppTextStyles.dropDownValue()),
                    ))
                .toList(),
            onChanged: widget.isResubmit == true
                ? null // disable when resubmit
                : (value) {
                    setState(() {
                      widget.selectedValue = value;
                      widget.controller.text = value.toString();
                    });
                    if (widget.onChanged != null) {
                      widget.onChanged!(value);
                    }
                  },
            decoration: InputDecoration(
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: const BorderSide(color: Color(0XFFC7D5FF)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide: const BorderSide(color: Color(0XFFC7D5FF)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(5),
                borderSide:
                    const BorderSide(color: Color(0XFFC7D5FF), width: 2),
              ),
              fillColor: Colors.white,
              filled: true,
            ),
            icon: const Icon(
              Icons.keyboard_arrow_down,
              color: Color(0XFF9BADE0),
            ),
          ),
        ],
      ),
    );
  }
}

class CustomDropdownField<T> extends StatefulWidget {
  final String title;
  final bool isMandatory;
  final List<T> items;
  final TextEditingController controller;
  final T? selectedValue;
  final String Function(T) itemLabel;
  final double fontSize;
  final double? padding;
  final double? width;
  final bool isFilled;
  final bool isTextField;
  final Function(T)? onChanged;

  const CustomDropdownField({
    Key? key,
    required this.title,
    required this.isMandatory,
    required this.items,
    required this.controller,
    required this.itemLabel,
    this.isFilled = false,
    this.fontSize = 14,
    this.padding,
    this.width,
    this.isTextField = false,
    this.selectedValue,
    this.onChanged,
  }) : super(key: key);

  @override
  State<CustomDropdownField<T>> createState() => _CustomDropdownFieldState<T>();
}

class _CustomDropdownFieldState<T> extends State<CustomDropdownField<T>> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isDropdownOpen = false;

  @override
  void initState() {
    super.initState();
    if (widget.selectedValue != null && widget.controller.text.isEmpty) {
      widget.controller.text = widget.itemLabel(widget.selectedValue as T);
    }
  }

  void _toggleDropdown() {
    if (_isDropdownOpen) {
      _closeDropdown();
    } else {
      _openDropdown();
    }
  }

  void _openDropdown() {
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final overlay = Overlay.of(context);
    _overlayEntry = _createOverlayEntry(size.width);
    overlay.insert(_overlayEntry!);
    setState(() {
      _isDropdownOpen = true;
    });
  }

  void _closeDropdown() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    setState(() {
      _isDropdownOpen = false;
    });
  }

  OverlayEntry _createOverlayEntry(double fieldWidth) {
    return OverlayEntry(
      builder: (context) => Positioned.fill(
        child: Stack(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => _closeDropdown(),
            ),
            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: const Offset(0, 48 + 4),
              child: SizedBox(
                width: widget.padding != null
                    ? fieldWidth - widget.width!.toInt()
                    : fieldWidth,
                child: Material(
                  elevation: 4,
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 200),
                    child: ListView(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      shrinkWrap: true,
                      children: widget.items.map((item) {
                        final label = widget.itemLabel(item);
                        return ListTile(
                          title: Text(label),
                          minTileHeight: 40,
                          onTap: () {
                            widget.controller.text = label;
                            if (widget.onChanged != null) {
                              widget.onChanged!(item);
                            }
                            _closeDropdown();
                          },
                        );
                      }).toList(),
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

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: widget.padding ?? 0),
      child: Column(
        children: [
          Row(
            children: [
              Text(widget.title,
                  style: GoogleFonts.nunito(
                    fontSize: widget.fontSize,
                    fontWeight: FontWeight.w600,
                  )),
              if (widget.isMandatory)
                const Text("*", style: TextStyle(color: Colors.red)),
            ],
          ),
          const SizedBox(height: 6),
          CompositedTransformTarget(
            link: _layerLink,
            child: SizedBox(
              height: 50,
              child: TextFormField(
                controller: widget.controller,
                readOnly: true,
                style: TextStyle(
                    color: widget.controller.text == 'Select'
                        ? Colors.grey
                        : Colors.black),
                onTap: _toggleDropdown,
                decoration: InputDecoration(
                  hintText: widget.selectedValue == null ? "Select" : null,
                  hintStyle: TextStyle(
                      color: widget.selectedValue == null
                          ? Colors.grey
                          : Colors.black),
                  suffixIcon: Icon(
                    _isDropdownOpen
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: const Color(0XFF9BADE0),
                  ),
                  filled: widget.isFilled,
                  fillColor: Colors.white,
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Color(0XFFC7D5FF))),
                  disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Color(0XFFC7D5FF))),
                  enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Color(0XFFC7D5FF))),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5),
                      borderSide: const BorderSide(color: Color(0XFFC7D5FF))),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class NewverifyFormFieldT extends StatefulWidget {
  final String title;
  final bool isMandatory;
  final List<TenantType> list;
  final TextEditingController controller;
  TenantType selectedValue;
  final Function(dynamic)? onChanged;

  NewverifyFormFieldT({
    Key? key,
    required this.title,
    required this.isMandatory,
    required this.list,
    required this.controller,
    this.onChanged,
    required this.selectedValue,
  }) : super(key: key);

  @override
  State<NewverifyFormFieldT> createState() => _NewverifyFormFieldTState();
}

class _NewverifyFormFieldTState extends State<NewverifyFormFieldT> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5.0),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    widget.title,
                    maxLines: 2,
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: const Color.fromRGBO(0, 0, 0, 1),
                    ),
                  ),
                ),
                if (widget.isMandatory)
                  Text('*', style: AppTextStyles.isMandatory),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5.0),
            child: TextFormField(
              textInputAction: TextInputAction.done,
              controller: widget.controller,
              decoration: const InputDecoration(
                contentPadding:
                    EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                  borderSide: BorderSide.none,
                ),
                fillColor: Color.fromRGBO(217, 217, 217, 0.2),
                filled: true,
                suffixIcon: Icon(Icons.keyboard_arrow_down),
              ),
              readOnly: true,
              onTap: () async {
                final result = await showModalBottomSheet(
                  isDismissible: false,
                  backgroundColor: Colors.transparent,
                  context: context,
                  builder: (BuildContext context) {
                    return StatefulBuilder(
                      builder: (BuildContext context, StateSetter setState) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 30),
                          child: Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.topCenter,
                            children: [
                              Container(
                                padding: const EdgeInsets.only(top: 35),
                                color: Colors.transparent,
                                child: Container(
                                  padding: const EdgeInsets.only(top: 8),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    color: Colors.white,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SizedBox(
                                        height:
                                            MediaQuery.of(context).size.height *
                                                0.03,
                                      ),
                                      ListView.builder(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        itemCount: widget.list.length,
                                        itemBuilder: (context, index) {
                                          final item = widget.list[index];
                                          return Theme(
                                            data: ThemeData(
                                              visualDensity:
                                                  const VisualDensity(
                                                horizontal: -4.0,
                                                vertical: -4.0,
                                              ),
                                            ),
                                            child: RadioListTile<TenantType>(
                                              controlAffinity:
                                                  ListTileControlAffinity
                                                      .platform,
                                              title: Text(item.name,
                                                  style: AppTextStyles
                                                      .dropDownValue()),
                                              value: item,
                                              groupValue: widget.selectedValue,
                                              onChanged: (dynamic value) {
                                                setState(() {
                                                  widget.selectedValue = value;
                                                  widget.controller.text =
                                                      value?.name ?? '';
                                                });
                                                if (widget.onChanged != null) {
                                                  widget.onChanged!(value);
                                                }
                                                Navigator.pop(context, value);
                                              },
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 0,
                                child: GestureDetector(
                                  onTap: () {
                                    Navigator.pop(context);
                                  },
                                  child: Material(
                                    color: Colors.transparent,
                                    child: Card(
                                      shape: const StadiumBorder(),
                                      elevation: 10.0,
                                      child: CircleAvatar(
                                        radius: 30,
                                        backgroundColor: Colors.white,
                                        child: CircleAvatar(
                                          radius: 20,
                                          backgroundColor: AppColors
                                              .secondary_color
                                              .withOpacity(0.5),
                                          child: const Icon(
                                            Icons.close,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

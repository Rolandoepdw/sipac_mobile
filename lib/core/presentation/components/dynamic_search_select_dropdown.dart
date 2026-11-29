import 'package:flutter/material.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:sipac_mobile_4/core/styles/colors.dart';
import 'package:sipac_mobile_4/core/styles/constants.dart';
import 'package:sipac_mobile_4/core/styles/inputs_decoration.dart';

class DynamicSearchSelectDropDown extends StatefulWidget {
  final List<dynamic> _list;
  final List<dynamic> _selectedItems;
  final void Function(dynamic) _callBack;
  final String _label;

  const DynamicSearchSelectDropDown.name(
      this._list, this._selectedItems, this._callBack, this._label,
      {super.key});

  @override
  State<DynamicSearchSelectDropDown> createState() =>
      _DynamicSearchSelectDropDownState();
}

class _DynamicSearchSelectDropDownState
    extends State<DynamicSearchSelectDropDown> {
  final _multiKey = GlobalKey<DropdownSearchState<dynamic>>();
  final _popupBuilderKey = GlobalKey<DropdownSearchState<dynamic>>();
  bool? _popupBuilderSelection = false;

  @override
  Widget build(BuildContext context) {
    _handleCheckBoxState(updateState: false);

    return Padding(
      padding: const EdgeInsets.all(lowPadding),
      child: DropdownSearch<dynamic>.multiSelection(
        key: _multiKey,
        items: (filter, infiniteScrollProps) => widget._list,
        onChanged: widget._callBack,
        dropdownBuilder: (context, selectedItems) {
          return Wrap(
            spacing: 6,
            runSpacing: 4,
            children: selectedItems.map((item) {
              return ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 240),
                child: Container(
                  padding: const EdgeInsets.only(left: 8, right: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Theme.of(context).primaryColorLight,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          item.toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      SizedBox(
                        width: 32,
                        height: 32,
                        child: IconButton(
                          iconSize: 20,
                          padding: EdgeInsets.zero,
                          icon: const Icon(Icons.close_outlined, size: 20),
                          onPressed: () =>
                              _multiKey.currentState?.removeItem(item),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
        popupProps: PopupPropsMultiSelection.dialog(
          onItemAdded: (l, s) => _handleCheckBoxState(),
          onItemRemoved: (l, s) => _handleCheckBoxState(),
          showSearchBox: true,
          dialogProps: DialogProps(
              barrierColor: Colors.transparent.withValues(alpha: 0.4),
              barrierDismissible: true,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(mediumRadius))),
          searchFieldProps: TextFieldProps(
              decoration: dropDownInputDecoration(context, 'Buscar')),
          containerBuilder: (ctx, popupWidget) {
            return Padding(
              padding: const EdgeInsets.all(lowPadding),
              child: Column(
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: lowPadding),
                        child: ElevatedButton(
                          onPressed: () {
                            // How should I unselect all items in the list?
                            _multiKey.currentState?.closeDropDownSearch();
                          },
                          child: const Icon(Icons.clear_outlined),
                        ),
                      ),
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: lowPadding),
                        child: ElevatedButton(
                          onPressed: () {
                            // How should I select all items in the list?
                            _multiKey.currentState?.popupSelectAllItems();
                          },
                          child: const Icon(Icons.done_all_outlined),
                        ),
                      ),
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(horizontal: lowPadding),
                        child: ElevatedButton(
                          onPressed: () {
                            // How should I unselect all items in the list?
                            _multiKey.currentState?.popupDeselectAllItems();
                          },
                          child: const Icon(Icons.delete_outline),
                        ),
                      ),
                    ],
                  ),
                  Expanded(child: popupWidget),
                ],
              ),
            );
          },
        ),
        selectedItems: widget._selectedItems,
        compareFn: (item1, item2) => item1 == item2,
        decoratorProps: DropDownDecoratorProps(
          decoration: textFormFieldDecoration(context, widget._label),
        ),
        suffixProps: DropdownSuffixProps(
            dropdownButtonProps: DropdownButtonProps(
                iconClosed: Icon(Icons.expand_circle_down, color: primaryColor),
                iconOpened:
                    Icon(Icons.expand_circle_down, color: primaryColor))),
      ),
    );
  }

  void _handleCheckBoxState({bool updateState = true}) {
    var selectedItem =
        _popupBuilderKey.currentState?.popupGetSelectedItems ?? [];
    var isAllSelected =
        _popupBuilderKey.currentState?.popupIsAllItemSelected ?? false;
    _popupBuilderSelection =
        selectedItem.isEmpty ? false : (isAllSelected ? true : null);

    if (updateState) setState(() {});
  }
}

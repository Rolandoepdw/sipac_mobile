import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:sipac_mobile_4/core/styles/colors.dart';
import 'package:sipac_mobile_4/core/styles/constants.dart';
import 'package:sipac_mobile_4/core/styles/inputs_decoration.dart';
import 'package:sipac_mobile_4/core/utils/validators.dart';

class DynamicDropDownSearch<T> extends StatelessWidget {
  final T? _selectedItem;
  final List<T> _list;
  final void Function(T?) _callBack;
  final String _label;

  const DynamicDropDownSearch.name(this._selectedItem, this._list, this._callBack,
      this._label,
      {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(lowPadding),
      child: DropdownSearch<T>(
          popupProps: PopupProps.menu(
              searchFieldProps: TextFieldProps(
                  decoration: dropDownInputDecoration(context, 'Buscar')),
              showSearchBox: true,
              menuProps: MenuProps(
                  borderRadius: BorderRadius.circular(mediumRadius),
                  barrierColor: Colors.transparent.withValues(alpha: 0.4),
                  barrierDismissible: true),
              itemBuilder: (context, item, isDisabled, isSelected) {
                return ListTile(
                  title: Text(item.toString(), softWrap: true),
                );
              }),
          decoratorProps: DropDownDecoratorProps(
            decoration: textFormFieldDecoration(context, _label),
          ),
          selectedItem: _selectedItem,
          items: (filter, infiniteScrollProps) => _list,
          compareFn: (item1, item2) => item1 == item2,
          dropdownBuilder: (context, selectedItem) {
            return Text(
              selectedItem?.toString() ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            );
          },
          onChanged: _callBack,
          validator: (value) => dropDownValidator(value),
          suffixProps: DropdownSuffixProps(
              dropdownButtonProps: DropdownButtonProps(
                  iconClosed:
                      Icon(Icons.expand_circle_down, color: primaryColor),
                  iconOpened:
                      Icon(Icons.expand_circle_down, color: primaryColor)))),
    );
  }
}

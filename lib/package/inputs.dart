import 'package:employee_checkpoint/package/button.dart';
import 'package:employee_checkpoint/package/theme.dart';
import 'package:employee_checkpoint/core/localization/app_localizations.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pull_down_button/pull_down_button.dart';
import 'package:reactive_forms/reactive_forms.dart';

Widget SwipSwitch({
  required String labeltxt,
  required bool value,
  bool? enabled = true,
  required Function(bool) onChange,
  required Function() onTap,
  Color? color,
  CustomBorder? customBorder,
}) {
  var border = switch (customBorder) {
    CustomBorder.bottom => const BorderRadius.vertical(
        bottom: Radius.circular(10),
      ),
    CustomBorder.top => const BorderRadius.vertical(
        top: Radius.circular(10),
      ),
    CustomBorder.all => const BorderRadius.all(
        Radius.circular(10),
      ),
    null => const BorderRadius.all(
        Radius.circular(10),
      ),
  };
  return InkWell(
    onTap: onTap,
    child: Container(
        height: 60,
        decoration: BoxDecoration(
            borderRadius: border, color: theme.colorScheme.surface),
        padding: const EdgeInsets.only(left: 13.0, right: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              labeltxt,
              style: textTheme.titleLarge!.copyWith(
                color: theme.colorScheme.secondary,
              ),
            ),
            CupertinoSwitch(
                value: value,
                onChanged: onChange,
                activeTrackColor:
                    enabled! ? theme.primaryColor : theme.disabledColor),
          ],
        )),
  );
}

Widget SwipPullDown(
    {required List<PullDownMenuEntry> items,
    PullDownMenuPosition? position,
    required String txt,
    required String? selectedtxt,
    bool enabled = true,
    required BuildContext context,
    ScrollController? controller}) {
  return PullDownButton(
      onCanceled: () => FocusManager.instance.primaryFocus?.unfocus(),
      scrollController: controller,
      position: position ?? PullDownMenuPosition.over,
      itemBuilder: (context) => items,
      buttonBuilder: (context, showMenu) => SizedBox(
            height: 60,
            width: MediaQuery.of(context).size.width,
            child: CupertinoButton(
              alignment: Alignment.centerLeft,
              onPressed: showMenu,
              color: theme.colorScheme.surface,
              padding: const EdgeInsets.only(left: 13.0, right: 16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    txt,
                    style: textTheme.titleLarge!.copyWith(
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    constraints: const BoxConstraints(maxWidth: 200),
                    child: Text(
                      selectedtxt ?? AppLocalizations.of(context).get('select'),
                      style: textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.w500,
                        color: items.isEmpty || selectedtxt == null || !enabled
                            ? Colors.grey
                            : theme.colorScheme.primary,
                      ),
                    ),
                  )
                ],
              ),
            ),
          ));
}

Widget SwipInput(
    {FocusNode? focus,
    required String labeltext,
    required InputType type,
    required String formControlName,
    dynamic onChanged,
    dynamic onSubmitted,
    ontap,
    Widget? suffixIcon,
    bool? isReactive = true,
    bool readOnly = false,
    TextCapitalization? textCapitalization,
    required context}) {
  var keyboard = switch (type) {
    InputType.number => TextInputType.number,
    InputType.email => TextInputType.emailAddress,
    InputType.defaultInput => TextInputType.text,
    InputType.password => TextInputType.text,
  };
  return !isReactive!
      ? TextField(
          textCapitalization: TextCapitalization.characters,
          onSubmitted: onSubmitted,
          readOnly: readOnly,
          onChanged: onChanged,
          decoration: InputDecoration(
              errorStyle: textTheme.titleSmall!
                  .copyWith(color: theme.colorScheme.error),
              filled: true,
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: theme.primaryColor, width: 1.5),
              ),
              floatingLabelStyle: textTheme.titleLarge!.copyWith(
                color: theme.primaryColor,
              ),
              labelStyle: textTheme.titleLarge!.copyWith(
                color: readOnly
                    ? theme.disabledColor
                    : theme.colorScheme.secondary,
              ),
              suffixIcon: suffixIcon,
              label: Text(
                labeltext,
                style: textTheme.titleLarge!.copyWith(
                  color: readOnly
                      ? theme.disabledColor
                      : theme.colorScheme.secondary,
                ),
              ),
              fillColor: theme.colorScheme.surface,
              focusColor: theme.primaryColor,
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(10),
              )),
        )
      : ReactiveTextField(
          textCapitalization: textCapitalization ?? TextCapitalization.none,
          onSubmitted: onSubmitted,
          readOnly: readOnly,
          onChanged: onChanged,
          autofocus: false,
          focusNode: focus,
          formControlName: formControlName,
          inputFormatters: type == InputType.number
              ? [FilteringTextInputFormatter.allow(RegExp(r'(^\d*\.?\d*)'))]
              : [],
          validationMessages: {
            ValidationMessage.number: (error) =>
                AppLocalizations.of(context).get('invalid_number'),
            ValidationMessage.required: (error) =>
                AppLocalizations.of(context).get('field_required'),
            ValidationMessage.min: (error) =>
                AppLocalizations.of(context).get('min_value_error'),
            ValidationMessage.email: (error) =>
                AppLocalizations.of(context).get('invalid_email'),
          },
          onTapOutside: (event) => FocusScope.of(context).unfocus(),
          onTapUpOutside: (event) => FocusScope.of(context).unfocus(),
          cursorColor: theme.primaryColor,
          keyboardType: keyboard,
          obscureText: type == InputType.password,
          onTap: ontap,
          decoration: InputDecoration(
              errorStyle: textTheme.titleSmall!
                  .copyWith(color: theme.colorScheme.error),
              filled: true,
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: theme.primaryColor, width: 1.5),
              ),
              floatingLabelStyle: textTheme.titleLarge!.copyWith(
                color: theme.primaryColor,
              ),
              suffixIcon: suffixIcon,
              label: Text(
                labeltext,
                style: textTheme.titleLarge!.copyWith(
                  color: theme.colorScheme.secondary,
                ),
              ),
              fillColor: theme.colorScheme.surface,
              focusColor: theme.primaryColor,
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(10),
              )),
        );
}

Widget SwipSearchInput({
  required String labeltext,
  required InputType type,
  required String formControlName,
  required BuildContext context,
  dynamic onSubmitted,
  dynamic ontapOutside,
  required Function() onTap,
}) {
  var inputType = type == InputType.email
      ? TextInputType.emailAddress
      : type == InputType.number
          ? TextInputType.number
          : TextInputType.text;
  return SizedBox(
    height: 60,
    child: ReactiveTextField(
      formControlName: formControlName,
      validationMessages: {
        ValidationMessage.required: (error) =>
            AppLocalizations.of(context).get('field_required'),
      },
      onSubmitted: onSubmitted,
      onTapOutside: ontapOutside,
      cursorColor: theme.primaryColor,
      keyboardType: inputType,
      obscureText: type == InputType.password,
      onTap: (value) {
        FocusScope.of(context).requestFocus();
      },
      decoration: InputDecoration(
          floatingLabelBehavior: FloatingLabelBehavior.never,
          filled: true,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: theme.primaryColor, width: 1.5),
          ),
          floatingLabelStyle: textTheme.titleLarge!.copyWith(
            color: theme.primaryColor,
          ),
          labelStyle: textTheme.titleLarge!.copyWith(
            color: theme.colorScheme.secondary,
          ),
          label: Text(
            labeltext,
            style: textTheme.titleLarge!.copyWith(
              color: theme.colorScheme.secondary,
            ),
          ),
          suffixIcon: IconButton(
            onPressed: onTap,
            icon: Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: theme.primaryColor,
              ),
              child: const Icon(
                CupertinoIcons.search,
                color: Colors.white,
              ),
            ),
          ),
          fillColor: theme.colorScheme.surface,
          focusColor: theme.primaryColor,
          border: OutlineInputBorder(
            borderSide: BorderSide.none,
            borderRadius: BorderRadius.circular(10),
          )),
    ),
  );
}

Container FilterSwitch(
    {required BuildContext context,
    required bool value,
    required onChange,
    required String title,
    required String subtitle}) {
  return Container(
    margin: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: const Color.fromARGB(255, 255, 255, 255),
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: const Color.fromARGB(255, 0, 0, 0).withOpacity(0.1),
          offset: const Offset(0, 3),
          blurRadius: 27,
        )
      ],
    ),
    padding: const EdgeInsets.all(20),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: textTheme.displayMedium,
            ),
            Text(
              subtitle,
              style: textTheme.titleSmall!
                  .copyWith(fontWeight: FontWeight.w200, color: Colors.black54),
            ),
          ],
        ),
        CupertinoSwitch(
          value: value,
          onChanged: onChange,
          activeTrackColor: theme.primaryColor,
        )
      ],
    ),
  );
}

enum InputType { email, password, defaultInput, number }

showSnackBar(String message, bool info, Function() onVisible, scaffoldKey) {
  var snackBar = SnackBar(
    backgroundColor: info ? theme.primaryColor : theme.colorScheme.error,
    content: Row(
      children: [
        Icon(
          info ? Icons.info : Icons.error,
          color: Colors.white,
        ),
        const SizedBox(width: 8),
        Text(
          message,
          style: textTheme.titleMedium!.copyWith(
            color: Colors.white,
          ),
        ),
      ],
    ),
    onVisible: onVisible,
  );
  scaffoldKey.currentState?.showSnackBar(snackBar);
}

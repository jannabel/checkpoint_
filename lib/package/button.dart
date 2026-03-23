import 'package:employee_checkpoint/package/theme.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

Widget SwipButton({
  required BuildContext context,
  required bool isLoading,
  required Function() onPressed,
  required String labeltxt,
}) {
  return IgnorePointer(
    ignoring: isLoading,
    child: SizedBox(
      width: MediaQuery.of(context).size.width,
      height: 60,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: theme.primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: !isLoading
            ? Text(labeltxt,
                style: textTheme.labelLarge!.copyWith(
                  color: theme.colorScheme.onPrimary,
                ))
            : SizedBox(
                height: 25,
                width: 25,
                child: Center(
                  widthFactor: 1,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: theme.colorScheme.onPrimary,
                  ),
                ),
              ),
      ),
    ),
  );
}

Widget LoadingButton({required String txt}) {
  return SizedBox(
    height: 60,
    child: CupertinoButton(
      onPressed: null,
      color: theme.colorScheme.surface,
      padding: const EdgeInsets.only(left: 13.0, right: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            txt,
            style: textTheme.titleLarge!.copyWith(
              color: theme.colorScheme.secondary,
            ),
          ),
          const CupertinoActivityIndicator()
        ],
      ),
    ),
  );
}

enum CustomBorder { top, bottom, all }

Widget SwipIconButton({
  required String txt,
  Function()? onPressed,
  required IconData? icon,
  bool enabled = true,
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
  return SizedBox(
    height: 60,
    child: CupertinoButton(
      onPressed: onPressed,
      color: theme.colorScheme.surface,
      borderRadius: border,
      padding: const EdgeInsets.only(left: 13.0, right: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            txt,
            style: textTheme.titleLarge!.copyWith(
              color: theme.colorScheme.secondary,
            ),
          ),
          Icon(icon, color: enabled ? theme.primaryColor : Colors.grey)
        ],
      ),
    ),
  );
}

Widget SwipSelectButton({
  required String txt,
  required String? selectedtxt,
  Function()? onPressed,
  required IconData? icon,
  bool enabled = true,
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
  return SizedBox(
    height: 60,
    child: CupertinoButton(
      onPressed: onPressed,
      color: theme.colorScheme.surface,
      borderRadius: border,
      padding: const EdgeInsets.only(left: 13.0, right: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            txt,
            style: textTheme.titleLarge!.copyWith(
              color: theme.colorScheme.secondary,
            ),
          ),
          Container(
            constraints: const BoxConstraints(maxWidth: 200),
            child: Text(
              selectedtxt ?? 'Seleccionar',
              style: textTheme.titleLarge!.copyWith(
                fontWeight: FontWeight.w500,
                color:
                    !enabled ? theme.disabledColor : theme.colorScheme.tertiary,
              ),
            ),
          )
        ],
      ),
    ),
  );
}

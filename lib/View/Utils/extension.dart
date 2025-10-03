import 'package:flutter/material.dart';

extension RobotoTextStyle on String {
  Widget boldRobotoTextStyle(
      {Color? fontColor,
      double? fontSize,
      TextDecoration? textDecoration,
      TextOverflow? textOverflow,
      int? maxLine,
      TextAlign? textAlign}) {
    return Text(
      this,
      overflow: textOverflow,
      maxLines: maxLine,
      style: TextStyle(
        color: fontColor ?? Colors.black,
        fontSize: fontSize ?? 20,
        fontFamily: 'RethinkSans',
        fontWeight: FontWeight.bold,
        decoration: textDecoration ?? TextDecoration.none,
      ),
      textAlign: textAlign,
    );
  }

  Widget regularRobotoTextStyle(
      {Color? fontColor,
      double? fontSize,
      TextDecoration? textDecoration,
      TextOverflow? textOverflow,
      int? maxLine,
      TextAlign? textAlign}) {
    return Text(
      this,
      overflow: textOverflow,
      maxLines: maxLine,
      style: TextStyle(
        color: fontColor ?? Colors.black,
        fontSize: fontSize ?? 12,
        fontFamily: 'RethinkSans',
        fontWeight: FontWeight.normal,
        decoration: textDecoration ?? TextDecoration.none,
      ),
      textAlign: textAlign,
    );
  }
}

//Used for Textfield label like'Name'
extension TextStyling on String {
  Widget labelMediumBarlow(
      {double fontsize = 15, Color fontColor = Colors.black}) {
    return Text(
      this,
      style: TextStyle(
          fontFamily: 'Barlow',
          fontWeight: FontWeight.w600,
          fontSize: fontsize,
          color: fontColor),
    );
  }
}

hideKeyBoard(BuildContext context) {
  return FocusScope.of(context).unfocus();
}

const TextStyle textFieldTextStyle = TextStyle(
    fontSize: 16,
    color: Colors.black,
    fontWeight: FontWeight.bold,
    fontFamily: 'Barlow');

TextStyle textFieldHintTextStyle = const TextStyle(
    fontSize: 16,
    color: Colors.grey,
    fontWeight: FontWeight.bold,
    fontFamily: 'Barlow');

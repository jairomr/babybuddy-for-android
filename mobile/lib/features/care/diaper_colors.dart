import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';

const diaperColors = {
  'black': Color(0xff222222),
  'brown': Color(0xff795548),
  'gray': Color(0xff888888),
  'green': Color(0xff518457),
  'orange': Color(0xffe79132),
  'red': Color(0xffcc4444),
  'white': Color(0xfff5f5f5),
  'yellow': Color(0xffe6c341),
};
String diaperColorLabel(AppLocalizations l, String color) => switch (color) {
  'black' => l.colorBlack,
  'brown' => l.colorBrown,
  'gray' => l.colorGray,
  'green' => l.colorGreen,
  'orange' => l.colorOrange,
  'red' => l.colorRed,
  'white' => l.colorWhite,
  'yellow' => l.colorYellow,
  _ => l.colorNone,
};

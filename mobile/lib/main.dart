import 'features/reminders/diaper_stock_background.dart';
import 'features/home_widgets/widget_sync.dart';
import 'features/home_widgets/widget_background.dart';
import 'package:flutter/material.dart';
import 'app/app.dart';

void main() => runApp(const BabyBuddyApp());

@pragma('vm:entry-point')
void widgetBackgroundMain() => runWidgetBackground();

@pragma('vm:entry-point')
void widgetSyncMain() => runWidgetSync();

@pragma("vm:entry-point")
void diaperStockSyncMain() => runDiaperStockSync();

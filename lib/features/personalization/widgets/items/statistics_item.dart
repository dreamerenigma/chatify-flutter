import 'package:material_ui/material_ui.dart';
import 'package:flutter/widgets.dart';

class StatisticsItem {
  final String title;
  final Widget icon;
  final double sent;
  final double received;
  final int sentCount;
  final int receivedCount;
  final bool showCounts;
  final bool useSentReceivedLabels;

  const StatisticsItem({
    required this.title,
    required this.icon,
    required this.sent,
    required this.received,
    required this.sentCount,
    required this.receivedCount,
    this.showCounts = false,
    this.useSentReceivedLabels = false,
  });
}

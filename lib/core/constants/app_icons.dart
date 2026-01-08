import 'package:flutter/material.dart';

class AppIcons {
  static const Map<int, IconData> supportedIcons = {
    0xe84f: Icons.star,
    0xe87d: Icons.favorite,
    0xeb43: Icons.fitness_center,
    0xe029: Icons.auto_stories,
    0xea41: Icons.water_drop,
    0xe1c7: Icons.work,
  };

  static IconData getIcon(int? code) {
    if (code == null) return Icons.star;
    return supportedIcons[code] ?? Icons.help_outline;
  }
}

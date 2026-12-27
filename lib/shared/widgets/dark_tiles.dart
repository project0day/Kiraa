import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

/// OpenStreetMap tiles recolored for the dark theme.
Widget darkTiles(BuildContext context, Widget tileWidget, TileImage tile) => ColorFiltered(
      colorFilter: const ColorFilter.matrix([
        -0.20, -0.45, -0.07, 0, 196, //
        -0.18, -0.42, -0.06, 0, 208, //
        -0.17, -0.40, -0.06, 0, 214, //
        0, 0, 0, 1, 0,
      ]),
      child: tileWidget,
    );

import 'dart:ui';

import 'package:dayleaf/looks/art/shapes.dart';

const teal = Color(0xFF2F8076);
const tealShade = Color(0xFF1E5A53);
const tealLight = Color(0xFF9CD0C6);
const brick = Color(0xFFC63D2A);
const brickShade = Color(0xFF951D1B);
const poster = Color(0xFFB5281E);
const mustard = Color(0xFFE3A733);
const brass = Color(0xFFC98A26);
const brassShade = Color(0xFF8F5C16);
const cream = Color(0xFFFBEFD0);
const straw = Color(0xFFE7CF97);
const coffee = Color(0xFF2E231A);
const bakelite = Color(0xFF3D342B);
const smoke = Color(0xFF8D8372);
const walnut = Color(0xFF8A4E22);
const walnutShade = Color(0xFF5A371C);
const pine = Color(0xFFDDA75C);
const clay = Color(0xFFC9713F);
const clayShade = Color(0xFF9E4E27);
const indigo = Color(0xFF1F5E78);

/// The star of the tentmakers, with [radius] as its size.
Path tentStar(double radius) => star(8, radius, radius * .64);

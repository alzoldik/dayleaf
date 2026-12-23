part of 'cute_icon.dart';

void _drawBell(_Pen i) {
  i.shape(_oval(12, 20.2, 2.4, 1.9), i.k.red, 1.5);
  i.shape(
    Path()
      ..moveTo(12, 3)
      ..cubicTo(17.4, 3, 18.8, 7, 18.8, 11.4)
      ..cubicTo(18.8, 14.8, 20, 16.2, 21, 17.4)
      ..cubicTo(21.4, 18.2, 21, 19, 20.2, 19)
      ..lineTo(3.8, 19)
      ..cubicTo(3, 19, 2.6, 18.2, 3, 17.4)
      ..cubicTo(4, 16.2, 5.2, 14.8, 5.2, 11.4)
      ..cubicTo(5.2, 7, 6.6, 3, 12, 3)
      ..close(),
    i.k.yellow,
  );
  i.face(12, 11.4, 1.05);
}

void _drawDumbbell(_Pen i) {
  i.c.save();
  i.c.translate(12, 12);
  i.c.rotate(-.5);
  i.rope(_line([-6, 0, 6, 0]), i.k.cream, 2);
  for (final side in [-1.0, 1.0]) {
    i.shape(_box(side * 9.4 - 1.7, -3.4, 3.4, 6.8, 1.5), i.k.pink, 1.5);
    i.shape(_box(side * 6.2 - 2, -5.6, 4, 11.2, 1.9), i.k.red, 1.6);
  }
  i.c.restore();
}

void _drawLaptop(_Pen i) {
  i.shape(_box(4, 4, 16, 12, 2.4), i.k.blue);
  i.face(12, 9.2, .95);
  i.shape(_box(1.8, 16.4, 20.4, 3.8, 1.8), i.k.cream);
}

void _drawHouse(_Pen i) {
  i.shape(_box(4.8, 10, 14.4, 11, 2), i.k.cream);
  i.shape(_line([2, 12, 12, 2.8, 22, 12], true), i.k.red);
  i.shape(_box(9.7, 15, 4.6, 6, 1.6), i.k.yellow, 1.5);
}

/// Two who stand close.
void _drawPeople(_Pen i) {
  i.shape(_box(12.2, 13, 9.6, 8.4, 3.6), i.k.lilac);
  i.shape(_oval(16.8, 8.8, 4), i.k.cream);
  i.shape(_box(1.8, 13.8, 11.4, 7.6, 3.6), i.k.green);
  i.shape(_oval(7.6, 8.6, 4.9), i.k.yellow);
  i.face(7.6, 8, .95);
}

void _drawCup(_Pen i) {
  i.line(_bend(9, 6.6, 7.6, 4.6, 9.2, 2.6), 1.4);
  i.line(_bend(13, 6.6, 11.6, 4.6, 13.2, 2.6), 1.4);
  i.rope(
    Path()
      ..moveTo(17, 11.6)
      ..cubicTo(21.8, 10.6, 21.8, 17, 16.6, 16.6),
    i.k.pink,
    1.4,
  );
  i.shape(
    Path()
      ..moveTo(4, 9)
      ..lineTo(18, 9)
      ..cubicTo(18, 17, 16.4, 21, 11, 21)
      ..cubicTo(5.6, 21, 4, 17, 4, 9)
      ..close(),
    i.k.pink,
  );
  i.face(11, 13.4, 1.05);
}

/// What the user does most.
void _drawHeart(_Pen i) {
  if (i.k.face == IconFace.none) {
    return i.shape(_star(12, 12.8, 5, 10.4, 5), i.k.red);
  }
  i.shape(_heart(12, 13.2, 2.35), i.k.red);
  i.face(12, 11.4, 1.05);
}

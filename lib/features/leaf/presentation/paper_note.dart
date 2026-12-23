import 'package:flutter/material.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/features/leaf/art/washi.dart';
import 'package:dayleaf/looks/look_kit.dart';
import 'package:dayleaf/shared/cute_icon.dart';

/// A slip of paper held by a piece of tape.
class PaperNote extends StatelessWidget {
  const PaperNote({
    super.key,
    required this.builder,
    this.washi,
    this.angle = -.018,
    this.padding = const EdgeInsets.fromLTRB(22, 30, 22, 14),
  });

  final WidgetBuilder builder;

  /// Holds it, when that is not the tape all notes have.
  final Washi? washi;
  final double angle;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: angle,
    child: CustomPaint(
      painter: _NotePainter(context.kit.note, washi ?? context.kit.note.tape),
      child: Padding(
        padding: padding,
        child: OnNote(builder: builder),
      ),
    ),
  );
}

class _NotePainter extends CustomPainter {
  const _NotePainter(this.note, this.washi);

  final NoteKit note;
  final Washi washi;

  @override
  void paint(Canvas canvas, Size size) {
    // One corner comes off a little.
    const lift = 20.0;
    final corner = Offset(size.width, size.height);
    final sheet = Path()
      ..addPolygon([
        Offset.zero,
        Offset(size.width, 0),
        corner - const Offset(0, lift),
        corner - const Offset(lift, 0),
        Offset(0, size.height),
      ], true);
    canvas
      ..drawPath(
        sheet.shift(const Offset(0, 10)),
        Paint()
          ..color = note.colors.shadow.withAlpha(0x40)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
      )
      ..drawPath(sheet, Paint()..color = note.paper);
    final line = Paint()
      ..color = note.rule
      ..strokeWidth = .9;
    canvas
      ..save()
      ..clipPath(sheet);
    for (var y = 24.0; y < size.height; y += 23) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    if (note.isSquared) {
      for (var x = 11.0; x < size.width; x += 23) {
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
      }
    }
    canvas
      ..restore()
      ..drawPath(
        Path()
          ..moveTo(corner.dx, corner.dy - lift)
          ..quadraticBezierTo(
            corner.dx - lift * .9,
            corner.dy - lift * .9,
            corner.dx - lift,
            corner.dy,
          )
          ..close(),
        Paint()..color = note.fold,
      )
      ..translate(size.width / 2, 1)
      ..rotate(.03);
    paintTape(canvas, washi, (size.width * .3).clamp(56, 104));
  }

  @override
  bool shouldRepaint(_NotePainter old) =>
      old.note != note || old.washi != washi;
}

/// Hangs a note in the middle of the screen. Null when it was tapped away.
Future<T?> showNote<T>(
  BuildContext context, {
  required CuteIcon icon,
  required String title,
  required List<Widget> Function(BuildContext context) children,
}) {
  final still = MediaQuery.disableAnimationsOf(context);
  // A screen may be dressed as another calendar than the app is.
  final themes = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context, rootNavigator: true).context,
  );
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: context.colors.barrier,
    transitionDuration: Duration(milliseconds: still ? 0 : 360),
    transitionBuilder: (_, animation, _, child) {
      final drop = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: const Interval(0, .4),
        ),
        child: AnimatedBuilder(
          animation: drop,
          // Swings down as if hung on its tape.
          builder: (_, child) => Transform.translate(
            offset: Offset(0, -70 * (1 - drop.value)),
            child: Transform.rotate(
              angle: .12 * (1 - drop.value),
              alignment: Alignment.topCenter,
              child: child,
            ),
          ),
          child: child,
        ),
      );
    },
    pageBuilder: (context, _, _) => themes.wrap(
      SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(34),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Semantics(
                scopesRoute: true,
                namesRoute: true,
                label: title,
                explicitChildNodes: true,
                child: PaperNote(
                  builder: (context) => Material(
                    type: MaterialType.transparency,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(child: CuteIconView(icon, size: 58)),
                        const SizedBox(height: 12),
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: context.title(27),
                        ),
                        ...children(context),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Asks before something is lost. The way back stands out; [yes] is the quiet
/// button.
Future<bool> askOnPaper(
  BuildContext context, {
  required CuteIcon icon,
  required String title,
  required String body,
  required String yes,
  required String no,
}) async {
  final answer = await showNote<bool>(
    context,
    icon: icon,
    title: title,
    children: (context) => [
      const SizedBox(height: 8),
      Text(
        body,
        textAlign: TextAlign.center,
        style: context.plain(
          15,
          height: 1.4,
          color: context.colors.soft,
          weight: 500,
        ),
      ),
      const SizedBox(height: 20),
      FilledButton(
        onPressed: () => Navigator.pop(context, false),
        child: Text(no),
      ),
      const SizedBox(height: 4),
      TextButton(
        onPressed: () => Navigator.pop(context, true),
        style: TextButton.styleFrom(
          foregroundColor: context.colors.accent,
          minimumSize: const Size.fromHeight(46),
        ),
        child: Text(yes),
      ),
    ],
  );
  return answer ?? false;
}

/// Tells that something went wrong, on a slip at the bottom of the screen.
void tellOnPaper(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.fromLTRB(22, 0, 22, 96),
      content: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.only(top: 16),
            child: PaperNote(
              washi: context.kit.note.slipTape,
              angle: .01,
              padding: const EdgeInsets.fromLTRB(18, 22, 24, 18),
              builder: (context) => Row(
                children: [
                  const CuteIconView(CuteIcon.oops, size: 34),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      message,
                      style: context.plain(
                        15,
                        height: 1.3,
                        color: context.colors.ink,
                        weight: 500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

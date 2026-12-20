import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_tokens.dart';

class ResponsiveContent extends StatelessWidget {
  const ResponsiveContent({
    required this.child,
    this.maxWidth = 680,
    super.key,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

Future<T?> showSunvineSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool transparent = false,
}) {
  return Navigator.of(context, rootNavigator: true).push<T>(
    PageRouteBuilder<T>(
      opaque: false,
      barrierDismissible: true,
      barrierColor: Colors.black54,
      barrierLabel: 'Dismiss',
      transitionDuration: const Duration(milliseconds: 240),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (ctx, _, _) {
        final content = transparent
            ? builder(ctx)
            : Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: SunvinePalette.of(ctx).surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(SunvineRadii.sheet),
                  ),
                ),
                child: SafeArea(top: false, child: builder(ctx)),
              );
        return Align(
          alignment: Alignment.bottomCenter,
          child: SizedBox(
            width: double.infinity,
            child: Material(type: MaterialType.transparency, child: content),
          ),
        );
      },
      transitionsBuilder: (_, animation, _, child) {
        final offset = Tween<Offset>(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));
        return SlideTransition(position: offset, child: child);
      },
    ),
  );
}

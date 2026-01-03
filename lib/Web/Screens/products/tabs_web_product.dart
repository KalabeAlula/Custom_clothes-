import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class TabsWeb extends StatefulWidget {
  final String title;
  final String route;

  const TabsWeb(this.title, {super.key, required this.route});

  @override
  State<TabsWeb> createState() => _TabsWebState();
}

class _TabsWebState extends State<TabsWeb> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        style: GoogleFonts.roboto(
          fontSize: 16,
          color: _isHovered ? Colors.red[200] : Colors.white,
          decoration:
              _isHovered ? TextDecoration.underline : TextDecoration.none,
          decorationColor: Colors.red[200],
          decorationThickness: 2,
        ),
        child: InkWell(
          onTap: () => context.go(widget.route),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: Text(widget.title),
          ),
        ),
      ),
    );
  }
}

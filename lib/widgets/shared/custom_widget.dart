import 'package:flutter/material.dart';

class TabsWeb extends StatelessWidget {
  final String title;
  final String route;

  const TabsWeb(this.title, {required this.route, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () {
        Navigator.pushNamed(context, route);
      },
      child: Text(
        title,
        style: TextStyle(
          color: Colors.red[200],
          fontSize: 16,
          fontFamily: 'Mona Sans',
        ),
      ),
    );
  }
}

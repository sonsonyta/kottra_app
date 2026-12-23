import 'package:flutter/material.dart';
import 'package:kottra_app/screens/tabs/tab_colors.dart';

/// The app's standard header: a white title over the brand gradient, drawn
/// under the status bar. [bottom] hosts an optional tab bar.
PreferredSizeWidget brandAppBar(
  BuildContext context,
  String title, {
  List<Widget>? actions,
  PreferredSizeWidget? bottom,
  bool automaticallyImplyLeading = true,
}) {
  final c = appColors(context);
  return AppBar(
    automaticallyImplyLeading: automaticallyImplyLeading,
    backgroundColor: c.primary,
    foregroundColor: Colors.white,
    elevation: 0,
    title: Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w800,
        fontSize: 20,
      ),
    ),
    flexibleSpace: Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.primaryDark, c.primary],
        ),
      ),
    ),
    actions: actions,
    bottom: bottom,
  );
}

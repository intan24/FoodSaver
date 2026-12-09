import 'package:flutter/material.dart';

Widget buildAppLogo() {
  return ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: Image.asset(
      'assets/images/icon.jpg',
      width: 96,
      height: 96,
      fit: BoxFit.cover,
    ),
  );
}

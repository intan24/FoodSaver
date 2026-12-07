import 'package:flutter/material.dart';
import '../constants/colors.dart';

Widget buildAppLogo() {
  return Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: const Color(0xFFEDF6F1),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Container(
      width: 40,
      height: 50,
      decoration: BoxDecoration(
        border: Border.all(color: kPrimaryGreen, width: 3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Expanded(
            flex: 2,
            child: Container(
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: kPrimaryGreen, width: 3),
                ),
              ),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 4),
              child: Container(width: 2, height: 10, color: kPrimaryGreen),
            ),
          ),
          Expanded(
            flex: 3,
            child: Container(
              alignment: Alignment.topLeft,
              padding: const EdgeInsets.only(left: 4, top: 4),
              child: Container(width: 2, height: 12, color: kPrimaryGreen),
            ),
          ),
        ],
      ),
    ),
  );
}

import 'package:flutter/painting.dart';

class AppColor {
  AppColor._();

  static const Color bg1 = Color.fromARGB(255, 220, 215, 178);
  static const Color bg2 = Color.fromARGB(255, 187, 157, 119);
  static const Color bg3 = Color.fromARGB(255, 150, 120, 80);
  static const Color bg4 = Color.fromARGB(255, 127, 91, 42);
  static const Color bg5 = Color.fromARGB(255, 112, 64, 25);
  static const Color bg6 = Color.fromARGB(255, 31, 14, 1);

  static const Color bgBrown = bg6;

  static const Color pill = Color.fromARGB(255, 255, 255, 255);
  static const Color inputfill = Color.fromARGB(255, 55, 42, 42);

  static const Color border = Color.fromARGB(255, 0, 0, 0);
  static const Color inputborder = Color.fromARGB(255, 255, 255, 255);

  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFF9AA3B2);

  static const Color primaryButton = Color.fromARGB(255, 226, 193, 160);
  static const Color primaryButtonEnd = Color.fromARGB(255, 121, 77, 29);

  static const RadialGradient backgroundGradient = RadialGradient(
    center: Alignment(0.85, -1.0),
    radius: 1.7,
    colors: [bg1, bg2, bg3, bg4, bg5, bg6],
  );

  static const RadialGradient bottomLeftGlowGradient = RadialGradient(
    center: Alignment(-1.0, 1.0),
    radius: 1.1,
    colors: [bg4, Color(0x00052D88)],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryButton, primaryButtonEnd],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}

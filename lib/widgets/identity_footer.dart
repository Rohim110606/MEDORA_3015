import 'package:flutter/material.dart';

/// Footnote identitas pembuat di bar paling bawah layar login:
/// NIM • Nama, seperti pola ResepKu.
class IdentityFooter extends StatelessWidget {
  const IdentityFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.black,
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: const Text(
        '2411533015 \u2022 Abdur Rohim',
        textAlign: TextAlign.center,
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}

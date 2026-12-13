import 'package:flutter/material.dart';

/// Foto profil dari jaringan dengan loading dan error state (W2).
class FotoProfil extends StatelessWidget {
  const FotoProfil({super.key, required this.url, this.radius = 24});

  final String url;
  final double radius;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) {
      return CircleAvatar(radius: radius, child: const Icon(Icons.person));
    }
    return ClipOval(
      child: Image.network(
        url,
        width: radius * 2,
        height: radius * 2,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return SizedBox(
            width: radius * 2,
            height: radius * 2,
            child: const Center(child: CircularProgressIndicator()),
          );
        },
        errorBuilder: (context, error, stackTrace) => CircleAvatar(
          radius: radius,
          child: const Icon(Icons.person_off),
        ),
      ),
    );
  }
}

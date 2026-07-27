import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final IconData? icon;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: icon != null 
          ? Icon(icon, color: Colors.white) 
          : const SizedBox.shrink(),
      label: Text(
        text,
        style: const TextStyle(
          fontSize: 16, 
          fontWeight: FontWeight.w600, 
          color: Colors.white
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF16A34A), // Hijau utama
        minimumSize: const Size(double.infinity, 54), // Lebar penuh, tinggi 54
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
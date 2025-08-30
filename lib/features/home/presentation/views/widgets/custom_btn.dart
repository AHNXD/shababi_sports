import 'package:flutter/material.dart';
import 'package:shababi_admin/core/utils/colors.dart';

class CustomBtn extends StatelessWidget {
  final VoidCallback onPressed;
  final String label;
  const CustomBtn({super.key, required this.onPressed, required this.label});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,

        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryColors,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 18),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: AppColors.textButtonColors,
            fontFamily: "cocon-next-arabic",
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:shababi_admin/core/utils/app_localizations.dart';
import 'package:shababi_admin/core/utils/colors.dart';
import 'package:shababi_admin/features/basketball/presentation/views/basketball_screen.dart';
import 'package:shababi_admin/features/home/presentation/views/widgets/custom_btn.dart';
import 'package:shababi_admin/features/volleyball/presentation/views/volleyball_screen.dart';

class HomeScreen extends StatelessWidget {
  static const String routeName = "/home";
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(100),
        child: AppBar(
          automaticallyImplyLeading: false,
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primaryColors, AppColors.secColors],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
          ),
          centerTitle: true,
          title: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Text(
              "home".tr(context),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.2,
                fontFamily: "cocon-next-arabic",
              ),
            ),
          ),
          elevation: 8,
          backgroundColor: Colors.transparent,
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 32.0),
                  child: Image.asset('assets/icons/appIcon.png', height: 120),
                ),

                // Volleyball Button
                CustomBtn(
                  label: "volleyball".tr(context),
                  onPressed: () {
                    Navigator.pushNamed(context, VolleyBallScreen.routeName);
                  },
                ),
                SizedBox(height: 16),
                // BasketBall Button
                CustomBtn(
                  label: "basketball".tr(context),
                  onPressed: () {
                    Navigator.pushNamed(context, BasketballScreen.routeName);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

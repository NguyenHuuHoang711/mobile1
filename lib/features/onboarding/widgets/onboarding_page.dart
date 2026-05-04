import 'package:flutter/material.dart';

class OnboardingPage extends StatelessWidget {
  final String title;
  final String description;
  final String image;

  OnboardingPage({
    required this.title,
    required this.description,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          // Hiển thị phần tử "Onboarding-01"
          Padding(
            padding: const EdgeInsets.only(top: 50.0, bottom: 20.0),
            child: Text(
              'Onboarding-01',
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),

          // Hiển thị hình ảnh từ URL
          Image.network(
            image,
            height: MediaQuery.of(context).size.height * 0.4,
            fit: BoxFit.contain,
          ),

          SizedBox(height: 30),

          // Hiển thị tiêu đề
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 15),

          // Hiển thị mô tả
          Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 16, height: 1.4),
          ),
        ],
      ),
    );
  }
}

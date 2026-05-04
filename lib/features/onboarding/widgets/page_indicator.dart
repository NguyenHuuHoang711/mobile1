import 'package:flutter/material.dart';

class PageIndicator extends StatelessWidget {
  final int currentIndex;
  final int pageCount;

  PageIndicator({required this.currentIndex, required this.pageCount});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(pageCount, (index) {
        return Container(
          width: index == currentIndex
              ? 20
              : 10, // Hiệu ứng kéo dài cho trang đang hoạt động
          height: 10,
          margin: EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(
            color: index == currentIndex
                ? Color(0xFF00D2B1)
                : Color(0xFFD0D0D0), // Màu của chỉ báo đang hoạt động
            borderRadius: BorderRadius.circular(5),
          ),
        );
      }),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:fellow4u/features/onboarding/widgets/onboarding_page.dart';
import 'package:fellow4u/features/onboarding/widgets/page_indicator.dart';
import 'package:fellow4u/routes/app_router.dart';

class OnboardingScreen extends StatefulWidget {
  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  // Bộ điều khiển PageView để quản lý việc trượt và chuyển trang
  final PageController _pageController = PageController(initialPage: 0);

  // Biến đếm trạng thái trang hiện tại (0-2 cho 3 trang)
  int _currentPage = 0;

  // Danh sách dữ liệu cho các trang onboarding
  final List<Map<String, String>> _onboardingData = [
    {
      'title': 'Many tours around the world ',
      'description':
          'Lorem Ipsum is simply dummy text of the printing and typesetting industry.',
      'image':
          'https://i.imgur.com/8Q5F4Mv.png', // Thay thế bằng URL hình ảnh thực tế
    },
    {
      'title': 'Create a trip and get offers',
      'description':
          'Fellow4U helps you save time and get offers from hundred local guides that suit your trip.',
      'image':
          'https://i.imgur.com/KzS6rT7.png', // Thay thế bằng URL hình ảnh thực tế
    },
    {
      'title': 'Tạo chuyến đi và nhận ưu đãi',
      'description':
          'FellowEU giúp bạn tiết kiệm thời gian và nhận ưu đãi từ hàng trăm hướng dẫn viên địa phương phù hợp với chuyến đi của bạn.',
      'image':
          'https://i.imgur.com/y3W5P8k.png', // Thay thế bằng URL hình ảnh thực tế
    },
  ];

  // Hàm xử lý khi chuyển đến trang Login (mô phỏng)
  void _navigateToLogin() {
    // print('Đang chuyển đến trang Đăng nhập...');
    Navigator.pushReplacementNamed(context, AppRouter.signup);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: <Widget>[
          // 1. Nền xanh chung - được tách ra để bao phủ toàn bộ vùng trượt
          Container(
            height: MediaQuery.of(context).size.height * 0.6,
            decoration: BoxDecoration(
              color: Color(0xFF00D2B1),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(150),
                bottomRight: Radius.circular(150),
              ),
            ),
          ),

          // 2. Vùng chứa các màn hình có thể trượt
          PageView.builder(
            controller: _pageController,
            itemCount: _onboardingData.length,
            onPageChanged: (int page) {
              // Cập nhật trạng thái trang hiện tại khi người dùng vuốt
              setState(() {
                _currentPage = page;
              });
            },
            itemBuilder: (context, index) {
              return OnboardingPage(
                title: _onboardingData[index]['title']!,
                description: _onboardingData[index]['description']!,
                image: _onboardingData[index]['image']!,
              );
            },
          ),

          // 3. Thanh điều hướng và chỉ báo ở dưới cùng
          Positioned(
            bottom: 0,
            left: 0,
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height * 0.2,
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(40),
                  topRight: Radius.circular(40),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  // Hàng chứa các nút điều hướng (Next/Back/Skip)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      // Nút VỀ TRƯỚC - ẩn ở trang đầu tiên
                      Opacity(
                        opacity: _currentPage == 0 ? 0.0 : 1.0,
                        child: TextButton(
                          onPressed: _currentPage == 0
                              ? null
                              : () {
                                  _pageController.previousPage(
                                    duration: Duration(milliseconds: 500),
                                    curve: Curves.ease,
                                  );
                                },
                          child: Text(
                            'back',
                            style: TextStyle(
                              color: Color(0xFFA0A0A0),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      // Chỉ báo tròn với hiệu ứng kéo dài
                      PageIndicator(
                        currentIndex: _currentPage,
                        pageCount: _onboardingData.length,
                      ),

                      // Nút TIẾP / BỎ QUA - ẩn ở trang cuối cùng
                      Opacity(
                        opacity: _currentPage == 2 ? 0.0 : 1.0,
                        child: Row(
                          children: [
                            TextButton(
                              onPressed: _currentPage == 2
                                  ? null
                                  : () {
                                      _pageController.nextPage(
                                        duration: Duration(milliseconds: 500),
                                        curve: Curves.ease,
                                      );
                                    },
                              child: Text(
                                'next',
                                style: TextStyle(
                                  color: Color(0xFF00D2B1),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: _currentPage == 2
                                  ? null
                                  : () {
                                      _pageController.jumpToPage(2);
                                    },
                              child: Text(
                                'skip',
                                style: TextStyle(
                                  color: Color(0xFFA0A0A0),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Nút BẮT ĐẦU - chỉ hiển thị ở trang cuối cùng
                  if (_currentPage == 2)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _navigateToLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF00D2B1),
                          padding: EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          'GET STARTED',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

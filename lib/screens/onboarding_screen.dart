import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:insaftelecom/routes/routes.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  int _currentPage = 0;

  final List<Map<String, String>> _onboardingData = [
    {
      'image': 'assets/images/on1.png',
      'title': 'Recharge Anytime, Anywhere',
      'description':
          'Enjoy fast and easy mobile recharge whenever you need it, wherever you are.',
    },
    {
      'image': 'assets/images/on2.png',
      'title': 'All Your Top-Ups in One Place',
      'description':
          'Recharge your favorite telecom operators and gaming services with ease.',
    },
    {
      'image': 'assets/images/on3.png',
      'title': 'Your Trusted Recharge Partner',
      'description':
          'Experience secure payments, instant top-ups, and reliable telecom services.',
    },
  ];

  void _goToSignIn() {
    Get.offAllNamed(signinscreen);
  }

  void _nextPage() {
    if (_currentPage == _onboardingData.length - 1) {
      _goToSignIn();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;

    const Color primaryBlue = Color(0xFF075BC5);
    const Color darkBlue = Color(0xFF073B8C);

    bool isLastPage = _currentPage == _onboardingData.length - 1;

    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Container(
          height: screenHeight,
          width: screenWidth,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              children: [
                SizedBox(height: 15),

                // 1. Image Section
                Expanded(
                  flex: 6,
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _onboardingData.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      return Container(
                        // color: Colors.green,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          child: Container(
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: AssetImage(
                                  _onboardingData[index]['image']!,
                                ),
                                fit: BoxFit.fill,
                                alignment: Alignment.center,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // 2. Title and Description
                Expanded(
                  flex: 2,
                  child: Container(
                    // color: Colors.red,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _onboardingData[_currentPage]['title']!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 27,
                              height: 1.2,
                              fontWeight: FontWeight.w800,
                              color: darkBlue,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Text(
                            _onboardingData[_currentPage]['description']!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.6,
                              color: Color(0xFF6B7A90),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // 3. Page Indicator Dots
                Expanded(
                  flex: 1,
                  child: Container(
                    // color: Colors.grey,
                    child: Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_onboardingData.length, (
                          index,
                        ) {
                          bool isActive = _currentPage == index;

                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            height: 8,
                            width: isActive ? 28 : 8,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? primaryBlue
                                  : const Color(0xFFD4DFEF),
                              borderRadius: BorderRadius.circular(20),
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                ),

                // 4. Two Buttons
                Expanded(
                  flex: 1,
                  child: Container(
                    // color: Colors.purple,
                    child: Row(
                      children: [
                        // Skip Button
                        Expanded(
                          flex: 1,
                          child: SizedBox(
                            height: 54,
                            child: OutlinedButton(
                              onPressed: _goToSignIn,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: primaryBlue,
                                side: const BorderSide(
                                  color: primaryBlue,
                                  width: 1.5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: const Text(
                                'Skip',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        // Continue / Get Started Button
                        Expanded(
                          flex: 2,
                          child: SizedBox(
                            height: 54,
                            child: ElevatedButton(
                              onPressed: _nextPage,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryBlue,
                                foregroundColor: Colors.white,
                                elevation: 3,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    isLastPage ? 'Get Started' : 'Continue',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 20,
                                  ),
                                ],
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
          ),
        ),
      ),
    );
  }
}

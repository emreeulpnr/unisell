import 'package:flutter/material.dart';
import 'package:dots_indicator/dots_indicator.dart';
import '../auth/login_screen.dart';
import '../../core/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<OnboardingItem> _items = [
    OnboardingItem(
      title: "Sadece Öğrenciler Arasında",
      description:
          "Kampüsündeki diğer öğrencilerle güvenle al-sat yap. Yabancılar yok, sadece biz varız.",
      icon: Icons.school_rounded,
    ),
    OnboardingItem(
      title: "Elden Teslim, Kargo Yok",
      description:
          "Kampüs içi buluşmalarla kargo masrafından kurtul. Anında teslim al.",
      icon: Icons.handshake_rounded,
    ),
    OnboardingItem(
      title: "Güvenli Ödeme Havuzu",
      description:
          "Paran 'Alıcı Onayı' verene kadar güvende. Öğrenci dostu komisyonlarla kazancın cebinde kalsın.",
      icon: Icons.savings_rounded,
    ),
  ];

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seen_onboarding', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _items.length,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                },
                itemBuilder: (context, index) {
                  return _buildPage(_items[index]);
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  DotsIndicator(
                    dotsCount: _items.length,
                    position: _currentIndex.toDouble(),
                    decorator: DotsDecorator(
                      activeColor: AppTheme.primaryColor,
                      color: Colors.grey.shade300,
                      size: const Size.square(9.0),
                      activeSize: const Size(24.0, 9.0),
                      activeShape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5.0),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_currentIndex == _items.length - 1) {
                          _finishOnboarding();
                        } else {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                      },
                      child: Text(
                        _currentIndex == _items.length - 1
                            ? "Hadi Başlayalım"
                            : "İlerle",
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_currentIndex != _items.length - 1)
                    TextButton(
                      onPressed: _finishOnboarding,
                      child: const Text("Atla"),
                    ),
                  if (_currentIndex == _items.length - 1)
                    const SizedBox(
                      height: 48,
                    ), // Padding equivalent to "Atla" button
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(OnboardingItem item) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(item.icon, size: 100, color: AppTheme.primaryColor),
          ),
          const SizedBox(height: 48),
          Text(
            item.title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            item.description,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class OnboardingItem {
  final String title;
  final String description;
  final IconData icon;

  OnboardingItem({
    required this.title,
    required this.description,
    required this.icon,
  });
}

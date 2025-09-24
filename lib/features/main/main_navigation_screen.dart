import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:nashmi_tf/features/home/presentation/screens/home_screen.dart';
import 'package:nashmi_tf/features/search/enhanced_search_screen.dart';
import 'package:nashmi_tf/features/filter/filter_screen.dart';
import 'package:nashmi_tf/features/favorites/favorites_screen.dart';
import 'package:nashmi_tf/features/categories/categories_screen.dart';
import 'package:nashmi_tf/services/ad_service.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();
  final AdService _adService = AdService();

  final List<Widget> _screens = [
    const HomeScreen(),
    const EnhancedSearchScreen(),
    const CategoriesScreen(),
    const FilterScreen(),
    const FavoritesScreen(),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    // Show interstitial ad on navigation (with 30% probability)
    if (_currentIndex != index && _adService.shouldShowInterstitial()) {
      final random = DateTime.now().millisecondsSinceEpoch % 10;
      if (random < 3) { // 30% chance
        print('🎯 Showing interstitial ad on navigation');
        _adService.showInterstitialAd(() {
          _navigateToTab(index);
        });
        return;
      }
    }

    _navigateToTab(index);
  }

  void _navigateToTab(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        children: _screens,
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // إعلان البانر
          if (_adService.isBannerAdLoaded && _adService.bannerAd != null)
            Container(
              height: _adService.bannerAd!.size.height.toDouble(),
              width: double.infinity,
              child: AdWidget(ad: _adService.bannerAd!),
            ),
          
          // شريط التنقل
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.grey[900]!.withValues(alpha: 0.95),
                  Colors.black,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 10,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: _onTabTapped,
              type: BottomNavigationBarType.fixed,
              backgroundColor: Colors.transparent,
              selectedItemColor: Colors.red,
              unselectedItemColor: Colors.grey[600],
              selectedFontSize: 12,
              unselectedFontSize: 10,
              elevation: 0,
              items: [
                BottomNavigationBarItem(
                  icon: _buildAnimatedIcon(Icons.home_outlined, Icons.home, 0),
                  label: 'الرئيسية',
                ),
                BottomNavigationBarItem(
                  icon: _buildAnimatedIcon(Icons.search_outlined, Icons.search, 1),
                  label: 'البحث',
                ),
                BottomNavigationBarItem(
                  icon: _buildAnimatedIcon(Icons.category_outlined, Icons.category, 2),
                  label: 'الأقسام',
                ),
                BottomNavigationBarItem(
                  icon: _buildAnimatedIcon(Icons.filter_alt_outlined, Icons.filter_alt, 3),
                  label: 'الفرز',
                ),
                BottomNavigationBarItem(
                  icon: _buildAnimatedIcon(Icons.favorite_outline, Icons.favorite, 4),
                  label: 'المفضلة',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedIcon(IconData outlinedIcon, IconData filledIcon, int index) {
    final isSelected = _currentIndex == index;
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.all(isSelected ? 8 : 4),
      decoration: isSelected
          ? BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.red, Color(0xFFFF6B6B)],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.red.withValues(alpha: 0.3),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            )
          : null,
      child: Icon(
        isSelected ? filledIcon : outlinedIcon,
        size: isSelected ? 28 : 24,
        color: isSelected ? Colors.white : Colors.grey[600],
      ),
    );
  }
}

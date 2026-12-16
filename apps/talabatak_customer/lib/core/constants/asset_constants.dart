/// Asset path constants for images, Lottie files, and icons
library;

class AssetConstants {
  AssetConstants._();

  // Base paths
  static const String _images = 'assets/images/';
  static const String _lottie = 'assets/lottie/';
  static const String _icons = 'assets/icons/';

  // Brand images
  static const String logoFull = '${_images}logo_full.png';
  static const String logoIcon = '${_images}logo_icon.png';
  static const String logoWhite = '${_images}logo_white.png';

  // Onboarding illustrations
  static const String onboarding1 = '${_images}onboarding_1.png';
  static const String onboarding2 = '${_images}onboarding_2.png';
  static const String onboarding3 = '${_images}onboarding_3.png';

  // Placeholders
  static const String avatarPlaceholder = '${_images}avatar_placeholder.png';
  static const String storePlaceholder = '${_images}store_placeholder.png';

  // Lottie animations
  static const String lottieSplash = '${_lottie}splash_animation.json';
  static const String lottieDelivery = '${_lottie}delivery_rider.json';
  static const String lottieSuccess = '${_lottie}success.json';
  static const String lottieError = '${_lottie}error.json';
  static const String lottieEmpty = '${_lottie}empty_state.json';
  static const String lottieLoading = '${_lottie}loading.json';
  static const String lottieLocation = '${_lottie}location.json';

  // Icons (SVG)
  static const String iconHome = '${_icons}ic_home.svg';
  static const String iconOrders = '${_icons}ic_orders.svg';
  static const String iconAddresses = '${_icons}ic_addresses.svg';
  static const String iconProfile = '${_icons}ic_profile.svg';
  static const String iconGoogle = '${_icons}ic_google.svg';
  static const String iconLocation = '${_icons}ic_location.svg';
}

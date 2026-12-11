/// The content of one onboarding page: the phone image, the title and the text.
class OnboardingItem {
  final String image;
  final String title;
  final String description;

  const OnboardingItem({
    required this.image,
    required this.title,
    required this.description,
  });
}

const List<OnboardingItem> onboardingItems = [
  OnboardingItem(
    image: 'assets/images/screen-onboarding-image-one.png',
    title: 'التسوّق صار أذكى مع زاد',
    description:
        'اكتشف تجربة تسوق فريدة مع زاد. منتجات طازجة وعروض حصرية بين يديك',
  ),
  OnboardingItem(
    image: 'assets/images/screen-onboarding-image-two.png',
    title: 'نعرف وش يناسبك 🤖',
    description:
        'مع الذكاء الاصطناعي في زاد، نقترح لك المنتجات اللي تناسب أسلوب حياتك وتوفر وقتك وجهدك.',
  ),
  OnboardingItem(
    image: 'assets/images/screen-onboarding-image-three.png',
    title: 'كل شي توصله بلمسة وحدة 📦',
    description:
        'من الخضار الطازجة إلى الإلكترونيات، اطلبها بسهولة وخلّ الباقي علينا!',
  ),
];

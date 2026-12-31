import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/widgets/waves.dart';
import '../../core/theme/app_theme.dart';

class _Slide {
  final IconData icon;
  final String title;
  final String text;
  final Color color;
  const _Slide(this.icon, this.title, this.text, this.color);
}

const _slides = [
  _Slide(
    Icons.meeting_room_rounded,
    'Achète selon ton budget',
    'Donne les dimensions de ta chambre et ton budget, puis choisis tes meubles en ligne sans dépasser.',
    AppColors.primary,
  ),
  _Slide(
    Icons.view_in_ar_rounded,
    'Vois s\'il rentre',
    'Avant d\'ajouter un meuble, l\'application te dit s\'il rentre dans ta pièce et si ton budget le permet.',
    AppColors.secondary,
  ),
  _Slide(
    Icons.auto_awesome_rounded,
    'Ton assistant déco',
    'Pose tes questions à la voix ou envoie la photo de ta chambre pour recevoir des conseils.',
    AppColors.violet,
  ),
];

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onDone;
  const OnboardingScreen({super.key, required this.onDone});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_seen', true);
    widget.onDone();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _page == _slides.length - 1;
    return Scaffold(
      body: WavesBackground(
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 8, 14, 0),
                  child: TextButton(
                    onPressed: _finish,
                    style: TextButton.styleFrom(backgroundColor: AppColors.surface, shape: const StadiumBorder()),
                    child: const Text('Passer'),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (_, i) {
                    final s = _slides[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                                width: 210,
                                height: 210,
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withValues(alpha: 0.28),
                                      blurRadius: 30,
                                      offset: const Offset(0, 14),
                                    ),
                                  ],
                                ),
                                child: i == 0
                                    ? Padding(
                                        padding: const EdgeInsets.all(14),
                                        child: Image.asset('assets/images/room_art.png'),
                                      )
                                    : Icon(s.icon, size: 96, color: AppColors.primary),
                              )
                              .animate(key: ValueKey(i))
                              .scale(duration: 600.ms, curve: Curves.easeOutBack)
                              .then()
                              .moveY(begin: 0, end: -8, duration: 1200.ms, curve: Curves.easeInOut)
                              .then()
                              .moveY(begin: -8, end: 0, duration: 1200.ms),
                          const SizedBox(height: 40),
                          Text(
                            s.title,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                          ).animate(key: ValueKey('t$i')).fadeIn(delay: 200.ms).slideY(begin: 0.3),
                          const SizedBox(height: 14),
                          Text(
                            s.text,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.muted, fontSize: 15, height: 1.5),
                          ).animate(key: ValueKey('d$i')).fadeIn(delay: 350.ms),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _slides.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _page == i ? 26 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _page == i ? AppColors.primary : AppColors.hairline,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: ElevatedButton(
                  onPressed: isLast
                      ? _finish
                      : () => _controller.nextPage(duration: const Duration(milliseconds: 400), curve: Curves.easeOut),
                  child: Text(isLast ? 'Commencer' : 'Suivant'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

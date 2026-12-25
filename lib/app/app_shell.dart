import 'package:material_ui/material_ui.dart';

import 'app_bootstrap.dart';
import '../core/theme/app_colors.dart';
import '../features/gacha/application/gacha_controller.dart';
import '../features/gacha/data/gacha_repository.dart';
import '../features/collection/presentation/collection_page.dart';
import '../features/gacha/presentation/gacha_page.dart';
import '../features/home/presentation/home_page.dart';
import '../features/profile/presentation/profile_page.dart';
import '../shared/widgets/app_bottom_bar.dart';
import '../shared/widgets/page_background.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, this.repository});

  final GachaRepository? repository;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell>
    with SingleTickerProviderStateMixin {
  var _currentIndex = 0;
  var _previousIndex = 0;
  var _isPageTransitioning = false;
  var _transitionId = 0;
  late final GachaController _gachaController;
  late final List<Widget?> _pages;
  late final AnimationController _pageTransitionController;
  late final CurvedAnimation _pageTransitionAnimation;

  @override
  void initState() {
    super.initState();
    _pageTransitionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _pageTransitionAnimation = CurvedAnimation(
      parent: _pageTransitionController,
      curve: Curves.easeOutCubic,
    );
    _gachaController = GachaController(
      repository: widget.repository ?? AppBootstrap.createGachaRepository(),
    )..initialize();
    _pages = List<Widget?>.filled(4, null)..[0] = const HomePage();
  }

  @override
  void dispose() {
    _pageTransitionAnimation.dispose();
    _pageTransitionController.dispose();
    _gachaController.dispose();
    super.dispose();
  }

  Widget _buildPage(int index) {
    return switch (index) {
      0 => const HomePage(),
      1 => GachaPage(controller: _gachaController),
      2 => CollectionPage(controller: _gachaController),
      3 => const ProfilePage(),
      _ => const SizedBox.shrink(),
    };
  }

  void _selectPage(int index) {
    if (index == _currentIndex) {
      return;
    }

    _pages[index] ??= _buildPage(index);
    final transitionId = ++_transitionId;
    final animate = !MediaQuery.disableAnimationsOf(context);
    setState(() {
      _previousIndex = _currentIndex;
      _currentIndex = index;
      _isPageTransitioning = animate;
    });

    if (!animate) {
      _pageTransitionController.stop();
      return;
    }

    _pageTransitionController.forward(from: 0).whenComplete(() {
      if (!mounted || transitionId != _transitionId) {
        return;
      }
      setState(() => _isPageTransitioning = false);
    });
  }

  Widget _buildPageStack() {
    final outgoingIndex = _isPageTransitioning ? _previousIndex : null;
    final direction = _currentIndex > _previousIndex ? 1.0 : -1.0;

    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 键跟随标签，重排绘制层级时保留页面的 State。
          for (final index in [
            for (var i = 0; i < _pages.length; i++)
              if (_pages[i] != null && i != _currentIndex && i != outgoingIndex)
                i,
            ?outgoingIndex,
            _currentIndex,
          ])
            _PageTransitionLayer(
              key: ValueKey(index),
              page: _pages[index]!,
              active: index == _currentIndex,
              outgoing: index == outgoingIndex,
              direction: direction,
              animation:
                  _isPageTransitioning &&
                      (index == _currentIndex || index == outgoingIndex)
                  ? _pageTransitionAnimation
                  : kAlwaysCompleteAnimation,
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageBackground(
        topColor: _currentIndex == 1 ? AppColors.cyan : AppColors.purple,
        child: SafeArea(bottom: false, child: _buildPageStack()),
      ),
      bottomNavigationBar: AppBottomBar(
        currentIndex: _currentIndex,
        onChanged: _selectPage,
      ),
    );
  }
}

class _PageTransitionLayer extends StatelessWidget {
  const _PageTransitionLayer({
    super.key,
    required this.page,
    required this.active,
    required this.outgoing,
    required this.direction,
    required this.animation,
  });

  final Widget page;
  final bool active;
  final bool outgoing;
  final double direction;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return Offstage(
      offstage: !active && !outgoing,
      child: ExcludeFocus(
        excluding: !active,
        child: ExcludeSemantics(
          excluding: !active,
          child: IgnorePointer(
            ignoring: !active,
            child: TickerMode(
              enabled: active,
              child: AnimatedBuilder(
                animation: animation,
                child: page,
                builder: (context, child) {
                  final progress = animation.value;
                  return FractionalTranslation(
                    translation: Offset(
                      outgoing
                          ? -direction * 0.035 * progress
                          : direction * 0.08 * (1 - progress),
                      0,
                    ),
                    child: Transform.scale(
                      scale: outgoing
                          ? 1 - 0.006 * progress
                          : 0.985 + 0.015 * progress,
                      child: Opacity(
                        opacity: outgoing ? 1 - progress : progress,
                        child: child,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

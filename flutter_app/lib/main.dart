import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'controllers/auth_controller.dart';
import 'controllers/app_controllers.dart';
import 'services/api_service.dart';
import 'services/socket_service.dart';
import 'services/google_signin_service.dart';
import 'theme/app_theme.dart';
import 'views/auth/auth_screen.dart';
import 'views/home/home_view.dart';
import 'views/explore/explore_view.dart';
import 'views/reels/reels_view.dart';
import 'views/notifications/notifications_view.dart';
import 'views/profile/profile_view.dart';
import 'views/messages/messages_view.dart';
import 'views/create/create_post_view.dart';
import 'views/create/create_reel_view.dart';
import 'views/create/create_story_view.dart';
import 'views/create/live_stream_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: Colors.black,
  ));
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  ApiService().init();
  GoogleSignInService().initialize();
  runApp(const LinkUpApp());
}

class LinkUpApp extends StatelessWidget {
  const LinkUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => SocketService()),
        ChangeNotifierProvider(create: (_) => NavigationController()),
        ChangeNotifierProvider(create: (_) => FeedController()),
        ChangeNotifierProvider(create: (_) => ExploreController()),
        ChangeNotifierProvider(create: (_) => ReelsController()),
        ChangeNotifierProvider(create: (_) => NotificationsController()),
        ChangeNotifierProvider(create: (_) => MessagesController()),
        ChangeNotifierProvider(create: (ctx) => ProfileController()),
      ],
      child: MaterialApp(
        title: 'LinkUp',
        debugShowCheckedModeBanner: false,
        theme: LinkUpTheme.dark,
        home: const _AppRoot(),
      ),
    );
  }
}

class _AppRoot extends StatefulWidget {
  const _AppRoot();

  @override
  State<_AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<_AppRoot> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthController>();
      auth.addListener(() {
        if (auth.status == AuthStatus.authenticated) {
          context.read<SocketService>().connect();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthController>(
      builder: (_, auth, __) {
        switch (auth.status) {
          case AuthStatus.unknown:
            return const _SplashScreen();
          case AuthStatus.unauthenticated:
            return const AuthScreen();
          case AuthStatus.authenticated:
            return const _MainScaffold();
        }
      },
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LinkUpColors.bg,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ShaderMask(
              shaderCallback: (b) => LinkUpColors.logoGradient.createShader(b),
              child: const Text(
                'LinkUp',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 48,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -2,
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  LinkUpColors.primary.withOpacity(0.7),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Main App Scaffold ────────────────────────────────────────────────────────
class _MainScaffold extends StatelessWidget {
  const _MainScaffold();

  static const _screens = [
    HomeView(),
    ExploreView(),
    SizedBox.shrink(), // Create post placeholder
    NotificationsView(),
    ProfileView(
      username: 'John Doe',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<NavigationController>(
      builder: (_, nav, __) {
        return Scaffold(
          backgroundColor: LinkUpColors.bg,
          extendBody: true,
          body: IndexedStack(
            index: nav.index == 2
                ? 0
                : nav.index > 2
                    ? nav.index - 1
                    : nav.index,
            children: [
              const HomeView(),
              const ExploreView(),
              const NotificationsView(),
              const _ProfileViewWrapper(),
            ],
          ),
          bottomNavigationBar: _LinkUpBottomNav(
            index: nav.index,
            onTap: (i) {
              if (i == 2) {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => const _CreatePostSheet(),
                );
              } else {
                nav.setIndex(i);
              }
            },
          ),
        );
      },
    );
  }
}

class _ProfileViewWrapper extends StatelessWidget {
  const _ProfileViewWrapper();

  @override
  Widget build(BuildContext context) {
    final username = context.watch<AuthController>().username ?? '';
    return ProfileView(username: username, isOwnProfile: true);
  }
}

// ─── Bottom Navigation ────────────────────────────────────────────────────────
class _LinkUpBottomNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onTap;

  const _LinkUpBottomNav({required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Consumer<NotificationsController>(
      builder: (_, notif, __) => Consumer<MessagesController>(
        builder: (_, msgs, __) {
          return Container(
            decoration: BoxDecoration(
              color: LinkUpColors.bg,
              border: const Border(
                top: BorderSide(color: LinkUpColors.divider, width: 0.5),
              ),
            ),
            child: SafeArea(
              top: false,
              child: SizedBox(
                height: 56,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _NavItem(
                        icon: Icons.home_outlined,
                        activeIcon: Icons.home,
                        index: 0,
                        currentIndex: index,
                        onTap: onTap),
                    _NavItem(
                        icon: Icons.search,
                        activeIcon: Icons.search,
                        index: 1,
                        currentIndex: index,
                        onTap: onTap),
                    _CreateButton(onTap: () => onTap(2)),
                    _NavItem(
                        icon: Icons.favorite_border,
                        activeIcon: Icons.favorite,
                        index: 3,
                        currentIndex: index,
                        onTap: onTap,
                        badge: notif.unreadCount),
                    _ProfileNavItem(
                        index: 4, currentIndex: index, onTap: onTap),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final int index;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final int badge;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.index,
    required this.currentIndex,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = currentIndex == index;
    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: isSelected
                  ? LinkUpColors.primary
                  : LinkUpColors.textSecondary,
              size: 26,
            ),
            if (badge > 0)
              Positioned(
                top: -5,
                right: -5,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [LinkUpColors.primary, LinkUpColors.gradientB],
                    ),
                    border: Border.all(color: LinkUpColors.bg, width: 1.5),
                  ),
                  child: Center(
                    child: Text(
                      badge > 9 ? '9+' : '$badge',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CreateButton extends StatelessWidget {
  final VoidCallback onTap;
  const _CreateButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 36,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [LinkUpColors.primary, LinkUpColors.gradientB],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: LinkUpColors.primary.withOpacity(0.35),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 24),
      ),
    );
  }
}

class _ProfileNavItem extends StatelessWidget {
  final int index;
  final int currentIndex;
  final ValueChanged<int> onTap;
  const _ProfileNavItem(
      {required this.index, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isSelected = currentIndex == index;
    final avatar =
        context.watch<AuthController>().user?['avatar']?['url'] as String? ??
            '';

    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: isSelected
                ? Border.all(
                    color: LinkUpColors.primary,
                    width: 2,
                  )
                : null,
          ),
          child: ClipOval(
            child: avatar.isNotEmpty
                ? Image.network(avatar,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        const Icon(Icons.person, size: 18))
                : Icon(
                    isSelected ? Icons.person : Icons.person_outline,
                    color: isSelected
                        ? LinkUpColors.primary
                        : LinkUpColors.textSecondary,
                    size: 22,
                  ),
          ),
        ),
      ),
    );
  }
}

// ─── Create Post Bottom Sheet ─────────────────────────────────────────────────
class _CreatePostSheet extends StatelessWidget {
  const _CreatePostSheet();

  @override
  Widget build(BuildContext context) {
    final options = [
      (Icons.grid_on, 'Post', 'Share photos & videos'),
      (Icons.play_circle_outline, 'Reel', 'Short-form video'),
      (Icons.circle_outlined, 'Story', 'Disappears in 24h'),
      (Icons.live_tv, 'Go Live', 'Broadcast live'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: LinkUpColors.surfaceVariant,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(top: 12, bottom: 20),
              decoration: BoxDecoration(
                color: LinkUpColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Text('Create',
                style: TextStyle(
                  color: LinkUpColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                )),
            const SizedBox(height: 20),
            ...options.map((o) => ListTile(
                  leading: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [LinkUpColors.primary, LinkUpColors.gradientB],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Icon(o.$1, color: Colors.white, size: 22),
                  ),
                  title: Text(o.$2,
                      style: const TextStyle(
                        color: LinkUpColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      )),
                  subtitle: Text(o.$3,
                      style: const TextStyle(
                          color: LinkUpColors.textSecondary, fontSize: 12)),
                  onTap: () {
                    Navigator.pop(context);
                    // Navigate to appropriate creation view
                    final route = switch (options.indexOf(o)) {
                      0 => MaterialPageRoute(
                          builder: (_) => const CreatePostView()),
                      1 => MaterialPageRoute(
                          builder: (_) => const CreateReelView()),
                      2 => MaterialPageRoute(
                          builder: (_) => const CreateStoryView()),
                      3 => MaterialPageRoute(
                          builder: (_) => const LiveStreamView()),
                      _ => MaterialPageRoute(
                          builder: (_) => const CreatePostView()),
                    };
                    Navigator.push(context, route);
                  },
                )),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:linkup/views/messages/messages_view.dart';
import 'package:provider/provider.dart';
import '../../controllers/app_controllers.dart';
import '../../controllers/auth_controller.dart';
import '../../theme/app_theme.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LinkUpColors.bg,
      body: Consumer<FeedController>(
        builder: (_, ctrl, __) => NestedScrollView(
          headerSliverBuilder: (_, inner) => [_AppBar()],
          body: ctrl.isLoading
              ? const _FeedSkeleton()
              : RefreshIndicator(
                  color: LinkUpColors.primary,
                  backgroundColor: LinkUpColors.surface,
                  onRefresh: ctrl.refresh,
                  child: CustomScrollView(
                    slivers: [
                      // Stories
                      SliverToBoxAdapter(
                        child: ctrl.stories.isEmpty
                            ? const SizedBox.shrink()
                            : _StoriesRow(stories: ctrl.stories),
                      ),
                      const SliverToBoxAdapter(
                        child: Divider(
                            color: LinkUpColors.divider,
                            height: 0.5,
                            thickness: 0.5),
                      ),
                      // Posts
                      if (ctrl.error != null)
                        SliverFillRemaining(
                            child: _ErrorState(
                                message: ctrl.error!, onRetry: ctrl.loadFeed))
                      else if (ctrl.posts.isEmpty && !ctrl.isLoading)
                        const SliverFillRemaining(child: _EmptyFeed())
                      else
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (_, i) {
                              if (i == ctrl.posts.length) {
                                ctrl.loadMore();
                                return const Padding(
                                  padding: EdgeInsets.all(20),
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: LinkUpColors.primary,
                                      strokeWidth: 2,
                                    ),
                                  ),
                                );
                              }
                              final post = ctrl.posts[i];
                              return _PostCard(
                                post: post,
                                onLike: () => ctrl.toggleLike(post['_id']),
                                onSave: () => ctrl.toggleSave(post['_id']),
                              );
                            },
                            childCount:
                                ctrl.posts.length + (ctrl.hasMore ? 1 : 0),
                          ),
                        ),
                      const SliverToBoxAdapter(child: SizedBox(height: 80)),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _AppBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      floating: true,
      snap: true,
      backgroundColor: LinkUpColors.bg,
      elevation: 0,
      title: ShaderMask(
        shaderCallback: (b) => LinkUpColors.logoGradient.createShader(b),
        child: const Text(
          'LinkUp',
          style: TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -1,
          ),
        ),
      ),
      actions: [
        // Notification icon
        Consumer<NotificationsController>(
          builder: (_, notif, __) => Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.favorite_border, size: 26),
                onPressed: () {},
              ),
              if (notif.unreadCount > 0)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: LinkUpColors.like,
                    ),
                  ),
                ),
            ],
          ),
        ),
        // Messages
        Consumer<MessagesController>(
          builder: (_, msgs, __) => Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.send_outlined, size: 24),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MessagesView()),
                ),
              ),
              if (msgs.totalUnread > 0)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: LinkUpColors.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StoriesRow extends StatelessWidget {
  final List<Map<String, dynamic>> stories;
  const _StoriesRow({required this.stories});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: stories.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (_, i) {
          if (i == 0) {
            final me = context.watch<AuthController>().user;
            return _AddStoryItem(user: me);
          }
          final story = stories[i - 1];
          return _StoryItem(story: story);
        },
      ),
    );
  }
}

class _AddStoryItem extends StatelessWidget {
  final Map<String, dynamic>? user;
  const _AddStoryItem({this.user});

  @override
  Widget build(BuildContext context) {
    final avatar = user?['avatar']?['url'] as String? ?? '';
    return Column(
      children: [
        Stack(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundImage: avatar.isNotEmpty ? NetworkImage(avatar) : null,
              backgroundColor: LinkUpColors.surfaceVariant,
              child: avatar.isEmpty
                  ? const Icon(Icons.person, color: LinkUpColors.textTertiary)
                  : null,
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [LinkUpColors.primary, LinkUpColors.gradientB],
                  ),
                ),
                child: const Icon(Icons.add, size: 14, color: Colors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text('Your Story',
            style: TextStyle(color: LinkUpColors.textPrimary, fontSize: 10)),
      ],
    );
  }
}

class _StoryItem extends StatelessWidget {
  final Map<String, dynamic> story;
  const _StoryItem({required this.story});

  @override
  Widget build(BuildContext context) {
    final author = story['author'] as Map<String, dynamic>? ?? {};
    final avatar = author['avatar']?['url'] as String? ?? '';
    final username = author['username'] as String? ?? '';
    final hasUnviewed = story['hasUnviewed'] == true;

    return GestureDetector(
      onTap: () {},
      child: Column(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: hasUnviewed ? LinkUpColors.storyRing : null,
              color: hasUnviewed ? null : LinkUpColors.surfaceHigh,
            ),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Container(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: LinkUpColors.bg,
                ),
                child: CircleAvatar(
                  radius: 27,
                  backgroundImage:
                      avatar.isNotEmpty ? NetworkImage(avatar) : null,
                  backgroundColor: LinkUpColors.surfaceVariant,
                  child: avatar.isEmpty
                      ? Text(
                          username.isNotEmpty ? username[0].toUpperCase() : '?',
                          style:
                              const TextStyle(color: LinkUpColors.textPrimary))
                      : null,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: 62,
            child: Text(
              username,
              style: const TextStyle(
                  color: LinkUpColors.textPrimary, fontSize: 10),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Post Card ────────────────────────────────────────────────────────────────
class _PostCard extends StatefulWidget {
  final Map<String, dynamic> post;
  final VoidCallback onLike;
  final VoidCallback onSave;
  const _PostCard(
      {required this.post, required this.onLike, required this.onSave});

  @override
  State<_PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<_PostCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _heartCtrl;
  late Animation<double> _heartScale;
  bool _showHeart = false;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _heartCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _heartScale = TweenSequence([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 1.4)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 60,
      ),
      TweenSequenceItem(
        tween:
            Tween(begin: 1.4, end: 0.0).chain(CurveTween(curve: Curves.easeIn)),
        weight: 40,
      ),
    ]).animate(_heartCtrl);
  }

  @override
  void dispose() {
    _heartCtrl.dispose();
    super.dispose();
  }

  void _doubleTap() {
    if (!(widget.post['isLiked'] == true)) widget.onLike();
    HapticFeedback.mediumImpact();
    setState(() => _showHeart = true);
    _heartCtrl.forward(from: 0).then((_) {
      if (mounted) setState(() => _showHeart = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final author = post['author'] as Map<String, dynamic>? ?? {};
    final media = List.from(post['media'] ?? []);
    final isLiked = post['isLiked'] == true;
    final isSaved = post['isSaved'] == true;
    final likesCount = post['likesCount'] ?? 0;
    final commentsCount = post['commentsCount'] ?? 0;
    final caption = post['caption'] as String? ?? '';
    final location = post['location']?['name'] as String?;
    final createdAt =
        DateTime.tryParse(post['createdAt'] ?? '') ?? DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              GestureDetector(
                onTap: () {},
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinkUpColors.storyRing,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Container(
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: LinkUpColors.bg,
                      ),
                      child: CircleAvatar(
                        radius: 15,
                        backgroundImage: (author['avatar']?['url'] as String?)
                                    ?.isNotEmpty ==
                                true
                            ? NetworkImage(author['avatar']['url'] as String)
                            : null,
                        backgroundColor: LinkUpColors.surfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          author['username'] ?? '',
                          style: const TextStyle(
                            color: LinkUpColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        if (author['isVerified'] == true) ...[
                          const SizedBox(width: 4),
                          Container(
                            width: 14,
                            height: 14,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  LinkUpColors.primary,
                                  LinkUpColors.secondary
                                ],
                              ),
                            ),
                            child: const Icon(Icons.check,
                                size: 9, color: Colors.white),
                          ),
                        ],
                      ],
                    ),
                    if (location != null)
                      Text(location,
                          style: const TextStyle(
                              color: LinkUpColors.textSecondary, fontSize: 11)),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.more_horiz,
                    color: LinkUpColors.textPrimary),
                onPressed: () {},
              ),
            ],
          ),
        ),

        // Media
        if (media.isNotEmpty)
          Stack(
            alignment: Alignment.center,
            children: [
              GestureDetector(
                onDoubleTap: _doubleTap,
                child: media.length == 1
                    ? AspectRatio(
                        aspectRatio:
                            (media[0]['aspectRatio'] as double?) ?? 1.0,
                        child: _MediaItem(media: media[0]),
                      )
                    : AspectRatio(
                        aspectRatio: 1,
                        child: PageView.builder(
                          itemCount: media.length,
                          onPageChanged: (p) =>
                              setState(() => _currentPage = p),
                          itemBuilder: (_, i) => _MediaItem(media: media[i]),
                        ),
                      ),
              ),
              if (_showHeart)
                ScaleTransition(
                  scale: _heartScale,
                  child: const Icon(Icons.favorite,
                      color: Colors.white,
                      size: 96,
                      shadows: [Shadow(blurRadius: 20, color: Colors.black)]),
                ),
              if (media.length > 1)
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_currentPage + 1}/${media.length}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
            ],
          ),

        // Actions
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              _ActionBtn(
                icon: isLiked ? Icons.favorite : Icons.favorite_border,
                color: isLiked ? LinkUpColors.like : LinkUpColors.textPrimary,
                onTap: () {
                  HapticFeedback.lightImpact();
                  widget.onLike();
                },
              ),
              const SizedBox(width: 16),
              _ActionBtn(icon: Icons.mode_comment_outlined, onTap: () {}),
              const SizedBox(width: 16),
              _ActionBtn(icon: Icons.near_me_outlined, onTap: () {}),
              const Spacer(),
              if (media.length > 1)
                Row(
                  children: List.generate(
                      media.length,
                      (i) => Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i == _currentPage
                                  ? LinkUpColors.primary
                                  : LinkUpColors.textTertiary,
                            ),
                          )),
                ),
              const Spacer(),
              _ActionBtn(
                icon: isSaved ? Icons.bookmark : Icons.bookmark_border,
                onTap: widget.onSave,
              ),
            ],
          ),
        ),

        // Likes
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            '${Lu.count(likesCount)} likes',
            style: const TextStyle(
              color: LinkUpColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),

        // Caption
        if (caption.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: RichText(
              text: TextSpan(children: [
                TextSpan(
                  text: '${author['username']} ',
                  style: const TextStyle(
                    color: LinkUpColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                TextSpan(
                  text: caption,
                  style: const TextStyle(
                      color: LinkUpColors.textPrimary, fontSize: 13),
                ),
              ]),
            ),
          ),

        // Comments
        if ((commentsCount as int) > 0)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            child: GestureDetector(
              onTap: () {},
              child: Text(
                'View all ${Lu.count(commentsCount)} comments',
                style: const TextStyle(
                    color: LinkUpColors.textSecondary, fontSize: 13),
              ),
            ),
          ),

        // Time
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Text(
            Lu.timeAgo(createdAt).toUpperCase(),
            style: const TextStyle(
              color: LinkUpColors.textTertiary,
              fontSize: 10,
              letterSpacing: 0.8,
            ),
          ),
        ),

        const Divider(color: LinkUpColors.divider, height: 0.5, thickness: 0.5),
      ],
    );
  }
}

class _MediaItem extends StatelessWidget {
  final Map<String, dynamic> media;
  const _MediaItem({required this.media});

  @override
  Widget build(BuildContext context) {
    final url = media['url'] as String? ?? '';
    final type = media['type'] as String? ?? 'image';

    if (url.isEmpty) {
      return Container(
          color: LinkUpColors.surfaceVariant,
          child:
              const Icon(Icons.broken_image, color: LinkUpColors.textTertiary));
    }

    return Image.network(
      url,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (_, child, progress) => progress == null
          ? child
          : Container(
              color: LinkUpColors.surfaceVariant,
              child: const Center(
                child: CircularProgressIndicator(
                  color: LinkUpColors.primary,
                  strokeWidth: 1.5,
                ),
              ),
            ),
      errorBuilder: (_, __, ___) => Container(
        color: LinkUpColors.surfaceVariant,
        child: const Icon(Icons.broken_image,
            color: LinkUpColors.textTertiary, size: 32),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  const _ActionBtn(
      {required this.icon, this.color = LinkUpColors.textPrimary, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(icon, color: color, size: 26),
    );
  }
}

// ─── Skeleton ─────────────────────────────────────────────────────────────────
class _FeedSkeleton extends StatelessWidget {
  const _FeedSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 3,
      itemBuilder: (_, __) => const _PostSkeleton(),
    );
  }
}

class _PostSkeleton extends StatelessWidget {
  const _PostSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: LinkUpColors.surfaceVariant,
                  )),
              const SizedBox(width: 10),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                    width: 120, height: 10, color: LinkUpColors.surfaceVariant),
                const SizedBox(height: 4),
                Container(
                    width: 80, height: 8, color: LinkUpColors.surfaceVariant),
              ]),
            ],
          ),
        ),
        Container(height: 300, color: LinkUpColors.surfaceVariant),
        Padding(
          padding: const EdgeInsets.all(12),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
                width: 80, height: 10, color: LinkUpColors.surfaceVariant),
            const SizedBox(height: 8),
            Container(
                width: double.infinity,
                height: 10,
                color: LinkUpColors.surfaceVariant),
            const SizedBox(height: 4),
            Container(
                width: 200, height: 10, color: LinkUpColors.surfaceVariant),
          ]),
        ),
      ],
    );
  }
}

class _EmptyFeed extends StatelessWidget {
  const _EmptyFeed();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ShaderMask(
            shaderCallback: (b) => LinkUpColors.logoGradient.createShader(b),
            child: const Icon(Icons.photo_library_outlined,
                size: 72, color: Colors.white),
          ),
          const SizedBox(height: 16),
          const Text('Your feed is empty',
              style: TextStyle(
                  color: LinkUpColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          const Text('Follow people to see their posts here',
              style:
                  TextStyle(color: LinkUpColors.textSecondary, fontSize: 14)),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off_outlined,
              size: 48, color: LinkUpColors.textTertiary),
          const SizedBox(height: 12),
          Text(message,
              style: const TextStyle(
                  color: LinkUpColors.textSecondary, fontSize: 14),
              textAlign: TextAlign.center),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: onRetry,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [LinkUpColors.primary, LinkUpColors.gradientB],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('Try again',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}

// Imports for MessagesView used in home
//

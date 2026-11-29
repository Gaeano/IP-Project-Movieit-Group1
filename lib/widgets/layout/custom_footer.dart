import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:movieit/theme/movieit_theme.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomFooter extends StatelessWidget {
  final ScrollController? scrollController;

  const CustomFooter({super.key, this.scrollController});

  static const String _repoUrl =
      'https://github.com/Gaeano/IP-Project-Movieit-Group1';

  static const List<({String name, String handle, String url})> _devs = [
    (name: 'Jules', handle: '@ladajules', url: 'https://github.com/ladajules'),
    (name: 'Gaea', handle: '@Gaeano', url: 'https://github.com/Gaeano'),
    (name: 'Althea', handle: '@xysonie', url: 'https://github.com/xysonie'),
    (name: 'Cisco', handle: '@cisco', url: 'https://github.com/TheSchneide'),
    (name: 'Miguel', handle: '@miguel', url: 'https://github.com/M-Estavillo'),
  ];

  void _scrollToTop(BuildContext context) {
    if (scrollController != null && scrollController!.hasClients) {
      scrollController!.animateTo(
        0,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeOutCubic,
      );
      return;
    }

    final scrollable = Scrollable.maybeOf(context);
    if (scrollable != null) {
      scrollable.position.animateTo(
        0,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.movieItTheme;
    final isMobile = MediaQuery.sizeOf(context).width < 720;

    return ClipRect(
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF0A0912),
                    const Color(0xFF100A1F),
                    const Color(0xFF07070C),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 40,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 520,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      theme.accent.withValues(alpha: 0.18),
                      const Color(0xFF3B82F6).withValues(alpha: 0.08),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: CustomPaint(
              painter: _DotGridPainter(
                color: Colors.white.withValues(alpha: 0.035),
              ),
            ),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: theme.accent.withValues(alpha: 0.25),
                    width: 1,
                  ),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    isMobile ? 20 : 48,
                    36,
                    isMobile ? 20 : 48,
                    24,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _EditorialTopSection(
                        isMobile: isMobile,
                        devs: _devs,
                        repoUrl: _repoUrl,
                      ),
                      const SizedBox(height: 36),
                      _DashedDivider(color: Colors.white.withValues(alpha: 0.1)),
                      const SizedBox(height: 32),
                      _HeroBrandLink(repoUrl: _repoUrl),
                      const SizedBox(height: 28),
                      const _CareLabelBadge(),
                      const SizedBox(height: 32),
                      Divider(
                        color: Colors.white.withValues(alpha: 0.08),
                        thickness: 1,
                      ),
                      const SizedBox(height: 16),
                      _BottomUtilityBar(
                        isMobile: isMobile,
                        onBackToTop: () => _scrollToTop(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditorialTopSection extends StatelessWidget {
  final bool isMobile;
  final List<({String name, String handle, String url})> devs;
  final String repoUrl;

  const _EditorialTopSection({
    required this.isMobile,
    required this.devs,
    required this.repoUrl,
  });

  @override
  Widget build(BuildContext context) {
    final navColumn = _FooterColumn(
      label: 'NAVIGATE',
      children: const [
        _RouteLink(label: 'Home', route: '/'),
        _RouteLink(label: 'My Planner', route: '/planner'),
        _RouteLink(label: 'Privacy Policy', route: '/privacy'),
      ],
    );

    final devsColumn = _FooterColumn(
      label: 'THE DEVS',
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: devs
              .map((d) => _DevChip(name: d.name, url: d.url))
              .toList(),
        ),
      ],
    );

    final projectColumn = _FooterColumn(
      label: 'OPEN SOURCE',
      alignEnd: !isMobile,
      children: [
        _ExternalTextLink(label: 'GitHub Repository', url: repoUrl),
        const SizedBox(height: 6),
        Text(
          'SEE PROJECT DOCUMENTATION',
          style: GoogleFonts.spaceMono(
            color: Colors.white38,
            fontSize: 11,
          ),
        ),
      ],
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          navColumn,
          const SizedBox(height: 24),
          devsColumn,
          const SizedBox(height: 24),
          projectColumn,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 2, child: navColumn),
        Expanded(flex: 5, child: devsColumn),
        Expanded(flex: 3, child: projectColumn),
      ],
    );
  }
}

class _HeroBrandLink extends StatefulWidget {
  final String repoUrl;
  const _HeroBrandLink({required this.repoUrl});

  @override
  State<_HeroBrandLink> createState() => _HeroBrandLinkState();
}

class _HeroBrandLinkState extends State<_HeroBrandLink> {
  bool _hovered = false;

  Future<void> _openRepo() async {
    final uri = Uri.parse(widget.repoUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.movieItTheme;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: _openRepo,
        child: Tooltip(
          message: 'Open MovieIT on GitHub',
          child: AnimatedScale(
            scale: _hovered ? 1.03 : 1.0,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      AnimatedRotation(
                        turns: _hovered ? -0.04 : -0.015,
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutBack,
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: theme.accent.withValues(
                              alpha: _hovered ? 0.22 : 0.12,
                            ),
                            border: Border.all(
                              color: theme.accent.withValues(
                                alpha: _hovered ? 0.7 : 0.3,
                              ),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: theme.accent.withValues(
                                  alpha: _hovered ? 0.45 : 0.2,
                                ),
                                blurRadius: _hovered ? 28 : 16,
                              ),
                            ],
                          ),
                          child: Image.asset(
                            'assets/icons/popcorn_icon.png',
                            color: Colors.white,
                            width: 54,
                            height: 54,
                          ),
                        ),
                      ),
                      const SizedBox(width: 22),
                      ShaderMask(
                        shaderCallback: (bounds) => LinearGradient(
                          colors: _hovered
                              ? const [
                                  Color(0xFFFFFFFF),
                                  Color(0xFFC4B5FD),
                                  Color(0xFF60A5FA),
                                ]
                              : const [
                                  Color(0xFFFFFFFF),
                                  Color(0xFFA78BFA),
                                  Color(0xFF818CF8),
                                ],
                        ).createShader(bounds),
                        child: Text(
                          'MovieIT',
                          style: GoogleFonts.bagelFatOne(
                            color: Colors.white,
                            fontSize: 96,
                            height: 1.0,
                            letterSpacing: 2,
                            shadows: [
                              Shadow(
                                color: theme.accent.withValues(
                                  alpha: _hovered ? 0.65 : 0.35,
                                ),
                                blurRadius: _hovered ? 32 : 18,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                AnimatedOpacity(
                  opacity: _hovered ? 1.0 : 0.55,
                  duration: const Duration(milliseconds: 180),
                  child: Text(
                    'STAR ON GITHUB ↗',
                    style: GoogleFonts.spaceMono(
                      color: theme.accent,
                      fontSize: 11,
                      letterSpacing: 2.2,
                      fontWeight: FontWeight.w600,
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

class _CareLabelBadge extends StatelessWidget {
  const _CareLabelBadge();

  @override
  Widget build(BuildContext context) {
    final mono = GoogleFonts.spaceMono(
      color: Colors.white60,
      fontSize: 11,
      height: 1.5,
      letterSpacing: 0.8,
    );

    return Column(
      children: [
        Text('CRAFTED FOR MOVIE LOVERS', style: mono),
        Text(
          'WITH 100% LOVE',
          style: mono.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            _CareIcon(Icons.local_movies_outlined),
            SizedBox(width: 10),
            _CareIcon(Icons.favorite_border_rounded),
            SizedBox(width: 10),
            _CareIcon(Icons.auto_awesome_outlined),
            SizedBox(width: 10),
            _CareIcon(Icons.code_rounded),
          ],
        ),
        const SizedBox(height: 8),
        Text('INDECISIVE KA? MOVIEIT NA!', style: mono),
      ],
    );
  }
}

class _CareIcon extends StatelessWidget {
  final IconData icon;
  const _CareIcon(this.icon);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white24),
      ),
      child: Icon(icon, size: 13, color: Colors.white70),
    );
  }
}

class _BottomUtilityBar extends StatelessWidget {
  final bool isMobile;
  final VoidCallback onBackToTop;

  const _BottomUtilityBar({
    required this.isMobile,
    required this.onBackToTop,
  });

  @override
  Widget build(BuildContext context) {
    final style = GoogleFonts.spaceMono(color: Colors.white38, fontSize: 11);

    final copyright = Text(
      '© ${DateTime.now().year} MovieIT. All rights reserved.',
      style: style,
    );

    final backToTop = MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onBackToTop,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('BACK TO TOP', style: style.copyWith(color: Colors.white70)),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_upward_rounded, size: 13, color: Colors.white70),
          ],
        ),
      ),
    );

    if (isMobile) {
      return Column(
        children: [
          backToTop,
          const SizedBox(height: 10),
          copyright,
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('V2.0', style: style),
        copyright,
        backToTop,
      ],
    );
  }
}

class _FooterColumn extends StatelessWidget {
  final String label;
  final List<Widget> children;
  final bool alignEnd;

  const _FooterColumn({
    required this.label,
    required this.children,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.spaceMono(
            color: Colors.white38,
            fontSize: 10,
            letterSpacing: 1.8,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }
}

class _DevChip extends StatefulWidget {
  final String name;
  final String url;

  const _DevChip({required this.name, required this.url});

  @override
  State<_DevChip> createState() => _DevChipState();
}

class _DevChipState extends State<_DevChip> {
  bool _hovered = false;

  Future<void> _launch() async {
    final uri = Uri.parse(widget.url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.movieItTheme;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: _launch,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: _hovered
                ? theme.accent.withValues(alpha: 0.16)
                : Colors.white.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _hovered
                  ? theme.accent.withValues(alpha: 0.65)
                  : Colors.white.withValues(alpha: 0.1),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.name,
                style: GoogleFonts.syne(
                  color: _hovered ? Colors.white : Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 5),
              Icon(
                Icons.north_east_rounded,
                size: 12,
                color: _hovered ? theme.accent : Colors.white38,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RouteLink extends StatefulWidget {
  final String label;
  final String route;

  const _RouteLink({required this.label, required this.route});

  @override
  State<_RouteLink> createState() => _RouteLinkState();
}

class _RouteLinkState extends State<_RouteLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.movieItTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: () => context.go(widget.route),
          child: Text(
            widget.label,
            style: GoogleFonts.syne(
              color: _hovered ? theme.accent : Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _ExternalTextLink extends StatefulWidget {
  final String label;
  final String url;

  const _ExternalTextLink({required this.label, required this.url});

  @override
  State<_ExternalTextLink> createState() => _ExternalTextLinkState();
}

class _ExternalTextLinkState extends State<_ExternalTextLink> {
  bool _hovered = false;

  Future<void> _launch() async {
    final uri = Uri.parse(widget.url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.movieItTheme;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: _launch,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.label,
              style: GoogleFonts.syne(
                color: _hovered ? theme.accent : Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.north_east_rounded,
              size: 13,
              color: _hovered ? theme.accent : Colors.white54,
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedDivider extends StatelessWidget {
  final Color color;
  const _DashedDivider({required this.color});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = (constraints.maxWidth / 8).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
            (_) => Container(width: 4, height: 1, color: color),
          ),
        );
      },
    );
  }
}

class _DotGridPainter extends CustomPainter {
  final Color color;
  const _DotGridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const spacing = 24.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter oldDelegate) =>
      oldDelegate.color != color;
}
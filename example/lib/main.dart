import 'package:flutter/material.dart';
import 'package:luma_glass_ui/luma_glass_ui.dart';

void main() => runApp(const GalleryApp());

class GalleryApp extends StatefulWidget {
  const GalleryApp({super.key});

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  bool dark = false;
  int backdrop = 0;
  int accent = 0;
  int tab = 0;
  bool selectedChip = true;
  bool busy = false;
  bool checked = true;
  bool switched = true;
  int radioChoice = 0;
  int selectedTab = 0;
  double sliderValue = 0.6;
  RangeValues rangeValues = const RangeValues(0.25, 0.75);
  int stepperValue = 2;
  DateTime? pickedDate;
  final search = TextEditingController();
  final sectionKeys = {
    for (final title in [
      'Surfaces',
      'Buttons',
      'Inputs',
      'Content',
      'Navigation',
      'Feedback',
      'Overlays',
    ])
      title: GlobalKey(),
  };

  static const accents = [
    Color(0xFF6B65DA),
    Color(0xFF147F9A),
    Color(0xFFD85B89),
  ];

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final seed = accents[accent];
    final theme = ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: seed,
        brightness: dark ? Brightness.dark : Brightness.light,
      ),
      scaffoldBackgroundColor: Colors.transparent,
      fontFamily: 'Roboto',
    );
    return MaterialApp(
      title: 'Luma Glass UI',
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: Builder(builder: (context) => _page(context)),
    );
  }

  Widget _page(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 850;
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: _Backdrop(index: backdrop, dark: dark),
          ),
          SafeArea(
            child: Row(
              children: [
                if (wide) _Sidebar(onJump: _jump),
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            wide ? 48 : 20,
                            26,
                            wide ? 48 : 20,
                            0,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.blur_on_rounded,
                                    color: cs.primary,
                                    size: 30,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'LUMA',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 3,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                  const Spacer(),
                                  if (!wide)
                                    Builder(
                                      builder: (anchorContext) =>
                                          GlassIconButton(
                                            icon: Icons.menu_rounded,
                                            tooltip: 'Browse sections',
                                            onPressed: () async {
                                              final title =
                                                  await showGlassMenu<String>(
                                                    anchorContext,
                                                    anchor: glassAnchorOf(
                                                      anchorContext,
                                                    ),
                                                    items: [
                                                      for (final name
                                                          in sectionKeys.keys)
                                                        GlassMenuItem(
                                                          value: name,
                                                          label: name,
                                                          icon: Icons
                                                              .widgets_outlined,
                                                        ),
                                                    ],
                                                  );
                                              if (title != null) _jump(title);
                                            },
                                          ),
                                    ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'v0.1.0',
                                    style: TextStyle(
                                      color: cs.onSurface.withValues(
                                        alpha: 0.6,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 58),
                              Text(
                                'Glass, with room to breathe.',
                                style: TextStyle(
                                  fontSize: wide ? 52 : 34,
                                  height: 1.08,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -2,
                                  color: cs.onSurface,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 650,
                                ),
                                child: Text(
                                  'A Flutter UI kit shaped by the glass surfaces in NoteTogether. Try every component here, switch the light and backdrop, then take the same widgets into your app.',
                                  style: TextStyle(
                                    fontSize: 16,
                                    height: 1.5,
                                    color: cs.onSurface.withValues(alpha: 0.72),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 26),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  GlassButton(
                                    label: 'Get started',
                                    icon: Icons.code_rounded,
                                    emphasized: true,
                                    onPressed: () => _showCode(context),
                                  ),
                                  GlassButton(
                                    label: 'Explore widgets',
                                    icon: Icons.widgets_outlined,
                                    onPressed: () => _jump('Surfaces'),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 44),
                              GlassCard(
                                padding: const EdgeInsets.all(18),
                                child: Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  spacing: 20,
                                  runSpacing: 16,
                                  children: [
                                    _Setting(
                                      title: 'Appearance',
                                      child: GlassSegmentedControl<bool>(
                                        segments: const [
                                          GlassSegment(
                                            value: false,
                                            label: 'Light',
                                            icon: Icons.light_mode_outlined,
                                          ),
                                          GlassSegment(
                                            value: true,
                                            label: 'Dark',
                                            icon: Icons.dark_mode_outlined,
                                          ),
                                        ],
                                        value: dark,
                                        onChanged: (v) =>
                                            setState(() => dark = v),
                                      ),
                                    ),
                                    _Setting(
                                      title: 'Backdrop',
                                      child: GlassSelect<int>(
                                        value: backdrop,
                                        options: const [
                                          GlassOption(
                                            value: 0,
                                            label: 'Aurora',
                                            icon: Icons.auto_awesome_outlined,
                                          ),
                                          GlassOption(
                                            value: 1,
                                            label: 'Warm',
                                            icon: Icons.wb_sunny_outlined,
                                          ),
                                          GlassOption(
                                            value: 2,
                                            label: 'Ocean',
                                            icon: Icons.water_outlined,
                                          ),
                                        ],
                                        onChanged: (value) =>
                                            setState(() => backdrop = value),
                                      ),
                                    ),
                                    _Setting(
                                      title: 'Accent',
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          for (
                                            var i = 0;
                                            i < accents.length;
                                            i++
                                          ) ...[
                                            if (i > 0) const SizedBox(width: 7),
                                            GlassColorSwatch(
                                              color: accents[i],
                                              label: [
                                                'Violet',
                                                'Teal',
                                                'Rose',
                                              ][i],
                                              selected: i == accent,
                                              onPressed: () =>
                                                  setState(() => accent = i),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 54),
                              _section(
                                'Surfaces',
                                'Blur, tint, rim light and depth over a real backdrop.',
                                [
                                  _DemoCard(
                                    title: 'Floating',
                                    subtitle:
                                        'For controls that sit above content',
                                    child: SizedBox(
                                      width: 190,
                                      child: GlassSurface.floating(
                                        borderRadius: BorderRadius.circular(99),
                                        child: const Padding(
                                          padding: EdgeInsets.all(18),
                                          child: Center(
                                            child: Text('Floating surface'),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Detail pane',
                                    subtitle: 'A quieter workspace layer',
                                    child: SizedBox(
                                      width: 210,
                                      child: GlassCard(
                                        child: const Text(
                                          'A note on glass.\nTap through to the world behind it.',
                                        ),
                                      ),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Menu surface',
                                    subtitle: 'Focused and readable',
                                    child: SizedBox(
                                      width: 175,
                                      child: GlassSurface.menu(
                                        borderRadius: BorderRadius.circular(16),
                                        child: const Padding(
                                          padding: EdgeInsets.all(18),
                                          child: Text(
                                            'More options\n\nShare  •  Save',
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Page wash',
                                    subtitle: 'A gentle layer over imagery',
                                    child: SizedBox(
                                      width: 185,
                                      child: GlassSurface.pageWash(
                                        child: const Padding(
                                          padding: EdgeInsets.all(20),
                                          child: Text(
                                            'Your content\nstays legible.',
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'App bar scrim',
                                    subtitle: 'Pair with a body scrim',
                                    child: SizedBox(
                                      width: 200,
                                      height: 72,
                                      child: Stack(
                                        children: const [
                                          Positioned.fill(
                                            child: GlassSurface.appBarScrim(),
                                          ),
                                          Center(child: Text('Page title')),
                                        ],
                                      ),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Standalone app bar',
                                    subtitle: 'Lighter over unwashed wallpaper',
                                    child: SizedBox(
                                      width: 200,
                                      height: 72,
                                      child: Stack(
                                        children: const [
                                          Positioned.fill(
                                            child:
                                                GlassSurface.standaloneAppBarScrim(),
                                          ),
                                          Center(child: Text('Page title')),
                                        ],
                                      ),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Body scrim',
                                    subtitle: 'The page-wide reading layer',
                                    child: SizedBox(
                                      width: 200,
                                      height: 72,
                                      child: GlassSurface.bodyScrim(
                                        child: const Center(
                                          child: Text('Reading surface'),
                                        ),
                                      ),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Photo wash',
                                    subtitle: 'An accent tint over imagery',
                                    child: SizedBox(
                                      width: 200,
                                      height: 72,
                                      child: Stack(
                                        children: const [
                                          Positioned.fill(
                                            child: GlassSurface.photoWash(),
                                          ),
                                          Center(child: Text('Photo header')),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 48),
                              _section(
                                'Buttons',
                                'Touchable actions, selection chips and icon controls.',
                                [
                                  _DemoCard(
                                    title: 'Buttons',
                                    subtitle:
                                        'Primary, quiet and loading states',
                                    child: Wrap(
                                      spacing: 10,
                                      runSpacing: 10,
                                      children: [
                                        GlassButton(
                                          label: 'Continue',
                                          emphasized: true,
                                          icon: Icons.arrow_forward,
                                          onPressed: () =>
                                              _toast(context, 'Button pressed'),
                                        ),
                                        GlassButton(
                                          label: busy
                                              ? 'Working'
                                              : 'Try loading',
                                          busy: busy,
                                          onPressed: () async {
                                            setState(() => busy = true);
                                            await Future<void>.delayed(
                                              const Duration(seconds: 1),
                                            );
                                            if (mounted) {
                                              setState(() => busy = false);
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Chips',
                                    subtitle: 'Selection with gentle emphasis',
                                    child: Wrap(
                                      spacing: 8,
                                      children: [
                                        GlassChip(
                                          label: 'Favorites',
                                          icon: Icons.favorite_outline,
                                          selected: selectedChip,
                                          onPressed: () => setState(
                                            () => selectedChip = !selectedChip,
                                          ),
                                        ),
                                        GlassChip(
                                          label: 'Recent',
                                          onPressed: () => _toast(
                                            context,
                                            'Recent selected',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Icon buttons',
                                    subtitle: 'Compact, labelled actions',
                                    child: Wrap(
                                      spacing: 10,
                                      runSpacing: 10,
                                      children: [
                                        GlassIconButton(
                                          icon: Icons.favorite_outline,
                                          tooltip: 'Favorite',
                                          selected: selectedChip,
                                          onPressed: () => setState(
                                            () => selectedChip = !selectedChip,
                                          ),
                                        ),
                                        GlassIconButton(
                                          icon: Icons.share_outlined,
                                          tooltip: 'Share',
                                          onPressed: () =>
                                              _toast(context, 'Share tapped'),
                                        ),
                                        GlassIconButton(
                                          icon: Icons.delete_outline,
                                          tooltip: 'Disabled',
                                          onPressed: null,
                                        ),
                                      ],
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Floating action',
                                    subtitle: 'The primary page action',
                                    child: GlassFloatingActionButton(
                                      icon: Icons.add_rounded,
                                      tooltip: 'Create item',
                                      onPressed: () =>
                                          _toast(context, 'Create item'),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Text field',
                                    subtitle:
                                        'Inset glass with focus treatment',
                                    child: SizedBox(
                                      width: 230,
                                      child: GlassTextField(
                                        controller: search,
                                        label: 'Your idea',
                                        hint: 'Write something…',
                                      ),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Action tile',
                                    subtitle: 'Card and row layouts',
                                    child: SizedBox(
                                      width: 240,
                                      child: GlassActionTile(
                                        icon: Icons.add_rounded,
                                        title: 'New project',
                                        subtitle: 'Start with a blank canvas',
                                        onTap: () =>
                                            _toast(context, 'New project'),
                                      ),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Action row',
                                    subtitle: 'The compact tile layout',
                                    child: SizedBox(
                                      width: 240,
                                      child: GlassActionTile(
                                        icon: Icons.upload_file_outlined,
                                        title: 'Import files',
                                        subtitle: 'Choose from your device',
                                        layout: GlassActionTileLayout.row,
                                        onTap: () =>
                                            _toast(context, 'Import files'),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 48),
                              _section(
                                'Inputs',
                                'The common Flutter form choices, all in the same glass language.',
                                [
                                  _DemoCard(
                                    title: 'Search',
                                    subtitle: 'Focused glass input',
                                    child: SizedBox(
                                      width: 240,
                                      child: GlassSearchField(
                                        hint: 'Search widgets',
                                      ),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Checkbox',
                                    subtitle: 'Select an independent option',
                                    child: GlassCheckbox(
                                      label: 'Include notes',
                                      value: checked,
                                      onChanged: (value) =>
                                          setState(() => checked = value),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Radio',
                                    subtitle: 'Choose one of a group',
                                    child: SizedBox(
                                      width: 235,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          GlassRadio<int>(
                                            label: 'Compact',
                                            value: 0,
                                            groupValue: radioChoice,
                                            onChanged: (value) => setState(
                                              () => radioChoice = value,
                                            ),
                                          ),
                                          const SizedBox(height: 7),
                                          GlassRadio<int>(
                                            label: 'Comfortable',
                                            value: 1,
                                            groupValue: radioChoice,
                                            onChanged: (value) => setState(
                                              () => radioChoice = value,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Switch',
                                    subtitle: 'Toggle a setting',
                                    child: GlassSwitch(
                                      label: 'Notifications',
                                      value: switched,
                                      onChanged: (value) =>
                                          setState(() => switched = value),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Slider',
                                    subtitle: 'Adjust a continuous value',
                                    child: SizedBox(
                                      width: 240,
                                      child: GlassSlider(
                                        label: 'Intensity',
                                        value: sliderValue,
                                        onChanged: (value) =>
                                            setState(() => sliderValue = value),
                                      ),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Range slider',
                                    subtitle: 'Choose two bounds',
                                    child: SizedBox(
                                      width: 240,
                                      child: GlassRangeSlider(
                                        label: 'Range',
                                        values: rangeValues,
                                        onChanged: (values) => setState(
                                          () => rangeValues = values,
                                        ),
                                      ),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Stepper',
                                    subtitle: 'Increment a quantity',
                                    child: SizedBox(
                                      width: 240,
                                      child: GlassStepper(
                                        label: 'Guests',
                                        value: stepperValue,
                                        min: 0,
                                        max: 9,
                                        onChanged: (value) => setState(
                                          () => stepperValue = value,
                                        ),
                                      ),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Segmented control',
                                    subtitle: 'Select a view',
                                    child: GlassSegmentedControl<int>(
                                      segments: const [
                                        GlassSegment(value: 0, label: 'Day'),
                                        GlassSegment(value: 1, label: 'Week'),
                                        GlassSegment(value: 2, label: 'Month'),
                                      ],
                                      value: selectedTab,
                                      onChanged: (value) =>
                                          setState(() => selectedTab = value),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Select menu',
                                    subtitle: 'An anchored glass choice',
                                    child: GlassSelect<int>(
                                      value: backdrop,
                                      options: const [
                                        GlassOption(
                                          value: 0,
                                          label: 'Aurora',
                                          icon: Icons.auto_awesome_outlined,
                                        ),
                                        GlassOption(
                                          value: 1,
                                          label: 'Warm',
                                          icon: Icons.wb_sunny_outlined,
                                        ),
                                        GlassOption(
                                          value: 2,
                                          label: 'Ocean',
                                          icon: Icons.water_outlined,
                                        ),
                                      ],
                                      onChanged: (value) =>
                                          setState(() => backdrop = value),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Date picker',
                                    subtitle: 'Calendar in a glass dialog',
                                    child: GlassButton(
                                      label: pickedDate == null
                                          ? 'Choose date'
                                          : '${pickedDate!.year}-${pickedDate!.month}-${pickedDate!.day}',
                                      icon: Icons.calendar_today_outlined,
                                      onPressed: () async {
                                        final date = await showGlassDatePicker(
                                          context,
                                          initialDate:
                                              pickedDate ?? DateTime.now(),
                                          firstDate: DateTime(2020),
                                          lastDate: DateTime(2100),
                                        );
                                        if (mounted && date != null) {
                                          setState(() => pickedDate = date);
                                        }
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 48),
                              _section(
                                'Content',
                                'Rows, grouped details and small visual signals.',
                                [
                                  _DemoCard(
                                    title: 'List row',
                                    subtitle: 'A tappable glass item',
                                    child: SizedBox(
                                      width: 245,
                                      child: GlassListTile(
                                        title: 'Weekly planning',
                                        subtitle: 'Updated today',
                                        leading: const GlassAvatar(
                                          initials: 'WP',
                                          size: 36,
                                        ),
                                        trailing: const Icon(
                                          Icons.chevron_right,
                                        ),
                                        onTap: () =>
                                            _toast(context, 'Opened list'),
                                      ),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Expansion',
                                    subtitle: 'Reveal details in place',
                                    child: SizedBox(
                                      width: 245,
                                      child: GlassExpansionTile(
                                        title: 'How it works',
                                        leading: const Icon(
                                          Icons.help_outline,
                                          size: 20,
                                        ),
                                        children: const [
                                          Text(
                                            'Tap to reveal more detail while the background stays visible.',
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Avatar and badge',
                                    subtitle: 'People and counts',
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        GlassAvatar(initials: 'NT'),
                                        SizedBox(width: 10),
                                        GlassBadge(
                                          label: '3 new',
                                          icon: Icons.notifications_none,
                                        ),
                                      ],
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Divider',
                                    subtitle: 'A quiet separator',
                                    child: const SizedBox(
                                      width: 220,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text('Above'),
                                          SizedBox(height: 12),
                                          GlassDivider(),
                                          SizedBox(height: 12),
                                          Text('Below'),
                                        ],
                                      ),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'App bar',
                                    subtitle: 'Top wash and hairline',
                                    child: SizedBox(
                                      width: 250,
                                      child: GlassAppBar(
                                        title: 'Your lists',
                                        leading: const Icon(
                                          Icons.arrow_back,
                                          size: 20,
                                        ),
                                        actions: [
                                          GlassIconButton(
                                            icon: Icons.more_horiz,
                                            tooltip: 'More',
                                            onPressed: () =>
                                                _toast(context, 'More'),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 48),
                              _section(
                                'Navigation',
                                'A compact dock that lets the backdrop show through.',
                                [
                                  _DemoCard(
                                    title: 'Navigation dock',
                                    subtitle: 'Select a destination',
                                    child: GlassNavigationDock(
                                      destinations: const [
                                        GlassDestination(
                                          icon: Icons.home_outlined,
                                          label: 'Home',
                                        ),
                                        GlassDestination(
                                          icon: Icons.list_alt_outlined,
                                          label: 'Lists',
                                        ),
                                        GlassDestination(
                                          icon: Icons.person_outline,
                                          label: 'Profile',
                                        ),
                                      ],
                                      selectedIndex: tab,
                                      onSelected: (index) =>
                                          setState(() => tab = index),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Tabs',
                                    subtitle: 'Move between sections',
                                    child: GlassTabs(
                                      labels: const ['Overview', 'Files'],
                                      selectedIndex: selectedTab == 0 ? 0 : 1,
                                      onSelected: (index) =>
                                          setState(() => selectedTab = index),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 48),
                              _section(
                                'Feedback',
                                'Progress, status and temporary messages.',
                                [
                                  _DemoCard(
                                    title: 'Progress bar',
                                    subtitle: 'Show completion in context',
                                    child: const SizedBox(
                                      width: 230,
                                      child: GlassProgressBar(
                                        value: 0.7,
                                        label: 'Uploading',
                                      ),
                                    ),
                                  ),
                                  const _DemoCard(
                                    title: 'Spinner',
                                    subtitle: 'A focused loading state',
                                    child: GlassSpinner(),
                                  ),
                                  const _DemoCard(
                                    title: 'Status banner',
                                    subtitle: 'Highlight a message',
                                    child: SizedBox(
                                      width: 235,
                                      child: GlassStatusBanner(
                                        message: 'Everything is saved',
                                        icon: Icons.check_circle_outline,
                                      ),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Snackbar',
                                    subtitle: 'Temporary floating feedback',
                                    child: GlassButton(
                                      label: 'Show message',
                                      icon: Icons.notifications_outlined,
                                      onPressed: () => _toast(
                                        context,
                                        'Saved to your collection',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 48),
                              _section(
                                'Overlays',
                                'Try the real routes, not a static mockup.',
                                [
                                  _DemoCard(
                                    title: 'Dialog',
                                    subtitle: 'Readable over a dim barrier',
                                    child: GlassButton(
                                      label: 'Open dialog',
                                      icon: Icons.open_in_new,
                                      onPressed: () => showGlassDialog<void>(
                                        context,
                                        barrierColor: Colors.black.withValues(
                                          alpha: 0.38,
                                        ),
                                        builder: (ctx) => GlassDialog.opaque(
                                          title: 'A clear decision',
                                          actions: [
                                            GlassButton(
                                              label: 'Close',
                                              onPressed: () =>
                                                  Navigator.pop(ctx),
                                            ),
                                          ],
                                          child: const Text(
                                            'The solid reading surface keeps this copy clear while glass actions remain available.',
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Bottom sheet',
                                    subtitle:
                                        'Solid surface for forms and lists',
                                    child: GlassButton(
                                      label: 'Open sheet',
                                      icon: Icons.vertical_align_top,
                                      onPressed: () => showGlassSheet<void>(
                                        context,
                                        solidSurface: true,
                                        builder: (ctx) => GlassSheet.opaque(
                                          title: 'Your options',
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              GlassListTile(
                                                title: 'Share',
                                                leading: const Icon(
                                                  Icons.share_outlined,
                                                ),
                                                onTap: () => Navigator.pop(ctx),
                                              ),
                                              const SizedBox(height: 8),
                                              GlassListTile(
                                                title: 'Save',
                                                leading: const Icon(
                                                  Icons.bookmark_outline,
                                                ),
                                                onTap: () => Navigator.pop(ctx),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  _DemoCard(
                                    title: 'Anchored menu',
                                    subtitle: 'Positioned beside its trigger',
                                    child: Builder(
                                      builder: (anchorContext) => GlassButton(
                                        label: 'Open menu',
                                        icon: Icons.more_horiz,
                                        onPressed: () async {
                                          final choice =
                                              await showGlassMenu<String>(
                                                anchorContext,
                                                anchor: glassAnchorOf(
                                                  anchorContext,
                                                ),
                                                items: const [
                                                  GlassMenuItem(
                                                    value: 'Edit',
                                                    label: 'Edit',
                                                    icon: Icons.edit_outlined,
                                                  ),
                                                  GlassMenuItem(
                                                    value: 'Share',
                                                    label: 'Share',
                                                    icon: Icons.share_outlined,
                                                  ),
                                                  GlassMenuItem(
                                                    value: 'Delete',
                                                    label: 'Delete',
                                                    icon: Icons.delete_outline,
                                                    destructive: true,
                                                  ),
                                                ],
                                              );
                                          if (context.mounted &&
                                              choice != null) {
                                            _toast(context, '$choice selected');
                                          }
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 72),
                              Text(
                                'LUMA GLASS UI   ·   Built from the visual system of NoteTogether',
                                style: TextStyle(
                                  fontSize: 11,
                                  letterSpacing: 1.3,
                                  color: cs.onSurface.withValues(alpha: 0.55),
                                ),
                              ),
                              const SizedBox(height: 35),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String title, String subtitle, List<Widget> cards) {
    return Column(
      key: sectionKeys[title],
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 29,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.7,
          ),
        ),
        const SizedBox(height: 5),
        Text(subtitle, style: const TextStyle(fontSize: 14)),
        const SizedBox(height: 18),
        Wrap(spacing: 16, runSpacing: 16, children: cards),
      ],
    );
  }

  void _jump(String title) {
    final target = sectionKeys[title]?.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        alignment: 0.04,
      );
    }
  }

  void _toast(BuildContext context, String message) =>
      showGlassSnackBar(context, message);

  void _showCode(BuildContext context) => showGlassDialog<void>(
    context,
    builder: (ctx) => GlassDialog(
      title: 'Start with a surface',
      actions: [
        GlassButton(label: 'Done', onPressed: () => Navigator.pop(ctx)),
      ],
      child: const SelectableText(
        'flutter pub add luma_glass_ui\n\nimport \'package:luma_glass_ui/luma_glass_ui.dart\';\n\nGlassCard(child: Text(\'Hello, glass!\'))',
      ),
    ),
  );
}

class _Setting extends StatelessWidget {
  const _Setting({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
          color: Theme.of(context).colorScheme.onSurface
              .withValues(alpha: 0.62),
        ),
      ),
      const SizedBox(height: 5),
      child,
    ],
  );
}

class _DemoCard extends StatelessWidget {
  const _DemoCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });
  final String title;
  final String subtitle;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: 310,
      height: 230,
      child: GlassCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: cs.onSurface.withValues(alpha: 0.67),
              ),
            ),
            Expanded(
              child: Center(child: SingleChildScrollView(child: child)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.onJump});
  final ValueChanged<String> onJump;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 210,
    child: GlassSurface.bodyScrim(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 30, 14, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'EXPLORE',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.6,
              ),
            ),
            const SizedBox(height: 26),
            Expanded(
              child: ListView(
                children: [
                  for (final (title, icon) in [
                    ('Surfaces', Icons.layers_outlined),
                    ('Buttons', Icons.touch_app_outlined),
                    ('Inputs', Icons.tune_rounded),
                    ('Content', Icons.view_list_outlined),
                    ('Navigation', Icons.space_dashboard_outlined),
                    ('Feedback', Icons.notifications_none),
                    ('Overlays', Icons.crop_square_rounded),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GlassListTile(
                        leading: Icon(icon, size: 19),
                        title: title,
                        onTap: () => onJump(title),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Flutter only\nLight + dark\nResponsive',
              style: TextStyle(fontSize: 12, height: 1.8),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.index, required this.dark});
  final int index;
  final bool dark;
  @override
  Widget build(BuildContext context) {
    final palette = switch (index) {
      1 => [
        const Color(0xFFFFCEBA),
        const Color(0xFFF5E4C9),
        const Color(0xFFD5A5AD),
      ],
      2 => [
        const Color(0xFF9BD9DB),
        const Color(0xFFB1CFE4),
        const Color(0xFF688EA8),
      ],
      _ => [
        const Color(0xFFB6A8EB),
        const Color(0xFFB7DDE1),
        const Color(0xFFF1BED0),
      ],
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? [
                  const Color(0xFF101827),
                  const Color(0xFF24283C),
                  const Color(0xFF1A1830),
                ]
              : [
                  const Color(0xFFF7F7FB),
                  palette[1].withValues(alpha: 0.65),
                  const Color(0xFFFCF9F4),
                ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 70,
            right: -110,
            child: _blob(350, palette[0].withValues(alpha: dark ? 0.35 : 0.7)),
          ),
          Positioned(
            top: 520,
            left: 190,
            child: _blob(420, palette[1].withValues(alpha: dark ? 0.27 : 0.6)),
          ),
          Positioned(
            bottom: 40,
            right: 130,
            child: _blob(370, palette[2].withValues(alpha: dark ? 0.27 : 0.55)),
          ),
        ],
      ),
    );
  }

  Widget _blob(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
    ),
  );
}

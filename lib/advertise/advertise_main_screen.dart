import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:advertisment_screen/advertise/models/branch_theme.dart';
import 'package:advertisment_screen/advertise/widgets/display_time_widget.dart';
import 'package:advertisment_screen/advertise/widgets/tab_hearder.dart';
import 'package:advertisment_screen/domain/branch/branch.dart';
import 'package:advertisment_screen/advertise/currencybill_board_widgets/currency_billboard_container_widget.dart';
import 'package:advertisment_screen/advertise/widgets/offer_description_banner.dart';
import 'package:advertisment_screen/advertise/widgets/no_data_found_widget.dart';
import 'package:advertisment_screen/core/responsive/responsive_helper.dart';

class AdvertisementMainHomeScreen extends StatefulWidget {
  final bool enableRemoteTheme;

  const AdvertisementMainHomeScreen({
    super.key,
    this.enableRemoteTheme = true,
  });
  @override
  State<AdvertisementMainHomeScreen> createState() =>
      _AdvertisementMainHomeScreenState();
}

class _AdvertisementMainHomeScreenState
    extends State<AdvertisementMainHomeScreen>
    with SingleTickerProviderStateMixin {
  late final BranchService _branchService;
  List<Branch>? _branches;
  bool _isLoading = false;
  bool _hasError = false;
  final FocusNode _keyboardFocusNode = FocusNode();
  bool _isLandscapeMode = false;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _branchService = BranchService();
    _loadBranches();
    // Initialize orientation state - default to portrait
    _isLandscapeMode = false;
    // Start timer to refresh branch rates every 20 seconds in the background
    _refreshTimer = Timer.periodic(const Duration(seconds: 100), (timer) {
      _loadBranches(backgroundRefresh: true);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _keyboardFocusNode.requestFocus();
    });
  }

  void _toggleOrientation() {
    setState(() {
      _isLandscapeMode = !_isLandscapeMode;
    });

    if (_isLandscapeMode) {
      // Switch to landscape
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      print('🔄 Switched to Landscape mode');
    } else {
      // Switch to portrait
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
      print('🔄 Switched to Portrait mode');
    }
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    _refreshTimer?.cancel();
    _keyboardFocusNode.dispose();
    _branchService.dispose();
    super.dispose();
  }

  Future<void> _loadBranches({bool backgroundRefresh = false}) async {
    if (!mounted) return;

    // Only show loading indicator for initial load, not for background refreshes
    if (!backgroundRefresh) {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });
    }

    try {
      final locationRequest = LocationRequest.defaultLocation();

      final branches = await _branchService
          .getAllBranchByLongitudeAndLatitude(locationRequest);

      if (mounted) {
        setState(() {
          _branches = branches;
          _isLoading = false;
          _hasError = false;
        });
      }
    } catch (_) {
      if (mounted) {
        // Only update error state if not a background refresh
        // Background refresh failures should be silent
        if (!backgroundRefresh) {
          setState(() {
            _branches = [];
            _isLoading = false;
            _hasError = true;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final hasBranches = _branches?.isNotEmpty ?? false;
    final Branch? firstBranch = hasBranches ? _branches!.first : null;
    final theme = BranchTheme.fromBranch(
      firstBranch,
      useRemoteTheme: widget.enableRemoteTheme,
    );

    // Use tracked state for desktop, MediaQuery for mobile
    final isLandscape =
        Platform.isWindows || Platform.isMacOS || Platform.isLinux
            ? _isLandscapeMode
            : responsive.isLandscape;

    return KeyboardListener(
        focusNode: _keyboardFocusNode,
        onKeyEvent: (KeyEvent event) {
          if (event is KeyDownEvent) {
            final isMac = Platform.isMacOS;
            final keyboard = HardwareKeyboard.instance;
            final isControlPressed = keyboard.isControlPressed;
            final isMetaPressed = keyboard.isMetaPressed;
            final isShiftPressed = keyboard.isShiftPressed;
            final isP = event.logicalKey == LogicalKeyboardKey.keyP;
            final isR = event.logicalKey == LogicalKeyboardKey.keyR;
            final isF5 = event.logicalKey == LogicalKeyboardKey.f5;

            print(
                '🔑 Key pressed: ${event.logicalKey}, Control: $isControlPressed, Meta: $isMetaPressed, Shift: $isShiftPressed, Mac: $isMac');

            // Refresh functionality: Ctrl+R / Cmd+R or F5
            if (isR && (isControlPressed || (isMac && isMetaPressed)) || isF5) {
              print('🔄 Refresh triggered');
              _loadBranches();
            }

            // Windows/Linux: Ctrl+Shift+P
            // Mac: Cmd+Shift+P or Ctrl+Shift+P (both work)
            if (isP && isShiftPressed) {
              if (isMac && isMetaPressed) {
                // Mac: Cmd+Shift+P
                print('✅ Mac Cmd+Shift+P detected');
                _toggleOrientation();
              } else if (isControlPressed) {
                // Windows/Linux: Ctrl+Shift+P or Mac: Ctrl+Shift+P
                print('✅ Ctrl+Shift+P detected');
                _toggleOrientation();
              }
            }
          }
        },
        child: Scaffold(
          backgroundColor: const Color(0xFF001128),
          body: Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF001128), Color(0xFF001D3D)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                responsive.getPadding(24),
                0,
                responsive.getPadding(24),
                responsive.getPadding(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  DateTimeDisplay(
                    branchName: 'LARI EXCHANGE',
                    headerBackgroundColor: theme.headerBackground,
                    headerBackgroundGradient: theme.headerBackgroundGradient,
                    branchNameTextColor: theme.branchNameTextColor,
                    clockTextColor: theme.clockTextColor,
                    calendarTextColor: theme.calendarTextColor,
                    branchImageAsset:
                        'assets/images/branch_logo.png', // Branch logo asset path
                  ),
                  _isLoading
                      ? Expanded(
                          child: Center(
                            child: CircularProgressIndicator(
                              color: theme.currencyTextColor ?? Colors.white,
                            ),
                          ),
                        )
                      : (_branches == null || _branches!.isEmpty)
                          ? Expanded(
                              child: NoDataFoundWidget(
                                theme: theme,
                                isError: _hasError,
                                onRefresh: () => _loadBranches(),
                              ),
                            )
                          : Expanded(
                              child: Column(
                              children: [
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(
                                          responsive.getBorderRadius(14)),
                                      border: Border.all(
                                        color: const Color(0xFFFF7900),
                                        width: 1.5,
                                      ),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: Column(
                                      children: [
                                        TabHearder(theme: theme),
                                        Expanded(
                                          child:
                                              CurrenceyBillBoardContainerWidget(
                                            branches: _branches,
                                            theme: theme,
                                            tileHeight: responsive.getHeight(
                                                isLandscape ? 0.076 : 0.046),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(height: responsive.getSpacing(4)),
                                Text(
                                  '* Rates are subject to change without prior notice.',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: responsive.getFontSize(11),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: responsive.getSpacing(6)),
                                if (!isLandscape)
                                  OfferDescriptionBanner(
                                    branches: _branches,
                                    theme: theme,
                                  ),
                                SizedBox(height: responsive.getSpacing(10)),
                                _ServiceStrip(),
                                SizedBox(height: responsive.getSpacing(10)),
                                _SupportFooter(),
                              ],
                            )),
                ],
              ),
            ),
          ),
        ));
  }
}

class _ServiceStrip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    const services = [
      (Icons.public, 'MONEY\nTRANSFER'),
      (Icons.payments_outlined, 'CASH\nPICKUP'),
      (Icons.phone_android, 'MOBILE\nTOP UP'),
      (Icons.receipt_long, 'BILL\nPAYMENT'),
      (Icons.flight_takeoff, 'TRAVEL\nCARD'),
      (Icons.credit_card, 'PREPAID CARD\nMASTERCARD'),
    ];

    return Container(
      height: responsive.getHeight(0.08),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(responsive.getBorderRadius(12)),
        border: Border.all(color: const Color(0xFFFF7900), width: 1.2),
      ),
      child: Row(
        children: [
          for (int i = 0; i < services.length; i++) ...[
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  i == 0
                      ? Image.asset(
                          'assets/images/lari_mark.png',
                          height: responsive.getIconSize(32),
                          fit: BoxFit.contain,
                        )
                      : Icon(
                          services[i].$1,
                          color: const Color(0xFF07143A),
                          size: responsive.getIconSize(32),
                        ),
                  SizedBox(height: responsive.getSpacing(4)),
                  Text(
                    services[i].$2,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF07143A),
                      fontSize: responsive.getFontSize(10),
                      fontWeight: FontWeight.w800,
                      height: 1.05,
                    ),
                  ),
                ],
              ),
            ),
            if (i != services.length - 1)
              Container(
                  width: 1, height: double.infinity, color: Colors.black12),
          ],
        ],
      ),
    );
  }
}

class _SupportFooter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    return SizedBox(
      height: responsive.getHeight(0.074),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            right: responsive.getWidth(0.035),
            child: Row(
              children: [
                _FooterInfo(
                  icon: Icons.verified_user_outlined,
                  title: 'SAFE & SECURE',
                  subtitle: 'Your trust,\nour priority.',
                ),
                const _CatchphraseMark(),
                _FooterInfo(
                  icon: Icons.language,
                  title: 'GLOBAL REACH',
                  subtitle: 'Connecting you\nworldwide.',
                ),
                _FooterInfo(
                  icon: Icons.headset_mic_outlined,
                  title: '24/7 CUSTOMER SUPPORT',
                  subtitle: '600 555 999\nwww.lariexchange.com',
                  largeSubtitle: true,
                ),
              ],
            ),
          ),
          Positioned(
            right: 0,
            bottom: -responsive.getPadding(6),
            child: Opacity(
              opacity: 0.42,
              child: Image.asset(
                'assets/images/ravi_uncle.png',
                height: responsive.getHeight(0.078),
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CatchphraseMark extends StatelessWidget {
  const _CatchphraseMark();

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    return Expanded(
      child: Center(
        child: Container(
          width: responsive.getWidth(0.18),
          padding: EdgeInsets.symmetric(
            horizontal: responsive.getPadding(14),
            vertical: responsive.getPadding(8),
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(responsive.getBorderRadius(10)),
            border: Border.all(
              color: const Color(0xFFFF7900).withValues(alpha: 0.5),
              width: 1,
            ),
          ),
          child: Image.asset(
            'assets/images/consideritdone.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

class _FooterInfo extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool largeSubtitle;

  const _FooterInfo({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.largeSubtitle = false,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    return Expanded(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: Colors.white.withValues(alpha: 0.86),
            size: responsive.getIconSize(34),
          ),
          SizedBox(width: responsive.getSpacing(14)),
          Flexible(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: responsive.getFontSize(11),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 2,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: responsive.getFontSize(largeSubtitle ? 16 : 11),
                    fontWeight:
                        largeSubtitle ? FontWeight.w800 : FontWeight.w400,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

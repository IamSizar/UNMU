import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../../services/api_service.dart';
import '../../controllers/watchlist_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../theme/halal_fintech_theme.dart';
import '../../utils/stock_logo_utils.dart';
import '../../utils/haptic_utils.dart';
import '../../utils/platform_utils.dart';
import '../../utils/explanation_translator.dart';
import '../../controllers/language_controller.dart';
import 'certificate_screen.dart';
import 'widgets/detail_bottom_bar.dart';
import 'widgets/fundamentals_grid.dart';
import 'widgets/grade_hero.dart';
import 'widgets/info_sections.dart';
import 'widgets/purification_card.dart';
import 'widgets/screening_card.dart';
import 'widgets/screening_logic.dart';
import 'package:halalstocks/widgets/platform_adaptive/platform_spinner.dart';

class StockDetailScreen extends StatefulWidget {
  final String ticker;
  final String exchange;

  const StockDetailScreen({
    super.key,
    required this.ticker,
    required this.exchange,
  });

  @override
  State<StockDetailScreen> createState() => _StockDetailScreenState();
}

class _StockDetailScreenState extends State<StockDetailScreen> {
  Map<String, dynamic>? _stockData;
  bool _isLoading = true;
  String? _error;
  bool _isFollowing = false;

  @override
  void initState() {
    super.initState();
    _loadStockDetails();
    _checkFollowing();
  }

  Future<void> _loadStockDetails() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data = await ApiService.getStockDetails(
        widget.ticker,
        widget.exchange,
      );
      setState(() {
        _stockData = data;
        _isLoading = false;
      });
      _checkFollowing();
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _checkFollowing() async {
    if (!mounted) return;
    final authProvider = Get.find<AuthController>();
    if (authProvider.isAuthenticated && _stockData != null) {
      final watchlistProvider = Get.find<WatchlistController>();
      final stockId = _stockData!['stock']?['id'];
      if (stockId != null && mounted) {
        setState(() {
          _isFollowing = watchlistProvider.isInWatchlist(stockId);
        });
      }
    }
  }

  Future<void> _toggleFollow() async {
    await HapticUtils.lightTap();
    final authProvider = Get.find<AuthController>();
    if (!authProvider.isAuthenticated) {
      // Show login prompt
      return;
    }

    final watchlistProvider = Get.find<WatchlistController>();
    final stockId = _stockData!['stock']?['id'];
    if (stockId == null) return;

    setState(() {
      _isFollowing = !_isFollowing;
    });

    final success = _isFollowing
        ? await watchlistProvider.addToWatchlist(authProvider.token, stockId)
        : await watchlistProvider.removeFromWatchlist(
            authProvider.token,
            stockId,
          );

    if (!success) {
      setState(() {
        _isFollowing = !_isFollowing;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: isDark
            ? HalalFintechTheme.backgroundDark
            : HalalFintechTheme.backgroundLight,
        appBar: _buildAppBar(context, theme, isDark),
        body: Center(
          child: PlatformSpinner(color: HalalFintechTheme.accentGreen),
        ),
      );
    }

    if (_error != null || _stockData == null) {
      return Scaffold(
        backgroundColor: isDark
            ? HalalFintechTheme.backgroundDark
            : HalalFintechTheme.backgroundLight,
        appBar: _buildAppBar(context, theme, isDark),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: isDark
                      ? HalalFintechTheme.textSecondaryDark
                      : HalalFintechTheme.textSecondaryLight,
                ),
                const SizedBox(height: 16),
                Text(
                  _error ?? 'common.error'.tr,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: isDark
                        ? HalalFintechTheme.textSecondaryDark
                        : HalalFintechTheme.textSecondaryLight,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _loadStockDetails,
                  child: Text('common.retry'.tr),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final stock = _stockData!['stock'] as Map<String, dynamic>?;
    final shariahStatus =
        _stockData!['shariah_status'] as Map<String, dynamic>?;
    final fundamentals = _stockData!['fundamentals'] as Map<String, dynamic>?;
    final analystRatings = _stockData!['analyst_ratings'] as List<dynamic>?;
    final paysZakat = shariahStatus?['pays_zakat'] as bool? ?? false;
    final status = shariahStatus?['status']?.toString() ?? 'UNKNOWN';
    final purification = _num(shariahStatus?['purification_rate']);

    return Scaffold(
      backgroundColor: isDark
          ? HalalFintechTheme.backgroundDark
          : HalalFintechTheme.backgroundLight,
      appBar: _buildAppBar(context, theme, isDark),
      bottomNavigationBar: DetailBottomBar(
        inWatchlist: _isFollowing,
        onWatchlist: _toggleFollow,
        onCertificate: _openCertificate,
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _hero(stock, status, shariahStatus)),
          if (shariahStatus != null)
            SliverToBoxAdapter(child: _screening(shariahStatus, status)),
          if (purification != null && purification > 0)
            SliverToBoxAdapter(child: PurificationCard(ratePercent: purification)),
          if (fundamentals != null)
            SliverToBoxAdapter(child: _fundamentals(fundamentals)),
          if (stock?['description'] != null)
            SliverToBoxAdapter(
              child: AboutCard(text: stock!['description'].toString()),
            ),
          if (stock != null)
            SliverToBoxAdapter(
              child: StockInfoCard(rows: _infoRows(stock)),
            ),
          SliverToBoxAdapter(
            child: ZakatCard(paysZakat: paysZakat),
          ),
          if (analystRatings != null && analystRatings.isNotEmpty)
            SliverToBoxAdapter(
              child: AnalystCard(
                  ratings: analystRatings.whereType<Map<String, dynamic>>().toList()),
            ),
          SliverToBoxAdapter(child: _disclaimer(isDark)),
        ],
      ),
    );
  }

  // ── redesigned sections (widgets/) ─────────────────────────────────────
  static double? _num(Object? v) => v is num ? v.toDouble() : null;

  void _openCertificate() => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CertificateScreen(
            ticker: widget.ticker,
            exchange: widget.exchange,
          ),
        ),
      );

  List<CheckResult> _results(Map<String, dynamic>? ss, String status) {
    final debt = _num(ss?['debt_ratio']), income = _num(ss?['haram_income_ratio']);
    return [
      activityCheck(status, debt, income),
      debtCheck(debt).result,
      incomeCheck(income).result,
    ];
  }

  Widget _hero(Map<String, dynamic>? stock, String status, Map<String, dynamic>? ss) {
    final ticker = stock?['ticker']?.toString() ?? widget.ticker;
    final exchange = stock?['exchange']?.toString() ?? widget.exchange;
    final color = HalalFintechTheme.getStatusColor(status);
    return GradeHero(
      name: stock?['name']?.toString() ?? widget.ticker,
      ticker: ticker,
      exchange: exchange,
      status: status,
      grade: ss?['grade']?.toString(),
      checksPassed: ss == null ? 0 : passedCount(_results(ss, status)),
      logo: Image.network(
        StockLogoUtils.getStockLogoUrl(ticker, exchange: exchange),
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => ColoredBox(
          color: color,
          child: Center(
            child: Text(ticker.isNotEmpty ? ticker[0].toUpperCase() : '?',
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }

  Widget _screening(Map<String, dynamic> ss, String status) {
    final isArabic = Get.find<LanguageController>().isArabic;
    final debt = _num(ss['debt_ratio']), income = _num(ss['haram_income_ratio']);
    final raw = [ss['reason'], ss['explanation']]
        .whereType<Object>()
        .map((e) => ExplanationTranslator.translate(e.toString(), isArabic))
        .where((e) => e.trim().isNotEmpty)
        .toSet()
        .join('\n\n');
    final asOf = ss['as_of_date']?.toString();
    return ScreeningCard(
      activity: activityCheck(status, debt, income),
      debt: debtCheck(debt),
      income: incomeCheck(income),
      reason: raw,
      asOf: (asOf == null || asOf.length < 10) ? null : asOf.substring(0, 10),
    );
  }

  Widget _fundamentals(Map<String, dynamic> f) => FundamentalsGrid(
        title: 'stock.fundamentals'.tr,
        items: [
          MapEntry('stock.totalAssets'.tr, compactMoney(f['total_assets'] as num?)),
          MapEntry('stock.totalDebt'.tr, compactMoney(f['total_debt'] as num?)),
          MapEntry('stock.cashAndEquiv'.tr, compactMoney(f['cash_and_equiv'] as num?)),
          MapEntry('stock.totalRevenue'.tr, compactMoney(f['total_revenue'] as num?)),
          MapEntry('stock.netIncome'.tr, compactMoney(f['net_income'] as num?)),
        ],
      );

  List<MapEntry<String, String>> _infoRows(Map<String, dynamic> stock) => [
        if (stock['country'] != null) MapEntry('stock.country'.tr, stock['country'].toString()),
        if (stock['region_code'] != null) MapEntry('stock.region'.tr, stock['region_code'].toString()),
        if (stock['sector'] != null) MapEntry('stock.sector'.tr, stock['sector'].toString()),
        if (stock['industry'] != null) MapEntry('stock.industry'.tr, stock['industry'].toString()),
        if (stock['market_cap'] != null) MapEntry('stock.marketCap'.tr, compactMoney(stock['market_cap'] as num?)),
      ];

  Widget _disclaimer(bool isDark) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Text(
          'stockDetail.disclaimer'.tr,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            height: 1.5,
            color: isDark ? HalalFintechTheme.textSecondaryDark : HalalFintechTheme.textSecondaryLight,
          ),
        ),
      );

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    ThemeData theme,
    bool isDark,
  ) {
    if (PlatformUtils.isIOS) {
      return CupertinoNavigationBar(
        middle: Text(
          'stock.title'.tr,
          style: TextStyle(
            color: isDark
                ? HalalFintechTheme.textPrimaryDark
                : HalalFintechTheme.textPrimaryLight,
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              onPressed: _loadStockDetails,
              child: const Icon(CupertinoIcons.refresh, size: 20),
            ),
          ],
        ),
        backgroundColor: isDark
            ? HalalFintechTheme.backgroundDark
            : HalalFintechTheme.backgroundLight,
        border: null,
      );
    }

    return AppBar(
      title: Text('stock.title'.tr),
      backgroundColor: isDark
          ? HalalFintechTheme.backgroundDark
          : HalalFintechTheme.backgroundLight,
      elevation: 0,
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: _loadStockDetails,
          tooltip: 'common.refresh'.tr,
        ),
      ],
    );
  }

}

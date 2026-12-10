import 'package:airsentine1/models/personal_telemetry.dart';
import 'package:airsentine1/providers/auth_provider.dart';
import 'package:airsentine1/providers/telemetry_provider.dart';
import 'package:airsentine1/services/bluetooth_telemetry_service.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

class PersonalDashboardPage extends ConsumerWidget {
  const PersonalDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final telemetryState = ref.watch(telemetryProvider);
    final isConnected =
        telemetryState.connectionStatus == BluetoothConnectionStatus.connected ||
            telemetryState.connectionStatus ==
                BluetoothConnectionStatus.simulatorMode;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    final isDesktop = screenWidth >= 900;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor =
        isDark ? const Color(0xFF10B981) : const Color(0xFF007791);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.bluetooth_audio, color: primaryColor),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'PERSONAL TELEMETRY',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 14.0 : (isDesktop ? 28.0 : 20.0)),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. User Profile Header Card
                _buildProfileBanner(context, ref, authState, isMobile),
                SizedBox(height: isMobile ? 14 : 20),

                // 2. Bluetooth Connection & Scanner Control
                _buildBluetoothControlCard(
                  context,
                  ref,
                  telemetryState,
                  isMobile,
                  isDark,
                ),
                SizedBox(height: isMobile ? 14 : 20),

                if (isConnected && telemetryState.currentReading != null) ...[
                  // 3. Live Telemetry Gauge & Real-time Metrics
                  _buildLiveTelemetryGrid(
                    context,
                    telemetryState.currentReading!,
                    isDark,
                  ),
                  SizedBox(height: isMobile ? 14 : 20),

                  // 4. Personalized Exposure Trend Chart
                  _buildExposureChart(
                    context,
                    telemetryState.history,
                    isMobile,
                    isDark,
                  ),
                  SizedBox(height: isMobile ? 14 : 20),

                  // 5. Health Advice Card
                  _buildPersonalizedHealthAdvice(
                    context,
                    telemetryState.currentReading!,
                    isMobile,
                  ),
                  SizedBox(height: isMobile ? 14 : 20),
                ] else if (!isConnected) ...[
                  _buildDisconnectedState(context, ref, isMobile),
                  SizedBox(height: isMobile ? 14 : 20),
                ],

                // 6. Saved Telemetry History Log
                _buildTelemetryLogTable(
                  context,
                  telemetryState.history,
                  isMobile,
                  isDark,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileBanner(
    BuildContext context,
    WidgetRef ref,
    AuthState authState,
    bool isMobile,
  ) {
    final user = authState.user;
    final initial =
        (user != null && user.name.isNotEmpty) ? user.name[0].toUpperCase() : 'G';

    final actionButton = user != null
        ? OutlinedButton.icon(
            onPressed: () => ref.read(authProvider.notifier).logout(),
            icon: const Icon(Icons.logout, size: 16, color: Colors.redAccent),
            label: const Text('Sign Out',
                style: TextStyle(color: Colors.redAccent)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.redAccent),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
          )
        : ElevatedButton.icon(
            onPressed: () => context.go('/login'),
            icon: const Icon(Icons.login, size: 16),
            label: const Text('Sign In'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF007791),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
          );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: isMobile ? 24 : 30,
                backgroundColor: const Color(0xFF007791),
                child: Text(
                  initial,
                  style: TextStyle(
                    fontSize: isMobile ? 20 : 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              SizedBox(width: isMobile ? 12 : 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user != null
                          ? 'Welcome, ${user.name}!'
                          : 'Welcome, Guest User',
                      style: TextStyle(
                        fontSize: isMobile ? 17 : 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user != null
                          ? 'Personal Telemetry Dashboard • ${user.email}'
                          : 'Sign in to sync your personal Bluetooth telemetry data across devices.',
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: isMobile ? 12 : 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isMobile) ...[
                const SizedBox(width: 12),
                actionButton,
              ],
            ],
          ),
          if (isMobile) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: actionButton,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBluetoothControlCard(
    BuildContext context,
    WidgetRef ref,
    TelemetryState state,
    bool isMobile,
    bool isDark,
  ) {
    final status = state.connectionStatus;
    final isConnected = status == BluetoothConnectionStatus.connected ||
        status == BluetoothConnectionStatus.simulatorMode;
    final cardPad = isMobile ? 16.0 : 20.0;

    final Widget actionButton = !isConnected
        ? ElevatedButton.icon(
            onPressed: state.isScanning
                ? null
                : () => ref.read(telemetryProvider.notifier).scanDevices(),
            icon: state.isScanning
                ? const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.search, size: 16),
            label: Text(state.isScanning ? 'Scanning...' : 'Scan Bluetooth'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF007791),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          )
        : OutlinedButton.icon(
            onPressed: () =>
                ref.read(telemetryProvider.notifier).disconnectDevice(),
            icon: const Icon(Icons.bluetooth_disabled, size: 16),
            label: const Text('Disconnect'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(cardPad),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 540;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (isConnected ? Colors.blue : Colors.grey)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.bluetooth_audio,
                        color: isConnected ? Colors.blue : Colors.grey,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Bluetooth Telemetry Sensor',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            state.connectedDevice != null
                                ? 'Connected: ${state.connectedDevice!.name}'
                                : 'Status: ${status.name.toUpperCase()}',
                            style: TextStyle(
                              fontSize: 13,
                              color: isConnected
                                  ? (isDark
                                      ? Colors.greenAccent[400]
                                      : Colors.green[700])
                                  : (isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[600]),
                              fontWeight: isConnected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (!isNarrow) ...[
                      const SizedBox(width: 12),
                      actionButton,
                    ],
                  ],
                ),
                if (isNarrow) ...[
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: actionButton,
                  ),
                ],
                if (state.availableDevices.isNotEmpty && !isConnected) ...[
                  const Divider(height: 24),
                  const Text(
                    'Available Devices Nearby:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  Column(
                    children: state.availableDevices.map((device) {
                      final isVeryNarrow = constraints.maxWidth < 380;
                      final connectBtn = ElevatedButton(
                        onPressed: () => ref
                            .read(telemetryProvider.notifier)
                            .connectDevice(device),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF007791),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text('Connect'),
                      );

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF28231E)
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark
                                ? const Color(0xFF38322B)
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  device.isSimulator
                                      ? Icons.sensors_outlined
                                      : Icons.bluetooth,
                                  color: const Color(0xFF007791),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        device.name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'ID: ${device.id} • Signal: ${device.rssi} dBm',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: isDark
                                              ? Colors.grey[400]
                                              : Colors.grey[600],
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                if (!isVeryNarrow) ...[
                                  const SizedBox(width: 10),
                                  connectBtn,
                                ],
                              ],
                            ),
                            if (isVeryNarrow) ...[
                              const SizedBox(height: 10),
                              connectBtn,
                            ],
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildLiveTelemetryGrid(
    BuildContext context,
    PersonalTelemetry telemetry,
    bool isDark,
  ) {
    final aqiColor = _getAqiColor(telemetry.aqi);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isStacked = constraints.maxWidth < 680;
        final isSingleColMetrics = constraints.maxWidth < 340;

        final aqiCard = Card(
          margin: EdgeInsets.zero,
          color: aqiColor.withValues(alpha: 0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: aqiColor, width: 2),
          ),
          child: Padding(
            padding: EdgeInsets.all(isStacked ? 16 : 20),
            child: isStacked
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'PERSONAL AQI',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: aqiColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              telemetry.aqiCategory.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${telemetry.aqi}',
                        style: TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.w900,
                          color: aqiColor,
                          height: 1.0,
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      const Text(
                        'PERSONAL AQI',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${telemetry.aqi}',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w900,
                          color: aqiColor,
                        ),
                      ),
                      Text(
                        telemetry.aqiCategory,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: aqiColor,
                        ),
                      ),
                    ],
                  ),
          ),
        );

        final pm25Tile = _buildMetricTile(
          'PM2.5',
          '${telemetry.pm25} µg/m³',
          Icons.air,
          Colors.orange,
          isDark,
        );
        final pm10Tile = _buildMetricTile(
          'PM10',
          '${telemetry.pm10} µg/m³',
          Icons.grain,
          Colors.deepOrange,
          isDark,
        );
        final tempTile = _buildMetricTile(
          'Temperature',
          '${telemetry.temperature} °C',
          Icons.thermostat,
          Colors.blue,
          isDark,
        );
        final humTile = _buildMetricTile(
          'Humidity',
          '${telemetry.humidity} %',
          Icons.water_drop,
          Colors.teal,
          isDark,
        );

        final metricsBlock = isSingleColMetrics
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  pm25Tile,
                  const SizedBox(height: 10),
                  pm10Tile,
                  const SizedBox(height: 10),
                  tempTile,
                  const SizedBox(height: 10),
                  humTile,
                ],
              )
            : Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: pm25Tile),
                      const SizedBox(width: 10),
                      Expanded(child: pm10Tile),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: tempTile),
                      const SizedBox(width: 10),
                      Expanded(child: humTile),
                    ],
                  ),
                ],
              );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Live Personal Sensor Streams',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (isStacked) ...[
              aqiCard,
              const SizedBox(height: 12),
              metricsBlock,
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 2, child: aqiCard),
                  const SizedBox(width: 12),
                  Expanded(flex: 3, child: metricsBlock),
                ],
              ),
          ],
        );
      },
    );
  }

  Widget _buildMetricTile(
    String label,
    String value,
    IconData icon,
    Color color,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1B18) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF2E2924) : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? const Color(0xFFF5F2EB) : const Color(0xFF0F172A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExposureChart(
    BuildContext context,
    List<PersonalTelemetry> history,
    bool isMobile,
    bool isDark,
  ) {
    if (history.isEmpty) return const SizedBox.shrink();

    final spots = history.reversed.toList().asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.aqi.toDouble());
    }).toList();

    final labelInterval = (spots.length / (isMobile ? 4 : 6))
        .ceil()
        .toDouble()
        .clamp(1.0, 10.0);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Personal AQI Exposure History Stream',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Real-time Bluetooth sensor stream history',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey[400] : Colors.grey,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: isMobile ? 180 : 210,
              child: LineChart(
                LineChartData(
                  gridData:
                      const FlGridData(show: true, drawVerticalLine: false),
                  titlesData: FlTitlesData(
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 36,
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: labelInterval,
                        reservedSize: 24,
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: const Color(0xFF007791),
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: const Color(0xFF007791).withValues(alpha: 0.15),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonalizedHealthAdvice(
    BuildContext context,
    PersonalTelemetry telemetry,
    bool isMobile,
  ) {
    String adviceText;
    IconData iconData;
    Color color;

    if (telemetry.aqi <= 50) {
      adviceText =
          'Air quality is great! Ideal for outdoor activities and exercise.';
      iconData = Icons.sentiment_very_satisfied;
      color = Colors.green;
    } else if (telemetry.aqi <= 100) {
      adviceText =
          'Air quality is acceptable. Sensitive individuals should consider limiting prolonged outdoor exertion.';
      iconData = Icons.sentiment_satisfied;
      color = Colors.amber.shade800;
    } else {
      adviceText =
          'High personal pollutant exposure detected! Consider wearing an N95 mask and using an air purifier indoors.';
      iconData = Icons.warning_amber_rounded;
      color = Colors.red;
    }

    return Container(
      padding: EdgeInsets.all(isMobile ? 14 : 16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(iconData, color: color, size: isMobile ? 30 : 36),
          SizedBox(width: isMobile ? 12 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Personalized Health Recommendation',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, color: color, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(adviceText, style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisconnectedState(
    BuildContext context,
    WidgetRef ref,
    bool isMobile,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 20 : 32),
        child: Center(
          child: Column(
            children: [
              const Icon(Icons.bluetooth_searching,
                  size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              const Text(
                'No Bluetooth Telemetry Device Connected',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              const Text(
                'Tap "Scan Bluetooth" above to pair your personal AQI monitor or start the BLE Simulator.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: isMobile ? double.infinity : null,
                child: ElevatedButton.icon(
                  onPressed: () =>
                      ref.read(telemetryProvider.notifier).scanDevices(),
                  icon: const Icon(Icons.search),
                  label: const Text('Scan & Connect Now'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF007791),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTelemetryLogTable(
    BuildContext context,
    List<PersonalTelemetry> history,
    bool isMobile,
    bool isDark,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Personal Telemetry Log History (SQLite Cached)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (history.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: Text('No telemetry logs recorded yet.')),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: history.length > 10 ? 10 : history.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (context, index) {
                  final item = history[index];
                  final timeStr =
                      DateFormat('MMM dd, yyyy • HH:mm:ss').format(item.timestamp);
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: _getAqiColor(item.aqi),
                      radius: 18,
                      child: Text(
                        '${item.aqi}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    title: Text(
                      'Personal AQI: ${item.aqi} (${item.aqiCategory})',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '$timeStr • PM2.5: ${item.pm25} µg/m³ • PM10: ${item.pm10} µg/m³',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey[400] : Colors.grey[700],
                      ),
                    ),
                    trailing: Icon(
                      item.isSynced
                          ? Icons.cloud_done
                          : Icons.cloud_upload_outlined,
                      size: 18,
                      color: item.isSynced ? Colors.green : Colors.grey,
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Color _getAqiColor(int aqi) {
    if (aqi <= 50) return Colors.green;
    if (aqi <= 100) return Colors.amber.shade700;
    if (aqi <= 150) return Colors.orange;
    if (aqi <= 200) return Colors.red;
    if (aqi <= 300) return Colors.purple;
    return Colors.brown;
  }
}

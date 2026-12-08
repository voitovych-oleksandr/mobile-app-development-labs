import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mobile_labs/core/app_routes.dart';
import 'package:mobile_labs/domain/errors/domain_exception.dart';
import 'package:mobile_labs/domain/models/outage_slot.dart';
import 'package:mobile_labs/domain/repositories/outage_repository.dart';
import 'package:mobile_labs/domain/services/network_service.dart';
import 'package:mobile_labs/domain/services/telemetry_source.dart';
import 'package:mobile_labs/screens/dashboard_content.dart';
import 'package:mobile_labs/screens/dashboard_monitor.dart';
import 'package:mobile_labs/widgets/outage_form_dialog.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    required this.outageRepository,
    required this.networkService,
    required this.telemetrySource,
    super.key,
  });

  final OutageRepository outageRepository;
  final NetworkService networkService;
  final TelemetrySource telemetrySource;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final DashboardMonitor _monitor;
  late Future<List<OutageSlot>> _outagesFuture;

  @override
  void initState() {
    super.initState();
    _monitor = DashboardMonitor(
      networkService: widget.networkService,
      telemetrySource: widget.telemetrySource,
      onChanged: _onMonitorChanged,
      onReconnected: _reload,
    );
    _outagesFuture = widget.outageRepository.getAll();
    unawaited(_monitor.start());
  }

  @override
  void dispose() {
    _monitor.dispose();
    super.dispose();
  }

  void _onMonitorChanged() {
    if (mounted) setState(() {});
  }

  /// Новий Future змушує FutureBuilder перезапитати дані.
  /// Поки йде запит, старі дані лишаються на екрані.
  void _reload() {
    setState(() {
      _outagesFuture = widget.outageRepository.getAll();
    });
  }

  /// Зміна на сервері. Помилку показуємо SnackBar, список лишається на місці.
  Future<void> _change(Future<void> Function() action) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await action();
    } on DomainException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
      return;
    }
    if (!mounted) return;
    _reload();
  }

  Future<void> _openForm(OutageSlot? existing) async {
    final OutageSlot? result = await showDialog<OutageSlot>(
      context: context,
      builder: (BuildContext context) => OutageFormDialog(initial: existing),
    );
    if (result == null) return;
    await _change(
      () => existing == null
          ? widget.outageRepository.add(result)
          : widget.outageRepository.update(result),
    );
  }

  Future<void> _delete(OutageSlot slot) =>
      _change(() => widget.outageRepository.delete(slot.id));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PowerPlan'),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.profile),
          ),
        ],
      ),
      body: DashboardContent(
        monitor: _monitor,
        outagesFuture: _outagesFuture,
        onAdd: () => _openForm(null),
        onRetry: _reload,
        onEdit: _openForm,
        onDelete: _delete,
      ),
    );
  }
}

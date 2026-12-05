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
  List<OutageSlot> _outages = const <OutageSlot>[];
  bool _isLoading = true;
  late final DashboardMonitor _monitor;

  @override
  void initState() {
    super.initState();
    _monitor = DashboardMonitor(
      networkService: widget.networkService,
      telemetrySource: widget.telemetrySource,
      onChanged: _onMonitorChanged,
    );
    _load();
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

  Future<void> _load() async {
    final List<OutageSlot> items = await widget.outageRepository.getAll();
    if (!mounted) return;
    setState(() {
      _outages = items;
      _isLoading = false;
    });
  }

  Future<void> _openForm(OutageSlot? existing) async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final OutageSlot? result = await showDialog<OutageSlot>(
      context: context,
      builder: (BuildContext context) => OutageFormDialog(initial: existing),
    );
    if (result == null) return;

    try {
      if (existing == null) {
        await widget.outageRepository.add(result);
      } else {
        await widget.outageRepository.update(result);
      }
      if (!mounted) return;
      await _load();
    } on DomainException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _delete(OutageSlot slot) async {
    await widget.outageRepository.delete(slot.id);
    if (!mounted) return;
    await _load();
  }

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
        outages: _outages,
        isLoading: _isLoading,
        onAdd: () => _openForm(null),
        onEdit: _openForm,
        onDelete: _delete,
      ),
    );
  }
}

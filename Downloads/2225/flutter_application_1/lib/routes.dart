import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class BusRoute {
  String name;
  String from;
  String to;
  String time;
  List<String> stops;

  BusRoute({
    required this.name,
    required this.from,
    required this.to,
    required this.time,
    required this.stops,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'from': from,
        'to': to,
        'time': time,
        'stops': stops,
      };

  factory BusRoute.fromJson(Map<String, dynamic> json) => BusRoute(
        name: json['name'] as String? ?? '',
        from: json['from'] as String? ?? '',
        to: json['to'] as String? ?? '',
        time: json['time'] as String? ?? '',
        stops: (json['stops'] as List<dynamic>?)?.map((e) => e as String).toList() ?? [],
      );
}

class RouteListPage extends StatefulWidget {
  final VoidCallback onThemeToggle;
  final ThemeMode themeMode;
  const RouteListPage({
    super.key,
    required this.onThemeToggle,
    required this.themeMode,
  });

  @override
  State<RouteListPage> createState() => _RouteListPageState();
}

class _RouteListPageState extends State<RouteListPage> {
  final List<BusRoute> _routes = [];
  static const _prefsKey = 'saved_routes_json';

  @override
  void initState() {
    super.initState();
    _loadRoutes().then((_) {
      if (_routes.isEmpty) {
        setState(() {
          _routes.add(
            BusRoute(
              name: 'Casa → Campus',
              from: 'Casa',
              to: 'Campus',
              time: '07:00',
              stops: ['Ponto 1', 'Ponto 2'],
            ),
          );
        });
        _saveRoutes();
      }
    });
  }

  Future<void> _loadRoutes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_prefsKey);
      if (jsonString != null && jsonString.isNotEmpty) {
        final List<dynamic> data = json.decode(jsonString) as List<dynamic>;
        _routes
          ..clear()
          ..addAll(data.map((e) => BusRoute.fromJson(e as Map<String, dynamic>)));
        setState(() {});
      }
    } catch (_) {
      // ignore errors and keep default behavior
    }
  }

  Future<void> _saveRoutes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = json.encode(_routes.map((r) => r.toJson()).toList());
      await prefs.setString(_prefsKey, jsonString);
    } catch (_) {
      // ignore save errors
    }
  }

  void _addRoute(BusRoute route) {
    setState(() {
      _routes.add(route);
    });
    _saveRoutes();
  }

  void _editRoute(int index, BusRoute route) {
    setState(() {
      _routes[index] = route;
    });
    _saveRoutes();
  }

  @override
  Widget build(BuildContext context) {
    final highlightColor = Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF343437)
        : const Color.fromRGBO(40, 41, 136, 1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Minhas Rotas'),
        actions: [
          IconButton(
            icon: Icon(
              widget.themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode,
              color: Theme.of(context).colorScheme.secondary,
            ),
            tooltip: 'Trocar tema',
            onPressed: widget.onThemeToggle,
          ),
        ],
      ),
      body: _routes.isEmpty
          ? const Center(child: Text('Nenhuma rota cadastrada.'))
          : ListView.builder(
              itemCount: _routes.length,
              itemBuilder: (context, index) {
                final route = _routes[index];
                return Card(
                  color: highlightColor,
                  child: ListTile(
                    leading: Icon(
                      Icons.directions_bus,
                      color: Theme.of(context).colorScheme.secondary,
                    ),
                    title: Text(
                      route.name,
                      style: const TextStyle(color: Colors.white),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'De: ${route.from}  Para: ${route.to}\nHorário: ${route.time}',
                          style: const TextStyle(color: Colors.white),
                        ),
                        if (route.stops.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              'Paradas: ${route.stops.join(', ')}',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit, color: Colors.white),
                      tooltip: 'Editar',
                      onPressed: () async {
                        final edited = await Navigator.push<BusRoute>(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddRoutePage(
                              initialRoute: route,
                              isEditing: true,
                            ),
                          ),
                        );
                        if (edited != null) {
                          _editRoute(index, edited);
                        }
                      },
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final newRoute = await Navigator.push<BusRoute>(
            context,
            MaterialPageRoute(builder: (context) => const AddRoutePage()),
          );
          if (newRoute != null) {
            _addRoute(newRoute);
          }
        },
        child: const Icon(Icons.add),
        tooltip: 'Adicionar rota',
      ),
    );
  }
}

class AddRoutePage extends StatefulWidget {
  final BusRoute? initialRoute;
  final bool isEditing;
  const AddRoutePage({super.key, this.initialRoute, this.isEditing = false});

  @override
  State<AddRoutePage> createState() => _AddRoutePageState();
}

class _AddRoutePageState extends State<AddRoutePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _fromController = TextEditingController();
  final _toController = TextEditingController();
  final _timeController = TextEditingController();
  final List<TextEditingController> _stopsControllers = [];

  @override
  void initState() {
    super.initState();
    if (widget.initialRoute != null) {
      _nameController.text = widget.initialRoute!.name;
      _fromController.text = widget.initialRoute!.from;
      _toController.text = widget.initialRoute!.to;
      _timeController.text = widget.initialRoute!.time;
      for (final stop in widget.initialRoute!.stops) {
        final controller = TextEditingController(text: stop);
        _stopsControllers.add(controller);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _fromController.dispose();
    _toController.dispose();
    _timeController.dispose();
    for (final c in _stopsControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _addStopField() {
    setState(() {
      _stopsControllers.add(TextEditingController());
    });
  }

  void _removeStopField(int index) {
    setState(() {
      _stopsControllers[index].dispose();
      _stopsControllers.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Editar Rota' : 'Nova Rota'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nome da rota'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Informe o nome' : null,
              ),
              TextFormField(
                controller: _fromController,
                decoration: const InputDecoration(labelText: 'Origem'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Informe a origem' : null,
              ),
              TextFormField(
                controller: _toController,
                decoration: const InputDecoration(labelText: 'Destino'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Informe o destino' : null,
              ),
              TextFormField(
                controller: _timeController,
                decoration: const InputDecoration(
                  labelText: 'Horário (ex: 07:00)',
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Informe o horário' : null,
                keyboardType: TextInputType.datetime,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text(
                    'Paradas:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    tooltip: 'Adicionar parada',
                    onPressed: _addStopField,
                  ),
                ],
              ),
              ..._stopsControllers.asMap().entries.map((entry) {
                final idx = entry.key;
                final controller = entry.value;
                return Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: controller,
                        decoration: InputDecoration(
                          labelText: 'Parada ${idx + 1}',
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove_circle, color: Colors.red),
                      tooltip: 'Remover parada',
                      onPressed: () => _removeStopField(idx),
                    ),
                  ],
                );
              }),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    final stops = _stopsControllers
                        .map((c) => c.text)
                        .where((s) => s.trim().isNotEmpty)
                        .toList();
                    Navigator.pop(
                      context,
                      BusRoute(
                        name: _nameController.text,
                        from: _fromController.text,
                        to: _toController.text,
                        time: _timeController.text,
                        stops: stops,
                      ),
                    );
                  }
                },
                child: Text(widget.isEditing ? 'Salvar alterações' : 'Salvar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


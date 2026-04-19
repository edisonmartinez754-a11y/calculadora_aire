import 'package:flutter/material.dart';
import '../controladores/air_quality_controller.dart';
import '../utils/cities.dart';
import '../modelos/city.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AirQualityController _controller = AirQualityController();
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _hoursController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  City? _selectedCity;
  DateTime? _selectedDateValue;
  ExposureResult? _result;
  String? _errorMessage;
  bool _isLoading = false;

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateValue ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 7)),
      locale: const Locale('es', 'CO'),
    );
    if (picked != null) {
      setState(() {
        _selectedDateValue = picked;
        _dateController.text = _formatDate(picked);
      });
    }
  }

  Future<void> _calculate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _result = null;
    });

    try {
      final result = await _controller.calculateExposureIndex(
        city: _selectedCity!,
        date: _formatDate(_selectedDateValue!),
        exposureHours: double.parse(_hoursController.text),
      );
      setState(() => _result = result);
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculadora Calidad del Aire'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Ciudad
              DropdownButtonFormField<City>(
                value: _selectedCity,
                decoration: const InputDecoration(
                  labelText: 'Ciudad',
                  border: OutlineInputBorder(),
                ),
                items: colombianCities.map((city) {
                  return DropdownMenuItem(
                    value: city,
                    child: Text(city.name),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _selectedCity = value),
                validator: (value) =>
                    value == null ? 'Selecciona una ciudad' : null,
              ),
              const SizedBox(height: 16),

              // Fecha
              TextFormField(
                controller: _dateController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'Fecha',
                  border: OutlineInputBorder(),
                ),
                onTap: () => _selectDate(context),
                validator: (value) =>
                    (value == null || value.isEmpty) ? 'Selecciona una fecha' : null,
              ),
              const SizedBox(height: 16),

              // Horas de exposición
              TextFormField(
                controller: _hoursController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Horas de Exposición',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Ingresa las horas';
                  final parsed = double.tryParse(value);
                  if (parsed == null || parsed <= 0) return 'Ingresa un valor mayor a 0';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Botón
              ElevatedButton(
                onPressed: _isLoading ? null : _calculate,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Calcular Nivel de Riesgo'),
              ),
              const SizedBox(height: 16),

              // Error
              if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Colors.red.shade300),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),

              // Resultado
              if (_result != null)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '${_result!.index.toStringAsFixed(0)} - ${_result!.riskLabel}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _hoursController.dispose();
    _dateController.dispose();
    super.dispose();
  }
}

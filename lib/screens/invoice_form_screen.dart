import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/sunat_invoice.dart';
import '../services/sunat_api_service.dart';
import '../services/invoice_store.dart';
import 'receipt_view_screen.dart';
import 'settings_screen.dart';

class InvoiceFormScreen extends StatefulWidget {
  const InvoiceFormScreen({super.key});

  @override
  State<InvoiceFormScreen> createState() => _InvoiceFormScreenState();
}

class _InvoiceFormScreenState extends State<InvoiceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _apiService = SunatApiService(
    endpoint: Uri.parse('http://10.114.78.102:8000/send_invoice.php'),
  );

  // Backend URL editable so the app can work from emulator or physical device.
  final _backendUrlController = TextEditingController(
    text: 'http://10.114.78.102:8000/send_invoice.php',
  );

  final _emisorRucController = TextEditingController(text: '20100066603');
  final _emisorRazonSocialController = TextEditingController(
    text: 'EMPRESA PRUEBA S.A.C.',
  );
  final _emisorNombreComercialController = TextEditingController(
    text: 'EMPRESA PRUEBA',
  );
  final _emisorDireccionController = TextEditingController(
    text: 'Av. Prueba 123',
  );
  final _emisorUbigeoController = TextEditingController(text: '130101');
  final _emisorDepartamentoController = TextEditingController(
    text: 'LAMBAYEQUE',
  );
  final _emisorProvinciaController = TextEditingController(text: 'CHICLAYO');
  final _emisorDistritoController = TextEditingController(text: 'CHICLAYO');
  final _emisorUsuarioController = TextEditingController(text: 'MODDATOS');
  final _emisorClaveController = TextEditingController(text: 'MODDATOS');

  final _clienteRucController = TextEditingController(text: '20600000001');
  final _clienteRazonSocialController = TextEditingController(
    text: 'CLIENTE PRUEBA S.A.',
  );
  final _clienteDireccionController = TextEditingController(
    text: 'Calle Cliente 45',
  );

  final _serieController = TextEditingController(text: 'F001');
  final _correlativoController = TextEditingController(text: '1');
  final _fechaEmisionController = TextEditingController(
    text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
  );
  final _horaController = TextEditingController(
    text: DateFormat('HH:mm:ss').format(DateTime.now()),
  );
  final _fechaVencimientoController = TextEditingController(
    text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
  );
  final _montoPendienteController = TextEditingController(text: '0.00');

  final _detalleCodigoController = TextEditingController(text: 'PRO001');
  final _detalleDescripcionController = TextEditingController(
    text: 'IMPRESORA EPSON WIFI',
  );
  final _detalleCantidadController = TextEditingController(text: '1');
  final _detallePrecioController = TextEditingController(text: '800.00');
  final _detalleValorController = TextEditingController(text: '0.00');
  final _detalleIgvController = TextEditingController(text: '122.30');
  final _detallePorcentajeIgvController = TextEditingController(text: '18');
  final _detalleUnidadController = TextEditingController(text: 'NIU');
  final _detalleTotalBolsasController = TextEditingController(text: '0.00');

  String _emisorTipodoc = '6';
  String _clienteTipodoc = '6';
  String _comprobanteTipodoc = '01';
  String _comprobanteMoneda = 'PEN';
  String _comprobanteFormaPago = 'Contado';
  String _detalleTipoPrecio = '01';
  String _detalleBolsaPlastica = 'NO';
  String _detalleTipoAfectacionIgv = '10';
  final _detalleCodigoTipoTributoController = TextEditingController(
    text: '1000',
  );
  final _detalleTipoTributoController = TextEditingController(text: 'VAT');
  final _detalleNombreTributoController = TextEditingController(text: 'IGV');

  bool _isSubmitting = false;
  String? _submitMessage;
  SunatInvoiceResponse? _response;

  String? _connectionMessage;

  @override
  void initState() {
    super.initState();
    // Set default backend URL and start automatic connection check
    const defaultUrl = 'http://10.114.78.102:8000/send_invoice.php';
    _backendUrlController.text = defaultUrl;
    _apiService.updateEndpoint(Uri.parse(defaultUrl));
    _autoCheckConnection();
  }

  Future<void> _autoCheckConnection() async {
    if (!mounted) return;
    setState(() {
      _connectionMessage = 'Conectando a ${_backendUrlController.text.trim()}';
    });
    try {
      final ok = await _apiService.ping();
      if (!mounted) return;
      setState(() {
        _connectionMessage = ok
            ? 'Conexión OK'
            : 'No se pudo conectar al backend';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _connectionMessage = 'Error: $e';
      });
    }
  }

  @override
  void dispose() {
    _emisorRucController.dispose();
    _emisorRazonSocialController.dispose();
    _emisorNombreComercialController.dispose();
    _emisorDireccionController.dispose();
    _emisorUbigeoController.dispose();
    _emisorDepartamentoController.dispose();
    _emisorProvinciaController.dispose();
    _emisorDistritoController.dispose();
    _emisorUsuarioController.dispose();
    _emisorClaveController.dispose();
    _clienteRucController.dispose();
    _clienteRazonSocialController.dispose();
    _clienteDireccionController.dispose();
    _serieController.dispose();
    _correlativoController.dispose();
    _fechaEmisionController.dispose();
    _horaController.dispose();
    _fechaVencimientoController.dispose();
    _montoPendienteController.dispose();
    _detalleCodigoController.dispose();
    _detalleDescripcionController.dispose();
    _detalleCantidadController.dispose();
    _detallePrecioController.dispose();
    _detalleValorController.dispose();
    _detalleIgvController.dispose();
    _detallePorcentajeIgvController.dispose();
    _detalleUnidadController.dispose();
    _detalleTotalBolsasController.dispose();
    _detalleCodigoTipoTributoController.dispose();
    _detalleTipoTributoController.dispose();
    _detalleNombreTributoController.dispose();
    super.dispose();
  }

  Future<void> _sendInvoice() async {
    if (!_formKey.currentState!.validate()) {
      setState(() {
        _submitMessage = 'Corrige los campos obligatorios antes de enviar.';
      });
      return;
    }

    // Confirmación modal antes de enviar
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar envío'),
        content: const Text('¿Deseas enviar la factura ahora?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Sí'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() {
      _isSubmitting = true;
      _submitMessage = null;
      _response = null;
    });

    final request = SunatInvoiceRequest(
      emisorTipodoc: _emisorTipodoc,
      emisorNrodoc: _emisorRucController.text.trim(),
      emisorRazonSocial: _emisorRazonSocialController.text.trim(),
      emisorNombreComercial: _emisorNombreComercialController.text.trim(),
      emisorDireccion: _emisorDireccionController.text.trim(),
      emisorUbigeo: _emisorUbigeoController.text.trim(),
      emisorDepartamento: _emisorDepartamentoController.text.trim(),
      emisorProvincia: _emisorProvinciaController.text.trim(),
      emisorDistrito: _emisorDistritoController.text.trim(),
      emisorPais: 'PE',
      emisorUsuarioSecundario: _emisorUsuarioController.text.trim(),
      emisorClaveUsuarioSecundario: _emisorClaveController.text.trim(),
      clienteTipodoc: _clienteTipodoc,
      clienteNrodoc: _clienteRucController.text.trim(),
      clienteRazonSocial: _clienteRazonSocialController.text.trim(),
      clienteDireccion: _clienteDireccionController.text.trim(),
      clientePais: 'PE',
      comprobanteTipodoc: _comprobanteTipodoc,
      comprobanteSerie: _serieController.text.trim(),
      comprobanteCorrelativo:
          int.tryParse(_correlativoController.text.trim()) ?? 1,
      comprobanteFechaEmision: _fechaEmisionController.text.trim(),
      comprobanteHora: _horaController.text.trim(),
      comprobanteFechaVencimiento: _fechaVencimientoController.text.trim(),
      comprobanteMoneda: _comprobanteMoneda,
      comprobanteFormaPago: _comprobanteFormaPago,
      comprobanteMontoPendiente:
          double.tryParse(
            _montoPendienteController.text.trim().replaceAll(',', '.'),
          ) ??
          0.0,
      detalle: [
        SunatInvoiceItem(
          item: '1',
          codigo: _detalleCodigoController.text.trim(),
          descripcion: _detalleDescripcionController.text.trim(),
          cantidad:
              double.tryParse(
                _detalleCantidadController.text.trim().replaceAll(',', '.'),
              ) ??
              1.0,
          precioUnitario:
              double.tryParse(
                _detallePrecioController.text.trim().replaceAll(',', '.'),
              ) ??
              0.0,
          valorUnitario:
              double.tryParse(
                _detalleValorController.text.trim().replaceAll(',', '.'),
              ) ??
              0.0,
          igv:
              double.tryParse(
                _detalleIgvController.text.trim().replaceAll(',', '.'),
              ) ??
              0.0,
          tipoPrecio: _detalleTipoPrecio,
          porcentajeIgv:
              double.tryParse(
                _detallePorcentajeIgvController.text.trim().replaceAll(
                  ',',
                  '.',
                ),
              ) ??
              18.0,
          unidad: _detalleUnidadController.text.trim(),
          bolsaPlastica: _detalleBolsaPlastica,
          totalImpuestoBolsas:
              double.tryParse(
                _detalleTotalBolsasController.text.trim().replaceAll(',', '.'),
              ) ??
              0.0,
          tipoAfectacionIgv: _detalleTipoAfectacionIgv,
          codigoTipoTributo: _detalleCodigoTipoTributoController.text.trim(),
          tipoTributo: _detalleTipoTributoController.text.trim(),
          nombreTributo: _detalleNombreTributoController.text.trim(),
        ),
      ],
    );

    try {
      final response = await _apiService.sendInvoice(request);
      if (!mounted) return;
      setState(() {
        _response = response;
        _submitMessage = response.success
            ? 'Documento enviado con éxito. Estado: ${response.estadoMensaje ?? 'Desconocido'}'
            : 'Error en SUNAT: ${response.mensajeError ?? 'Sin detalle'}';
      });

      // Guardar en historial local y navegar al recibo
      final entry = InvoiceStore().addEntry(request, response);

      if (!mounted) return;
      // Navegar al recibo
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ReceiptViewScreen(entry: entry)),
      );
    } catch (error) {
      if (!mounted) return;
      String message = error.toString();
      // Mejorar presentación para mensajes de HttpException
      if (message.contains('HttpException:')) {
        message = message.replaceFirst('HttpException: ', '');
      }
      setState(() {
        _submitMessage = 'Error conectando con el backend: $message';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  Widget _buildSectionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: const OutlineInputBorder(),
        ),
        validator: validator,
        keyboardType: keyboardType,
      ),
    );
  }

  Widget _buildDropdown<T>({
    required T value,
    required String label,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: value,
            isExpanded: true,
            items: items,
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  Widget _buildResponseCard() {
    if (_response == null && _submitMessage == null) {
      return const SizedBox.shrink();
    }

    return Card(
      color: _response?.success == true ? Colors.green[50] : Colors.red[50],
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _response?.success == true ? 'Resultado de SUNAT' : 'Error',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            if (_submitMessage != null) Text(_submitMessage!),
            if (_response != null) ...[
              const SizedBox(height: 8),
              if (_response!.estado != null)
                Text('Estado: ${_response!.estado}'),
              if (_response!.estadoMensaje != null)
                Text('Mensaje: ${_response!.estadoMensaje}'),
              if (_response!.descripcion != null &&
                  _response!.descripcion!.isNotEmpty)
                Text('Descripción: ${_response!.descripcion}'),
              if (_response!.nota != null && _response!.nota!.isNotEmpty)
                Text('Nota: ${_response!.nota}'),
              if (_response!.mensajeError != null &&
                  _response!.mensajeError!.isNotEmpty)
                Text('Error: ${_response!.mensajeError}'),
              if (_response!.xmlFile != null)
                Text('XML: ${_response!.xmlFile}'),
              if (_response!.zipFile != null)
                Text('ZIP: ${_response!.zipFile}'),
              if (_response!.cdrZipFile != null)
                Text('CDR ZIP: ${_response!.cdrZipFile}'),
              if (_response!.cdrXmlFile != null)
                Text('CDR XML: ${_response!.cdrXmlFile}'),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SUNAT Invoice Mobile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Header: logo and connection status (backend settings are in Settings tab)
              Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.deepPurple,
                        child: const Icon(
                          Icons.receipt_long,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Api SUNAT franco rojas',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              _connectionMessage ?? 'Comprobando conexión...',
                              style: TextStyle(
                                color: _connectionMessage == 'Conexión OK'
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.settings),
                        label: const Text('Ajustes'),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const SettingsScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // Datos del emisor
              _buildSectionCard(
                title: 'Datos del emisor',
                children: [
                  _buildDropdown<String>(
                    value: _emisorTipodoc,
                    label: 'Tipo de documento del emisor',
                    items: const [
                      DropdownMenuItem(value: '6', child: Text('RUC')),
                      DropdownMenuItem(value: '1', child: Text('DNI')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _emisorTipodoc = value);
                      }
                    },
                  ),
                  _buildTextField(
                    controller: _emisorRucController,
                    label: 'N° RUC',
                    validator: (value) =>
                        value?.isEmpty == true ? 'Requerido' : null,
                    keyboardType: TextInputType.number,
                  ),
                  _buildTextField(
                    controller: _emisorRazonSocialController,
                    label: 'Razón social',
                    validator: (value) =>
                        value?.isEmpty == true ? 'Requerido' : null,
                  ),
                  _buildTextField(
                    controller: _emisorNombreComercialController,
                    label: 'Nombre comercial',
                  ),
                  _buildTextField(
                    controller: _emisorDireccionController,
                    label: 'Dirección',
                  ),
                  _buildTextField(
                    controller: _emisorUbigeoController,
                    label: 'Ubigeo',
                    validator: (value) =>
                        value?.isEmpty == true ? 'Requerido' : null,
                    keyboardType: TextInputType.number,
                  ),
                  _buildTextField(
                    controller: _emisorDepartamentoController,
                    label: 'Departamento',
                  ),
                  _buildTextField(
                    controller: _emisorProvinciaController,
                    label: 'Provincia',
                  ),
                  _buildTextField(
                    controller: _emisorDistritoController,
                    label: 'Distrito',
                  ),
                  _buildTextField(
                    controller: _emisorUsuarioController,
                    label: 'Usuario secundario',
                  ),
                  _buildTextField(
                    controller: _emisorClaveController,
                    label: 'Clave usuario secundario',
                  ),
                ],
              ),
              _buildSectionCard(
                title: 'Datos del cliente',
                children: [
                  _buildDropdown<String>(
                    value: _clienteTipodoc,
                    label: 'Tipo de documento del cliente',
                    items: const [
                      DropdownMenuItem(value: '6', child: Text('RUC')),
                      DropdownMenuItem(value: '1', child: Text('DNI')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _clienteTipodoc = value);
                      }
                    },
                  ),
                  _buildTextField(
                    controller: _clienteRucController,
                    label: 'N° documento',
                    validator: (value) =>
                        value?.isEmpty == true ? 'Requerido' : null,
                    keyboardType: TextInputType.number,
                  ),
                  _buildTextField(
                    controller: _clienteRazonSocialController,
                    label: 'Razón social',
                    validator: (value) =>
                        value?.isEmpty == true ? 'Requerido' : null,
                  ),
                  _buildTextField(
                    controller: _clienteDireccionController,
                    label: 'Dirección',
                  ),
                ],
              ),
              _buildSectionCard(
                title: 'Datos del comprobante',
                children: [
                  _buildDropdown<String>(
                    value: _comprobanteTipodoc,
                    label: 'Tipo de comprobante',
                    items: const [
                      DropdownMenuItem(
                        value: '01',
                        child: Text('Factura (01)'),
                      ),
                      DropdownMenuItem(value: '03', child: Text('Boleta (03)')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _comprobanteTipodoc = value);
                      }
                    },
                  ),
                  _buildTextField(
                    controller: _serieController,
                    label: 'Serie',
                    validator: (value) =>
                        value?.isEmpty == true ? 'Requerido' : null,
                  ),
                  _buildTextField(
                    controller: _correlativoController,
                    label: 'Correlativo',
                    validator: (value) =>
                        value?.isEmpty == true ? 'Requerido' : null,
                    keyboardType: TextInputType.number,
                  ),
                  _buildTextField(
                    controller: _fechaEmisionController,
                    label: 'Fecha emisión',
                    keyboardType: TextInputType.datetime,
                  ),
                  _buildTextField(
                    controller: _horaController,
                    label: 'Hora emisión',
                    keyboardType: TextInputType.datetime,
                  ),
                  _buildTextField(
                    controller: _fechaVencimientoController,
                    label: 'Fecha vencimiento',
                    keyboardType: TextInputType.datetime,
                  ),
                  _buildDropdown<String>(
                    value: _comprobanteMoneda,
                    label: 'Moneda',
                    items: const [
                      DropdownMenuItem(value: 'PEN', child: Text('PEN')),
                      DropdownMenuItem(value: 'USD', child: Text('USD')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _comprobanteMoneda = value);
                      }
                    },
                  ),
                  _buildDropdown<String>(
                    value: _comprobanteFormaPago,
                    label: 'Forma de pago',
                    items: const [
                      DropdownMenuItem(
                        value: 'Contado',
                        child: Text('Contado'),
                      ),
                      DropdownMenuItem(
                        value: 'Credito',
                        child: Text('Crédito'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _comprobanteFormaPago = value);
                      }
                    },
                  ),
                  if (_comprobanteFormaPago == 'Credito')
                    _buildTextField(
                      controller: _montoPendienteController,
                      label: 'Monto pendiente',
                      keyboardType: TextInputType.number,
                    ),
                ],
              ),
              _buildSectionCard(
                title: 'Detalle del ítem',
                children: [
                  _buildTextField(
                    controller: _detalleCodigoController,
                    label: 'Código',
                  ),
                  _buildTextField(
                    controller: _detalleDescripcionController,
                    label: 'Descripción',
                  ),
                  _buildTextField(
                    controller: _detalleCantidadController,
                    label: 'Cantidad',
                    keyboardType: TextInputType.number,
                  ),
                  _buildTextField(
                    controller: _detallePrecioController,
                    label: 'Precio unitario',
                    keyboardType: TextInputType.number,
                  ),
                  _buildTextField(
                    controller: _detalleValorController,
                    label: 'Valor unitario',
                    keyboardType: TextInputType.number,
                  ),
                  _buildTextField(
                    controller: _detalleIgvController,
                    label: 'IGV',
                    keyboardType: TextInputType.number,
                  ),
                  _buildDropdown<String>(
                    value: _detalleTipoPrecio,
                    label: 'Tipo de precio',
                    items: const [
                      DropdownMenuItem(
                        value: '01',
                        child: Text('Precio incluyendo IGV'),
                      ),
                      DropdownMenuItem(
                        value: '02',
                        child: Text('Precio sin IGV'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _detalleTipoPrecio = value);
                      }
                    },
                  ),
                  _buildTextField(
                    controller: _detallePorcentajeIgvController,
                    label: 'Porcentaje IGV',
                    keyboardType: TextInputType.number,
                  ),
                  _buildTextField(
                    controller: _detalleUnidadController,
                    label: 'Unidad',
                  ),
                  _buildDropdown<String>(
                    value: _detalleBolsaPlastica,
                    label: 'Bolsa plástica',
                    items: const [
                      DropdownMenuItem(value: 'NO', child: Text('NO')),
                      DropdownMenuItem(value: 'SI', child: Text('SI')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _detalleBolsaPlastica = value);
                      }
                    },
                  ),
                  _buildTextField(
                    controller: _detalleTotalBolsasController,
                    label: 'Total impuesto bolsas',
                    keyboardType: TextInputType.number,
                  ),
                  _buildDropdown<String>(
                    value: _detalleTipoAfectacionIgv,
                    label: 'Tipo afectación IGV',
                    items: const [
                      DropdownMenuItem(
                        value: '10',
                        child: Text('10 - Gravada'),
                      ),
                      DropdownMenuItem(
                        value: '20',
                        child: Text('20 - Exonerada'),
                      ),
                      DropdownMenuItem(
                        value: '30',
                        child: Text('30 - Inafecta'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _detalleTipoAfectacionIgv = value);
                      }
                    },
                  ),
                  _buildTextField(
                    controller: _detalleCodigoTipoTributoController,
                    label: 'Código del tributo',
                    keyboardType: TextInputType.text,
                  ),
                  _buildTextField(
                    controller: _detalleTipoTributoController,
                    label: 'Tipo de tributo',
                    keyboardType: TextInputType.text,
                  ),
                  _buildTextField(
                    controller: _detalleNombreTributoController,
                    label: 'Nombre del tributo',
                    keyboardType: TextInputType.text,
                  ),
                ],
              ),
              _buildResponseCard(),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send),
                  label: Text(_isSubmitting ? 'Enviando...' : 'Enviar a SUNAT'),
                  onPressed: _isSubmitting ? null : _sendInvoice,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Backend / API: ${_apiService.endpoint}',
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

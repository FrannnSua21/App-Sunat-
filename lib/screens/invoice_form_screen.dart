import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/sunat_invoice.dart';
import '../services/sunat_api_service.dart';
import '../services/invoice_store.dart';
import 'app_theme.dart';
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
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        title: const Text('Confirmar envío'),
        content: const Text('¿Deseas enviar la factura ahora?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(
              'No',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Sí',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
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

  // ------------------------------------------------------------------
  // Widgets de presentación (rediseñados)
  // ------------------------------------------------------------------

  int _cardIndex = 0;

  Widget _buildSectionCard({
    required String title,
    IconData icon = Icons.article_rounded,
    required List<Widget> children,
  }) {
    final idx = _cardIndex++;
    return AppCard(
      animationIndex: idx,
      margin: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSectionTitle(title: title, icon: icon),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    IconData? icon,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        decoration: appInputDecoration(label: label, hint: hint, icon: icon),
        validator: validator,
        keyboardType: keyboardType,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 14.5),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required T value,
    required String label,
    IconData? icon,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<T>(
        value: value,
        isExpanded: true,
        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppColors.primary,
        ),
        decoration: appInputDecoration(label: label, icon: icon),
        items: items,
        onChanged: onChanged,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 14.5),
      ),
    );
  }

  Widget _buildResponseCard() {
    if (_response == null && _submitMessage == null) {
      return const SizedBox.shrink();
    }

    final bool? success = _response?.success;
    final Color accent = success == true
        ? AppColors.success
        : (success == false ? AppColors.error : AppColors.textMuted);
    final Color bg = success == true ? AppColors.successBg : AppColors.errorBg;

    return AppFadeIn(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: accent.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  success == true
                      ? Icons.check_circle_rounded
                      : Icons.error_rounded,
                  color: accent,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  success == true ? 'Resultado de SUNAT' : 'Error',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (_submitMessage != null)
              Text(
                _submitMessage!,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13.5,
                ),
              ),
            if (_response != null) ...[
              const SizedBox(height: 8),
              if (_response!.estado != null)
                Text(
                  'Estado: ${_response!.estado}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              if (_response!.estadoMensaje != null)
                Text(
                  'Mensaje: ${_response!.estadoMensaje}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              if (_response!.descripcion != null &&
                  _response!.descripcion!.isNotEmpty)
                Text(
                  'Descripción: ${_response!.descripcion}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              if (_response!.nota != null && _response!.nota!.isNotEmpty)
                Text(
                  'Nota: ${_response!.nota}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              if (_response!.mensajeError != null &&
                  _response!.mensajeError!.isNotEmpty)
                Text(
                  'Error: ${_response!.mensajeError}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              if (_response!.xmlFile != null)
                Text(
                  'XML: ${_response!.xmlFile}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              if (_response!.zipFile != null)
                Text(
                  'ZIP: ${_response!.zipFile}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              if (_response!.cdrZipFile != null)
                Text(
                  'CDR ZIP: ${_response!.cdrZipFile}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              if (_response!.cdrXmlFile != null)
                Text(
                  'CDR XML: ${_response!.cdrXmlFile}',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _cardIndex = 0; // reinicia el contador de animaciones en cada build
    final connOk = _connectionMessage == 'Conexión OK';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppGradientHeader(
              title: 'Nueva factura',
              subtitle: 'Api SUNAT franco rojas',
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.settings_rounded, color: Colors.white),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    );
                  },
                ),
              ],
              height: 128,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Estado de conexión
                      AppFadeIn(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            boxShadow: AppShadows.soft,
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: connOk
                                      ? AppColors.success
                                      : AppColors.warning,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          (connOk
                                                  ? AppColors.success
                                                  : AppColors.warning)
                                              .withValues(alpha: 0.5),
                                      blurRadius: 6,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _connectionMessage ??
                                      'Comprobando conexión...',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: connOk
                                        ? AppColors.success
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Datos del emisor
                      _buildSectionCard(
                        title: 'Datos del emisor',
                        icon: Icons.apartment_rounded,
                        children: [
                          _buildDropdown<String>(
                            value: _emisorTipodoc,
                            label: 'Tipo de documento del emisor',
                            icon: Icons.badge_rounded,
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
                            icon: Icons.numbers_rounded,
                            validator: (value) =>
                                value?.isEmpty == true ? 'Requerido' : null,
                            keyboardType: TextInputType.number,
                          ),
                          _buildTextField(
                            controller: _emisorRazonSocialController,
                            label: 'Razón social',
                            icon: Icons.business_rounded,
                            validator: (value) =>
                                value?.isEmpty == true ? 'Requerido' : null,
                          ),
                          _buildTextField(
                            controller: _emisorNombreComercialController,
                            label: 'Nombre comercial',
                            icon: Icons.storefront_rounded,
                          ),
                          _buildTextField(
                            controller: _emisorDireccionController,
                            label: 'Dirección',
                            icon: Icons.location_on_rounded,
                          ),
                          _buildTextField(
                            controller: _emisorUbigeoController,
                            label: 'Ubigeo',
                            icon: Icons.map_rounded,
                            validator: (value) =>
                                value?.isEmpty == true ? 'Requerido' : null,
                            keyboardType: TextInputType.number,
                          ),
                          _buildTextField(
                            controller: _emisorDepartamentoController,
                            label: 'Departamento',
                            icon: Icons.terrain_rounded,
                          ),
                          _buildTextField(
                            controller: _emisorProvinciaController,
                            label: 'Provincia',
                            icon: Icons.location_city_rounded,
                          ),
                          _buildTextField(
                            controller: _emisorDistritoController,
                            label: 'Distrito',
                            icon: Icons.home_work_rounded,
                          ),
                          _buildTextField(
                            controller: _emisorUsuarioController,
                            label: 'Usuario secundario',
                            icon: Icons.person_rounded,
                          ),
                          _buildTextField(
                            controller: _emisorClaveController,
                            label: 'Clave usuario secundario',
                            icon: Icons.lock_rounded,
                          ),
                        ],
                      ),
                      _buildSectionCard(
                        title: 'Datos del cliente',
                        icon: Icons.person_pin_rounded,
                        children: [
                          _buildDropdown<String>(
                            value: _clienteTipodoc,
                            label: 'Tipo de documento del cliente',
                            icon: Icons.badge_rounded,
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
                            icon: Icons.numbers_rounded,
                            validator: (value) =>
                                value?.isEmpty == true ? 'Requerido' : null,
                            keyboardType: TextInputType.number,
                          ),
                          _buildTextField(
                            controller: _clienteRazonSocialController,
                            label: 'Razón social',
                            icon: Icons.business_rounded,
                            validator: (value) =>
                                value?.isEmpty == true ? 'Requerido' : null,
                          ),
                          _buildTextField(
                            controller: _clienteDireccionController,
                            label: 'Dirección',
                            icon: Icons.location_on_rounded,
                          ),
                        ],
                      ),
                      _buildSectionCard(
                        title: 'Datos del comprobante',
                        icon: Icons.description_rounded,
                        children: [
                          _buildDropdown<String>(
                            value: _comprobanteTipodoc,
                            label: 'Tipo de comprobante',
                            icon: Icons.article_rounded,
                            items: const [
                              DropdownMenuItem(
                                value: '01',
                                child: Text('Factura (01)'),
                              ),
                              DropdownMenuItem(
                                value: '03',
                                child: Text('Boleta (03)'),
                              ),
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
                            icon: Icons.tag_rounded,
                            validator: (value) =>
                                value?.isEmpty == true ? 'Requerido' : null,
                          ),
                          _buildTextField(
                            controller: _correlativoController,
                            label: 'Correlativo',
                            icon: Icons.pin_rounded,
                            validator: (value) =>
                                value?.isEmpty == true ? 'Requerido' : null,
                            keyboardType: TextInputType.number,
                          ),
                          _buildTextField(
                            controller: _fechaEmisionController,
                            label: 'Fecha emisión',
                            icon: Icons.calendar_today_rounded,
                            keyboardType: TextInputType.datetime,
                          ),
                          _buildTextField(
                            controller: _horaController,
                            label: 'Hora emisión',
                            icon: Icons.access_time_rounded,
                            keyboardType: TextInputType.datetime,
                          ),
                          _buildTextField(
                            controller: _fechaVencimientoController,
                            label: 'Fecha vencimiento',
                            icon: Icons.event_busy_rounded,
                            keyboardType: TextInputType.datetime,
                          ),
                          _buildDropdown<String>(
                            value: _comprobanteMoneda,
                            label: 'Moneda',
                            icon: Icons.attach_money_rounded,
                            items: const [
                              DropdownMenuItem(
                                value: 'PEN',
                                child: Text('PEN'),
                              ),
                              DropdownMenuItem(
                                value: 'USD',
                                child: Text('USD'),
                              ),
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
                            icon: Icons.payments_rounded,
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
                              icon: Icons.hourglass_bottom_rounded,
                              keyboardType: TextInputType.number,
                            ),
                        ],
                      ),
                      _buildSectionCard(
                        title: 'Detalle del ítem',
                        icon: Icons.inventory_2_rounded,
                        children: [
                          _buildTextField(
                            controller: _detalleCodigoController,
                            label: 'Código',
                            icon: Icons.qr_code_rounded,
                          ),
                          _buildTextField(
                            controller: _detalleDescripcionController,
                            label: 'Descripción',
                            icon: Icons.short_text_rounded,
                          ),
                          _buildTextField(
                            controller: _detalleCantidadController,
                            label: 'Cantidad',
                            icon: Icons.format_list_numbered_rounded,
                            keyboardType: TextInputType.number,
                          ),
                          _buildTextField(
                            controller: _detallePrecioController,
                            label: 'Precio unitario',
                            icon: Icons.sell_rounded,
                            keyboardType: TextInputType.number,
                          ),
                          _buildTextField(
                            controller: _detalleValorController,
                            label: 'Valor unitario',
                            icon: Icons.price_change_rounded,
                            keyboardType: TextInputType.number,
                          ),
                          _buildTextField(
                            controller: _detalleIgvController,
                            label: 'IGV',
                            icon: Icons.percent_rounded,
                            keyboardType: TextInputType.number,
                          ),
                          _buildDropdown<String>(
                            value: _detalleTipoPrecio,
                            label: 'Tipo de precio',
                            icon: Icons.local_offer_rounded,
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
                            icon: Icons.percent_rounded,
                            keyboardType: TextInputType.number,
                          ),
                          _buildTextField(
                            controller: _detalleUnidadController,
                            label: 'Unidad',
                            icon: Icons.straighten_rounded,
                          ),
                          _buildDropdown<String>(
                            value: _detalleBolsaPlastica,
                            label: 'Bolsa plástica',
                            icon: Icons.shopping_bag_rounded,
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
                            icon: Icons.shopping_bag_outlined,
                            keyboardType: TextInputType.number,
                          ),
                          _buildDropdown<String>(
                            value: _detalleTipoAfectacionIgv,
                            label: 'Tipo afectación IGV',
                            icon: Icons.rule_rounded,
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
                                setState(
                                  () => _detalleTipoAfectacionIgv = value,
                                );
                              }
                            },
                          ),
                          _buildTextField(
                            controller: _detalleCodigoTipoTributoController,
                            label: 'Código del tributo',
                            icon: Icons.confirmation_number_rounded,
                            keyboardType: TextInputType.text,
                          ),
                          _buildTextField(
                            controller: _detalleTipoTributoController,
                            label: 'Tipo de tributo',
                            icon: Icons.category_rounded,
                            keyboardType: TextInputType.text,
                          ),
                          _buildTextField(
                            controller: _detalleNombreTributoController,
                            label: 'Nombre del tributo',
                            icon: Icons.label_rounded,
                            keyboardType: TextInputType.text,
                          ),
                        ],
                      ),
                      _buildResponseCard(),
                      const SizedBox(height: 8),
                      AppGradientButton(
                        label: _isSubmitting ? 'Enviando...' : 'Enviar a SUNAT',
                        icon: Icons.send_rounded,
                        gradient: AppGradients.accent,
                        shadow: AppShadows.accentButton,
                        loading: _isSubmitting,
                        onPressed: _isSubmitting ? null : _sendInvoice,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Backend / API: ${_apiService.endpoint}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

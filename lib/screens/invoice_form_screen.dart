import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/sunat_invoice.dart';
import '../services/sunat_api_service.dart';
import '../services/invoice_store.dart';
import 'app_theme.dart';
import 'receipt_view_screen.dart';

enum _Template { invoice, receipt, empty }

class InvoiceFormScreen extends StatefulWidget {
  const InvoiceFormScreen({super.key});

  @override
  State<InvoiceFormScreen> createState() => _InvoiceFormScreenState();
}

class _InvoiceFormScreenState extends State<InvoiceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emisorRucController = TextEditingController();
  final _emisorRazonSocialController = TextEditingController();
  final _emisorNombreComercialController = TextEditingController();
  final _emisorDireccionController = TextEditingController();
  final _emisorUbigeoController = TextEditingController();
  final _emisorDepartamentoController = TextEditingController();
  final _emisorProvinciaController = TextEditingController();
  final _emisorDistritoController = TextEditingController();
  final _emisorUsuarioController = TextEditingController();
  final _emisorClaveController = TextEditingController();

  final _clienteRucController = TextEditingController();
  final _clienteRazonSocialController = TextEditingController();
  final _clienteDireccionController = TextEditingController();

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

  final _detalleCodigoController = TextEditingController();
  final _detalleDescripcionController = TextEditingController();
  final _detalleCantidadController = TextEditingController(text: '1');
  final _detallePrecioController = TextEditingController();
  final _detalleValorController = TextEditingController(text: '0.00');
  final _detalleIgvController = TextEditingController();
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

  int step = 0;
  final scroll = ScrollController();
  String? error;
  late final Map<TextEditingController, String> initial;
  bool edited = false;
  String? exampleInfo;
  int revision = 0;

  @override
  void initState() {
    super.initState();
    initial = {
      for (final c in [
        _emisorRucController,
        _emisorRazonSocialController,
        _emisorNombreComercialController,
        _emisorDireccionController,
        _emisorUbigeoController,
        _emisorDepartamentoController,
        _emisorProvinciaController,
        _emisorDistritoController,
        _emisorUsuarioController,
        _emisorClaveController,
        _clienteRucController,
        _clienteRazonSocialController,
        _clienteDireccionController,
        _serieController,
        _correlativoController,
        _fechaEmisionController,
        _horaController,
        _fechaVencimientoController,
        _montoPendienteController,
        _detalleCodigoController,
        _detalleDescripcionController,
        _detalleCantidadController,
        _detallePrecioController,
        _detalleValorController,
        _detalleIgvController,
        _detallePorcentajeIgvController,
        _detalleUnidadController,
        _detalleTotalBolsasController,
        _detalleCodigoTipoTributoController,
        _detalleTipoTributoController,
        _detalleNombreTributoController,
      ])
        c: c.text,
    };
  }

  Future<void> applyTemplate(_Template choice) async {
    FocusScope.of(context).unfocus();
    final clear = choice == _Template.empty;
    if (edited) {
      final accepted = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(
            clear ? '¿Limpiar el formulario?' : '¿Reemplazar el borrador?',
          ),
          content: const Text(
            'Se perderán los cambios de los cuatro pasos. El historial se conservará.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(clear ? 'Limpiar' : 'Reemplazar'),
            ),
          ],
        ),
      );
      if (!mounted || accepted != true) return;
    }
    final receipt = choice == _Template.receipt;
    final now = DateTime.now();
    final date = DateFormat('yyyy-MM-dd').format(now);
    final values = {
      ...initial,
      _fechaEmisionController: date,
      _fechaVencimientoController: date,
      _horaController: DateFormat('HH:mm:ss').format(now),
      if (!clear) ...{
        _emisorRucController: '20100066603',
        _emisorRazonSocialController: 'Comercial Horizonte S.A.C.',
        _emisorNombreComercialController: 'Horizonte',
        _emisorDireccionController: 'Av. Los Álamos 123',
        _emisorUbigeoController: '140101',
        _emisorDepartamentoController: 'Lambayeque',
        _emisorProvinciaController: 'Chiclayo',
        _emisorDistritoController: 'Chiclayo',
        _emisorUsuarioController: 'MODDATOS',
        _emisorClaveController: 'MODDATOS',
        _clienteRucController: receipt ? '00000000' : '20600000001',
        _clienteRazonSocialController: receipt
            ? 'Consumidor final'
            : 'Distribuidora del Norte S.A.C.',
        _clienteDireccionController: 'Calle Las Flores 45',
        _serieController: receipt ? 'B001' : 'F001',
        _detalleCodigoController: receipt ? 'ACC001' : 'PRO001',
        _detalleDescripcionController: receipt
            ? 'Mouse inalámbrico'
            : 'Impresora Epson Wi-Fi',
        _detallePrecioController: receipt ? '59.00' : '800.00',
        _detalleValorController: receipt ? '50.00' : '677.97',
        _detalleIgvController: receipt ? '9.00' : '122.03',
      },
    };
    setState(() {
      for (final entry in values.entries) {
        entry.key.text = entry.value;
      }
      _emisorTipodoc = '6';
      _clienteTipodoc = receipt ? '1' : '6';
      _comprobanteTipodoc = receipt ? '03' : '01';
      _comprobanteFormaPago = 'Contado';
      _comprobanteMoneda = 'PEN';
      _detalleTipoPrecio = '01';
      _detalleBolsaPlastica = 'NO';
      _detalleTipoAfectacionIgv = '10';
      revision++;
      edited = false;
      exampleInfo = clear
          ? null
          : receipt
          ? 'Boleta de ejemplo'
          : 'Factura de ejemplo';
      step = 0;
      error = null;
    });
    scroll.jumpTo(0);
  }

  @override
  void dispose() {
    for (final c in initial.keys) {
      c.dispose();
    }
    scroll.dispose();
    super.dispose();
  }

  void move(int next) {
    FocusScope.of(context).unfocus();
    scroll.jumpTo(0);
    setState(() {
      step = next;
      exampleInfo = null;
      error = null;
    });
  }

  void advance() {
    final errors = _formKey.currentState!.validateGranularly();
    if (errors.isNotEmpty) {
      Scrollable.ensureVisible(
        errors.first.context,
        alignment: .3,
        duration: const Duration(milliseconds: 250),
      );
      setState(() => error = 'Revisa los campos marcados para continuar.');
      return;
    }
    if (step < 3) {
      move(step + 1);
    } else {
      _sendInvoice();
    }
  }

  Future<void> _sendInvoice() async {
    final endpoint = InvoiceStore().endpoint;
    final total =
        double.parse(
          _detalleCantidadController.text.trim().replaceAll(',', '.'),
        ) *
        double.parse(_detallePrecioController.text.trim().replaceAll(',', '.'));
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: const Text('Confirmar envío'),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_serieController.text}-${_correlativoController.text}',
              style: UI.heading,
            ),
            Text(_clienteRazonSocialController.text),
            Text(_detalleDescripcionController.text),
            UI.gap,
            Text(
              '$_comprobanteMoneda ${total.toStringAsFixed(2)}',
              style: UI.heading,
            ),
            UI.gap,
            Text(endpoint, style: UI.caption),
            if (endpoint.startsWith('http:')) ...[
              UI.small,
              const Text(
                'Conexión HTTP sin cifrar. Evita enviar datos sensibles.',
                style: UI.caption,
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Enviar'),
          ),
        ],
      ),
    );
    if (!mounted || confirm != true) return;
    setState(() {
      _isSubmitting = true;
      error = null;
    });
    scroll.jumpTo(0);
    try {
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
        comprobanteMontoPendiente: _comprobanteFormaPago == 'Contado'
            ? 0.0
            : double.tryParse(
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
                  _detalleTotalBolsasController.text.trim().replaceAll(
                    ',',
                    '.',
                  ),
                ) ??
                0.0,
            tipoAfectacionIgv: _detalleTipoAfectacionIgv,
            codigoTipoTributo: _detalleCodigoTipoTributoController.text.trim(),
            tipoTributo: _detalleTipoTributoController.text.trim(),
            nombreTributo: _detalleNombreTributoController.text.trim(),
          ),
        ],
      );

      final response = await SunatApiService(
        endpoint: Uri.parse(endpoint),
      ).sendInvoice(request);
      final entry = SentInvoiceEntry(
        request: request,
        response: response,
        timestamp: DateTime.now(),
      );
      bool saveFailed = false;
      try {
        await InvoiceStore().addEntry(entry);
      } catch (_) {
        saveFailed = true;
      }
      if (!mounted) return;
      if (!entry.failed) {
        _correlativoController.text = (request.comprobanteCorrelativo + 1)
            .toString();
        initial[_correlativoController] = _correlativoController.text;
        move(0);
      }
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              ReceiptViewScreen(entry: entry, saveFailed: saveFailed),
        ),
      );
    } catch (e) {
      if (mounted) {
        setState(
          () => error = e is HttpException
              ? e.message
              : 'No se pudo confirmar el envío. Comprueba el estado antes de volver a intentarlo.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) => Panel([
    Icon(icon, color: UI.primary, size: 30),
    UI.small,
    Text(title, style: UI.heading),
    UI.gap,
    ...children,
  ]);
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
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon),
        ),
        obscureText: controller == _emisorClaveController,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: (raw) {
          final v = raw?.trim() ?? '';
          if (validator?.call(v) != null ||
              v.isEmpty &&
                  [
                    _emisorClaveController,
                    _emisorUsuarioController,
                    _detalleDescripcionController,
                    _detalleCodigoController,
                    _detalleUnidadController,
                  ].contains(controller)) {
            return 'Campo obligatorio';
          }
          if (controller == _emisorRucController ||
              controller == _clienteRucController) {
            final isRuc =
                (controller == _emisorRucController
                    ? _emisorTipodoc
                    : _clienteTipodoc) ==
                '6';
            final length = isRuc ? 11 : 8;
            if (v.length != length || !RegExp(r'^\d+$').hasMatch(v)) {
              return 'Ingresa $length dígitos';
            }
          } else if (controller == _emisorUbigeoController) {
            if (!RegExp(r'^\d{6}$').hasMatch(v)) return 'Ingresa 6 dígitos';
          } else if (controller == _correlativoController) {
            if ((int.tryParse(v, radix: 10) ?? 0) < 1) {
              return 'Usa un entero mayor que cero';
            }
          } else if (keyboardType == TextInputType.number) {
            final n = double.tryParse(v.replaceAll(',', '.'));
            if (n == null || !n.isFinite || n < 0) {
              return 'Ingresa un número no negativo';
            }
            if (controller == _detalleCantidadController && n == 0) {
              return 'La cantidad debe ser mayor que cero';
            }
          } else if (keyboardType == TextInputType.datetime) {
            final pattern = controller == _horaController
                ? 'HH:mm:ss'
                : 'yyyy-MM-dd';
            DateTime date;
            try {
              date = DateFormat(pattern).parseStrict(v);
            } on FormatException {
              return 'Usa el formato $pattern';
            }
            if (DateFormat(pattern).format(date) != v) {
              return 'Usa el formato $pattern';
            }
            if (controller == _fechaVencimientoController &&
                v.compareTo(_fechaEmisionController.text.trim()) < 0) {
              return 'Debe ser igual o posterior a la emisión';
            }
          }
          return null;
        },
        keyboardType: keyboardType == TextInputType.number
            ? const TextInputType.numberWithOptions(decimal: true)
            : keyboardType,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: UI.ink, fontSize: 14.5),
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
        initialValue: value,
        isExpanded: true,
        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: UI.primary),
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
        items: items,
        onChanged: onChanged,
        style: Theme.of(
          context,
        ).textTheme.bodyMedium?.copyWith(color: UI.ink, fontSize: 14.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sections = [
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
            label: _emisorTipodoc == '6' ? 'N° RUC' : 'N° DNI',
            icon: Icons.numbers_rounded,
            validator: (value) => value?.isEmpty == true ? 'Requerido' : null,
            keyboardType: TextInputType.number,
          ),
          _buildTextField(
            controller: _emisorRazonSocialController,
            label: 'Razón social',
            icon: Icons.business_rounded,
            validator: (value) => value?.isEmpty == true ? 'Requerido' : null,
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
            validator: (value) => value?.isEmpty == true ? 'Requerido' : null,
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
            validator: (value) => value?.isEmpty == true ? 'Requerido' : null,
            keyboardType: TextInputType.number,
          ),
          _buildTextField(
            controller: _clienteRazonSocialController,
            label: 'Razón social',
            icon: Icons.business_rounded,
            validator: (value) => value?.isEmpty == true ? 'Requerido' : null,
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
              DropdownMenuItem(value: '01', child: Text('Factura (01)')),
              DropdownMenuItem(value: '03', child: Text('Boleta (03)')),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  _comprobanteTipodoc = value;
                  if (['F001', 'B001'].contains(_serieController.text)) {
                    _serieController.text = value == '03' ? 'B001' : 'F001';
                  }
                });
              }
            },
          ),
          _buildTextField(
            controller: _serieController,
            label: 'Serie',
            icon: Icons.tag_rounded,
            validator: (value) => value?.isEmpty == true ? 'Requerido' : null,
          ),
          _buildTextField(
            controller: _correlativoController,
            label: 'Correlativo',
            icon: Icons.pin_rounded,
            validator: (value) => value?.isEmpty == true ? 'Requerido' : null,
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
            icon: Icons.payments_rounded,
            items: const [
              DropdownMenuItem(value: 'Contado', child: Text('Contado')),
              DropdownMenuItem(value: 'Credito', child: Text('Crédito')),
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
              DropdownMenuItem(value: '02', child: Text('Precio sin IGV')),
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
              DropdownMenuItem(value: '10', child: Text('10 - Gravada')),
              DropdownMenuItem(value: '20', child: Text('20 - Exonerada')),
              DropdownMenuItem(value: '30', child: Text('30 - Inafecta')),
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
    ];
    return Column(
      children: [
        Expanded(
          child: PageBody(controller: scroll, [
            Text('NUEVO COMPROBANTE  /  ${step + 1} DE 4', style: UI.eyebrow),
            UI.gap,
            Row(
              children: [
                for (int i = 0; i < 4; i++)
                  Expanded(
                    child: Container(
                      height: 5,
                      margin: const EdgeInsets.only(right: 4),
                      decoration: BoxDecoration(
                        color: i <= step ? UI.primary : UI.line,
                        borderRadius: UI.radius,
                      ),
                    ),
                  ),
              ],
            ),
            UI.gap,
            if (!_isSubmitting) ...[
              Row(
                children: [
                  Expanded(
                    child: MenuAnchor(
                      menuChildren: [
                        MenuItemButton(
                          leadingIcon: const Icon(Icons.description_outlined),
                          onPressed: () => applyTemplate(_Template.invoice),
                          child: const Text('Factura'),
                        ),
                        MenuItemButton(
                          leadingIcon: const Icon(Icons.receipt_outlined),
                          onPressed: () => applyTemplate(_Template.receipt),
                          child: const Text('Boleta'),
                        ),
                      ],
                      builder: (context, menu, child) => OutlinedButton.icon(
                        onPressed: () =>
                            menu.isOpen ? menu.close() : menu.open(),
                        icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                        label: const Text('Ingresar ejemplo'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Limpiar formulario',
                    icon: const Icon(Icons.cleaning_services_outlined),
                    onPressed: () => applyTemplate(_Template.empty),
                  ),
                ],
              ),
              UI.gap,
            ],
            if (exampleInfo != null && !_isSubmitting) ...[
              Semantics(
                liveRegion: true,
                child: Text(exampleInfo!, style: UI.caption),
              ),
              UI.small,
            ],
            if (error != null) ...[Notice(error!), UI.gap],
            if (_isSubmitting) ...[
              const Text('Esperando respuesta del servidor…'),
              UI.gap,
              const Skeleton(),
            ] else
              Form(
                key: _formKey,
                onChanged: () => edited = true,
                child: KeyedSubtree(
                  key: ValueKey((step, revision)),
                  child: sections[step],
                ),
              ),
          ]),
        ),
        if (!_isSubmitting)
          Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 780),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              child: Row(
                children: [
                  if (step > 0) ...[
                    IconButton(
                      tooltip: 'Paso anterior',
                      onPressed: () => move(step - 1),
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: advance,
                      icon: Icon(
                        step == 3 ? Icons.send_outlined : Icons.arrow_forward,
                      ),
                      label: Text(step == 3 ? 'Revisar envío' : 'Continuar'),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

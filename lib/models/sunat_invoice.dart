class SunatInvoiceItem {
  String item;
  String codigo;
  String descripcion;
  double cantidad;
  double precioUnitario;
  double valorUnitario;
  double igv;
  String tipoPrecio;
  double porcentajeIgv;
  String unidad;
  String bolsaPlastica;
  double totalImpuestoBolsas;
  String tipoAfectacionIgv;
  String codigoTipoTributo;
  String tipoTributo;
  String nombreTributo;

  SunatInvoiceItem({
    required this.item,
    required this.codigo,
    required this.descripcion,
    required this.cantidad,
    required this.precioUnitario,
    required this.valorUnitario,
    required this.igv,
    required this.tipoPrecio,
    required this.porcentajeIgv,
    required this.unidad,
    required this.bolsaPlastica,
    required this.totalImpuestoBolsas,
    required this.tipoAfectacionIgv,
    required this.codigoTipoTributo,
    required this.tipoTributo,
    required this.nombreTributo,
  });

  Map<String, dynamic> toJson() {
    return {
      'item': item,
      'codigo': codigo,
      'descripcion': descripcion,
      'cantidad': cantidad,
      'precio_unitario': precioUnitario,
      'valor_unitario': valorUnitario,
      'igv': igv,
      'tipo_precio': tipoPrecio,
      'porcentaje_igv': porcentajeIgv,
      'unidad': unidad,
      'bolsa_plastica': bolsaPlastica,
      'total_impuesto_bolsas': totalImpuestoBolsas,
      'tipo_afectacion_igv': tipoAfectacionIgv,
      'codigo_tipo_tributo': codigoTipoTributo,
      'tipo_tributo': tipoTributo,
      'nombre_tributo': nombreTributo,
    };
  }

  factory SunatInvoiceItem.fromJson(Map<String, dynamic> json) {
    return SunatInvoiceItem(
      item: json['item']?.toString() ?? '',
      codigo: json['codigo']?.toString() ?? '',
      descripcion: json['descripcion']?.toString() ?? '',
      cantidad: (json['cantidad'] is num)
          ? (json['cantidad'] as num).toDouble()
          : double.tryParse(json['cantidad']?.toString() ?? '') ?? 0.0,
      precioUnitario: (json['precio_unitario'] is num)
          ? (json['precio_unitario'] as num).toDouble()
          : double.tryParse(json['precio_unitario']?.toString() ?? '') ?? 0.0,
      valorUnitario: (json['valor_unitario'] is num)
          ? (json['valor_unitario'] as num).toDouble()
          : double.tryParse(json['valor_unitario']?.toString() ?? '') ?? 0.0,
      igv: (json['igv'] is num)
          ? (json['igv'] as num).toDouble()
          : double.tryParse(json['igv']?.toString() ?? '') ?? 0.0,
      tipoPrecio: json['tipo_precio']?.toString() ?? '',
      porcentajeIgv: (json['porcentaje_igv'] is num)
          ? (json['porcentaje_igv'] as num).toDouble()
          : double.tryParse(json['porcentaje_igv']?.toString() ?? '') ?? 0.0,
      unidad: json['unidad']?.toString() ?? '',
      bolsaPlastica: json['bolsa_plastica']?.toString() ?? '',
      totalImpuestoBolsas: (json['total_impuesto_bolsas'] is num)
          ? (json['total_impuesto_bolsas'] as num).toDouble()
          : double.tryParse(json['total_impuesto_bolsas']?.toString() ?? '') ?? 0.0,
      tipoAfectacionIgv: json['tipo_afectacion_igv']?.toString() ?? '',
      codigoTipoTributo: json['codigo_tipo_tributo']?.toString() ?? '',
      tipoTributo: json['tipo_tributo']?.toString() ?? '',
      nombreTributo: json['nombre_tributo']?.toString() ?? '',
    );
  }
}

class SunatInvoiceRequest {
  String emisorTipodoc;
  String emisorNrodoc;
  String emisorRazonSocial;
  String emisorNombreComercial;
  String emisorDireccion;
  String emisorUbigeo;
  String emisorDepartamento;
  String emisorProvincia;
  String emisorDistrito;
  String emisorPais;
  String emisorUsuarioSecundario;
  String emisorClaveUsuarioSecundario;

  String clienteTipodoc;
  String clienteNrodoc;
  String clienteRazonSocial;
  String clienteDireccion;
  String clientePais;

  String comprobanteTipodoc;
  String comprobanteSerie;
  int comprobanteCorrelativo;
  String comprobanteFechaEmision;
  String comprobanteHora;
  String comprobanteFechaVencimiento;
  String comprobanteMoneda;
  String comprobanteFormaPago;
  double comprobanteMontoPendiente;

  List<SunatInvoiceItem> detalle;

  SunatInvoiceRequest({
    required this.emisorTipodoc,
    required this.emisorNrodoc,
    required this.emisorRazonSocial,
    required this.emisorNombreComercial,
    required this.emisorDireccion,
    required this.emisorUbigeo,
    required this.emisorDepartamento,
    required this.emisorProvincia,
    required this.emisorDistrito,
    required this.emisorPais,
    required this.emisorUsuarioSecundario,
    required this.emisorClaveUsuarioSecundario,
    required this.clienteTipodoc,
    required this.clienteNrodoc,
    required this.clienteRazonSocial,
    required this.clienteDireccion,
    required this.clientePais,
    required this.comprobanteTipodoc,
    required this.comprobanteSerie,
    required this.comprobanteCorrelativo,
    required this.comprobanteFechaEmision,
    required this.comprobanteHora,
    required this.comprobanteFechaVencimiento,
    required this.comprobanteMoneda,
    required this.comprobanteFormaPago,
    required this.comprobanteMontoPendiente,
    required this.detalle,
  });

  Map<String, dynamic> toJson() {
    return {
      'emisor_tipodoc': emisorTipodoc,
      'emisor_nrodoc': emisorNrodoc,
      'emisor_razon_social': emisorRazonSocial,
      'emisor_nombre_comercial': emisorNombreComercial,
      'emisor_direccion': emisorDireccion,
      'emisor_ubigeo': emisorUbigeo,
      'emisor_departamento': emisorDepartamento,
      'emisor_provincia': emisorProvincia,
      'emisor_distrito': emisorDistrito,
      'emisor_pais': emisorPais,
      'emisor_usuario_secundario': emisorUsuarioSecundario,
      'emisor_clave_usuario_secundario': emisorClaveUsuarioSecundario,
      'cliente_tipodoc': clienteTipodoc,
      'cliente_nrodoc': clienteNrodoc,
      'cliente_razon_social': clienteRazonSocial,
      'cliente_direccion': clienteDireccion,
      'cliente_pais': clientePais,
      'comprobante_tipodoc': comprobanteTipodoc,
      'comprobante_serie': comprobanteSerie,
      'comprobante_correlativo': comprobanteCorrelativo,
      'comprobante_fecha_emision': comprobanteFechaEmision,
      'comprobante_hora': comprobanteHora,
      'comprobante_fecha_vencimiento': comprobanteFechaVencimiento,
      'comprobante_moneda': comprobanteMoneda,
      'comprobante_forma_pago': comprobanteFormaPago,
      'comprobante_monto_pendiente': comprobanteMontoPendiente,
      'detalle': detalle.map((item) => item.toJson()).toList(),
    };
  }

  factory SunatInvoiceRequest.fromJson(Map<String, dynamic> json) {
    return SunatInvoiceRequest(
      emisorTipodoc: json['emisor_tipodoc']?.toString() ?? '',
      emisorNrodoc: json['emisor_nrodoc']?.toString() ?? '',
      emisorRazonSocial: json['emisor_razon_social']?.toString() ?? '',
      emisorNombreComercial: json['emisor_nombre_comercial']?.toString() ?? '',
      emisorDireccion: json['emisor_direccion']?.toString() ?? '',
      emisorUbigeo: json['emisor_ubigeo']?.toString() ?? '',
      emisorDepartamento: json['emisor_departamento']?.toString() ?? '',
      emisorProvincia: json['emisor_provincia']?.toString() ?? '',
      emisorDistrito: json['emisor_distrito']?.toString() ?? '',
      emisorPais: json['emisor_pais']?.toString() ?? '',
      emisorUsuarioSecundario:
          json['emisor_usuario_secundario']?.toString() ?? '',
      emisorClaveUsuarioSecundario:
          json['emisor_clave_usuario_secundario']?.toString() ?? '',
      clienteTipodoc: json['cliente_tipodoc']?.toString() ?? '',
      clienteNrodoc: json['cliente_nrodoc']?.toString() ?? '',
      clienteRazonSocial: json['cliente_razon_social']?.toString() ?? '',
      clienteDireccion: json['cliente_direccion']?.toString() ?? '',
      clientePais: json['cliente_pais']?.toString() ?? '',
      comprobanteTipodoc: json['comprobante_tipodoc']?.toString() ?? '',
      comprobanteSerie: json['comprobante_serie']?.toString() ?? '',
      comprobanteCorrelativo: json['comprobante_correlativo'] is int
          ? json['comprobante_correlativo']
          : int.tryParse(json['comprobante_correlativo']?.toString() ?? '') ?? 0,
      comprobanteFechaEmision:
          json['comprobante_fecha_emision']?.toString() ?? '',
      comprobanteHora: json['comprobante_hora']?.toString() ?? '',
      comprobanteFechaVencimiento:
          json['comprobante_fecha_vencimiento']?.toString() ?? '',
      comprobanteMoneda: json['comprobante_moneda']?.toString() ?? '',
      comprobanteFormaPago: json['comprobante_forma_pago']?.toString() ?? '',
      comprobanteMontoPendiente: (json['comprobante_monto_pendiente'] is num)
          ? (json['comprobante_monto_pendiente'] as num).toDouble()
          : double.tryParse(json['comprobante_monto_pendiente']?.toString() ?? '') ??
              0.0,
      detalle: (json['detalle'] as List<dynamic>?)
              ?.map((item) => SunatInvoiceItem.fromJson(
                  Map<String, dynamic>.from(item as Map)))
              .toList() ??
          [],
    );
  }
}

class SunatInvoiceResponse {
  final bool success;
  final int? estado;
  final String? estadoMensaje;
  final String? descripcion;
  final String? nota;
  final String? codigoError;
  final String? mensajeError;
  final int? httpCode;
  final String? output;
  final String? xmlFile;
  final String? zipFile;
  final String? cdrZipFile;
  final String? cdrXmlFile;
  final String? hashCpe;

  SunatInvoiceResponse({
    required this.success,
    this.estado,
    this.estadoMensaje,
    this.descripcion,
    this.nota,
    this.codigoError,
    this.mensajeError,
    this.httpCode,
    this.output,
    this.xmlFile,
    this.zipFile,
    this.cdrZipFile,
    this.cdrXmlFile,
    this.hashCpe,
  });

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'estado': estado,
      'estado_mensaje': estadoMensaje,
      'descripcion': descripcion,
      'nota': nota,
      'codigo_error': codigoError,
      'mensaje_error': mensajeError,
      'http_code': httpCode,
      'output': output,
      'xml_file': xmlFile,
      'zip_file': zipFile,
      'cdr_zip_file': cdrZipFile,
      'cdr_xml_file': cdrXmlFile,
      'hash_cpe': hashCpe,
    };
  }

  factory SunatInvoiceResponse.fromJson(Map<String, dynamic> json) {
    return SunatInvoiceResponse(
      success:
          json['success'] == true ||
          json['success'] == 1 ||
          json['success'] == '1',
      estado: json['estado'] is int
          ? json['estado']
          : int.tryParse(json['estado']?.toString() ?? ''),
      estadoMensaje: json['estado_mensaje']?.toString(),
      descripcion: json['descripcion']?.toString(),
      nota: json['nota']?.toString(),
      codigoError: json['codigo_error']?.toString(),
      mensajeError: json['mensaje_error']?.toString(),
      httpCode: json['http_code'] is int
          ? json['http_code']
          : int.tryParse(json['http_code']?.toString() ?? ''),
      output: json['output']?.toString(),
      xmlFile: json['xml_file']?.toString(),
      zipFile: json['zip_file']?.toString(),
      cdrZipFile: json['cdr_zip_file']?.toString(),
      cdrXmlFile: json['cdr_xml_file']?.toString(),
      hashCpe: json['hash_cpe']?.toString(),
    );
  }

  @override
  String toString() {
    return 'SunatInvoiceResponse(success: $success, estado: $estado, estadoMensaje: $estadoMensaje, mensajeError: $mensajeError)';
  }
}

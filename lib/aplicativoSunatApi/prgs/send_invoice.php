<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

$rawInput = file_get_contents('php://input');
$request = [];
if ($rawInput !== false && trim($rawInput) !== '') {
    $decoded = json_decode($rawInput, true);
    if (is_array($decoded)) {
        $request = $decoded;
    }
}

if (empty($request)) {
    $request = $_POST;
}

function getValue($data, $key, $default = '') {
    return isset($data[$key]) ? $data[$key] : $default;
}

function parseFloatValue($value, $default = 0.0) {
    if ($value === null || $value === '') {
        return $default;
    }
    return floatval(str_replace([',', ' '], ['.', ''], $value));
}

function parseIntValue($value, $default = 0) {
    if ($value === null || $value === '') {
        return $default;
    }
    return intval($value);
}

$baseDir = __DIR__;
$apiDir = $baseDir . '/cpe40_110823/cpe40/api';
$baseCpeDir = $baseDir . '/cpe40_110823/cpe40';

function ensureDirectoryExists($path) {
    if (!is_dir($path)) {
        mkdir($path, 0777, true);
    }
}

$emisor = [
    'tipodoc'                  => getValue($request, 'emisor_tipodoc', '6'),
    'nrodoc'                   => getValue($request, 'emisor_nrodoc', '20123456789'),
    'razon_social'             => getValue($request, 'emisor_razon_social', 'CETI ORG'),
    'nombre_comercial'         => getValue($request, 'emisor_nombre_comercial', 'CETI'),
    'direccion'                => getValue($request, 'emisor_direccion', 'VIRTUAL'),
    'ubigeo'                   => getValue($request, 'emisor_ubigeo', '130101'),
    'departamento'             => getValue($request, 'emisor_departamento', 'LAMBAYEQUE'),
    'provincia'                => getValue($request, 'emisor_provincia', 'CHICLAYO'),
    'distrito'                 => getValue($request, 'emisor_distrito', 'CHICLAYO'),
    'pais'                     => getValue($request, 'emisor_pais', 'PE'),
    'usuario_secundario'       => getValue($request, 'emisor_usuario_secundario', 'MODDATOS'),
    'clave_usuario_secundario' => getValue($request, 'emisor_clave_usuario_secundario', 'MODDATOS')
];

$cliente = [
    'tipodoc'      => getValue($request, 'cliente_tipodoc', '6'),
    'nrodoc'       => getValue($request, 'cliente_nrodoc', '10123456789'),
    'razon_social' => getValue($request, 'cliente_razon_social', 'CLIENTE CON RUC'),
    'direccion'    => getValue($request, 'cliente_direccion', 'VIRTUAL'),
    'pais'         => getValue($request, 'cliente_pais', 'PE')
];

$defaultFecha = date('Y-m-d');
$defaultHora = date('H:i:s');

$comprobante = [
    'tipodoc'            => getValue($request, 'comprobante_tipodoc', '01'),
    'serie'              => getValue($request, 'comprobante_serie', 'FACT'),
    'correlativo'        => parseIntValue(getValue($request, 'comprobante_correlativo', '1')),
    'fecha_emision'      => getValue($request, 'comprobante_fecha_emision', $defaultFecha),
    'hora'               => getValue($request, 'comprobante_hora', $defaultHora),
    'fecha_vencimiento'  => getValue($request, 'comprobante_fecha_vencimiento', $defaultFecha),
    'moneda'             => getValue($request, 'comprobante_moneda', 'PEN'),
    'forma_pago'         => getValue($request, 'comprobante_forma_pago', 'Contado'),
    'monto_pendiente'    => parseFloatValue(getValue($request, 'comprobante_monto_pendiente', 0.0)),
    'total_opgravadas'   => 0.0,
    'total_opexoneradas' => 0.0,
    'total_opinafectas'  => 0.0,
    'total_impbolsas'    => 0.0,
    'total_opgratuitas_1'=> 0.0,
    'total_opgratuitas_2'=> 0.0,
    'igv'                => 0.0,
    'total'              => 0.0,
    'total_texto'        => ''
];

$detalleItems = [];
if (isset($request['detalle']) && is_array($request['detalle']) && count($request['detalle']) > 0) {
    foreach ($request['detalle'] as $item) {
        $detalleItems[] = [
            'item'                  => getValue($item, 'item', count($detalleItems) + 1),
            'codigo'                => getValue($item, 'codigo', 'PRO001'),
            'descripcion'           => getValue($item, 'descripcion', 'IMPRESORA EPSON WIFI'),
            'cantidad'              => parseFloatValue(getValue($item, 'cantidad', 1)),
            'precio_unitario'       => parseFloatValue(getValue($item, 'precio_unitario', 800.00)),
            'valor_unitario'        => parseFloatValue(getValue($item, 'valor_unitario', 0.0)),
            'igv'                   => parseFloatValue(getValue($item, 'igv', 0.0)),
            'tipo_precio'           => getValue($item, 'tipo_precio', '01'),
            'porcentaje_igv'        => parseFloatValue(getValue($item, 'porcentaje_igv', 18)),
            'unidad'                => getValue($item, 'unidad', 'NIU'),
            'bolsa_plastica'        => getValue($item, 'bolsa_plastica', 'NO'),
            'total_impuesto_bolsas' => parseFloatValue(getValue($item, 'total_impuesto_bolsas', 0.0)),
            'tipo_afectacion_igv'   => getValue($item, 'tipo_afectacion_igv', '10'),
            'codigo_tipo_tributo'   => getValue($item, 'codigo_tipo_tributo', '1000'),
            'tipo_tributo'          => getValue($item, 'tipo_tributo', 'VAT'),
            'nombre_tributo'        => getValue($item, 'nombre_tributo', 'IGV')
        ];
    }
}

if (empty($detalleItems)) {
    $detalleItems[] = [
        'item'                  => 1,
        'codigo'                => 'PRO001',
        'descripcion'           => 'IMPRESORA EPSON WIFI',
        'cantidad'              => 1,
        'precio_unitario'       => 800.00,
        'valor_unitario'        => 0.0,
        'igv'                   => 122.30,
        'tipo_precio'           => '01',
        'porcentaje_igv'        => 18,
        'unidad'                => 'NIU',
        'bolsa_plastica'        => 'NO',
        'total_impuesto_bolsas' => 0.00,
        'tipo_afectacion_igv'   => '10',
        'codigo_tipo_tributo'   => '1000',
        'tipo_tributo'          => 'VAT',
        'nombre_tributo'        => 'IGV'
    ];
}

foreach ($detalleItems as &$item) {
    if ($item['valor_unitario'] <= 0) {
        $item['valor_unitario'] = round($item['precio_unitario'] / 1.18, 2);
    }
    $item['importe_total'] = round($item['cantidad'] * $item['precio_unitario'], 2);
    $item['valor_total'] = round($item['cantidad'] * $item['valor_unitario'], 2);
}
unset($item);

$total_opgravadas = 0.0;
$total_opexoneradas = 0.0;
$total_opinafectas = 0.0;
$total_impbolsas = 0.0;
$total = 0.0;
$igv = 0.0;
$op_gratuitas1 = 0.0;
$op_gratuitas2 = 0.0;

foreach ($detalleItems as $value) {
    if ($value['tipo_afectacion_igv'] === '10' || $value['tipo_afectacion_igv'] === 10) {
        $total_opgravadas += $value['valor_total'];
    }
    if ($value['tipo_afectacion_igv'] === '20' || $value['tipo_afectacion_igv'] === 20) {
        $total_opexoneradas += $value['valor_total'];
    }
    if ($value['tipo_afectacion_igv'] === '30' || $value['tipo_afectacion_igv'] === 30) {
        $total_opinafectas += $value['valor_total'];
    }
    $igv += $value['igv'];
    $total_impbolsas += $value['total_impuesto_bolsas'];
    $total += $value['importe_total'] + $value['total_impuesto_bolsas'];
}

$comprobante['total_opgravadas'] = $total_opgravadas;
$comprobante['total_opexoneradas'] = $total_opexoneradas;
$comprobante['total_opinafectas'] = $total_opinafectas;
$comprobante['total_impbolsas'] = $total_impbolsas;
$comprobante['total_opgratuitas_1'] = $op_gratuitas1;
$comprobante['total_opgratuitas_2'] = $op_gratuitas2;
$comprobante['igv'] = $igv;
$comprobante['total'] = $total;

ensureDirectoryExists($baseCpeDir . '/xml/');
ensureDirectoryExists($baseCpeDir . '/cdr/');

require_once $baseCpeDir . '/cantidad_en_letras.php';
require_once $apiDir . '/api_genera_xml.php';
require_once $apiDir . '/api_cpe.php';

$comprobante['total_texto'] = CantidadEnLetra($total);

$nombreXML = $emisor['nrodoc'] . '-' . $comprobante['tipodoc'] . '-' . $comprobante['serie'] . '-' . $comprobante['correlativo'];
$rutaXML = $baseCpeDir . '/xml/';
$rutaCertificado = $baseCpeDir . '/certificado_digital/';
$rutaCdr = $baseCpeDir . '/cdr/';

$obj_xml = new api_genera_xml();
$obj_xml->crea_xml_invoice($rutaXML . $nombreXML, $emisor, $cliente, $comprobante, $detalleItems, []);

$xmlFile = $rutaXML . $nombreXML . '.XML';
$zipFile = $rutaXML . $nombreXML . '.ZIP';

if (!file_exists($xmlFile)) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'error' => 'No se generó el archivo XML. Verifique permisos y que la carpeta xml/ exista.',
    ]);
    exit;
}

$objEnvio = new api_cpe();
$result = $objEnvio->enviar_invoice($emisor, $nombreXML, $rutaCertificado, $rutaXML, $rutaCdr);
$result['xml_file'] = $xmlFile;
$result['zip_file'] = $zipFile;
$result['cdr_zip_file'] = $rutaCdr . 'R-' . $nombreXML . '.ZIP';
$result['cdr_xml_file'] = $rutaCdr . 'R-' . $nombreXML . '.XML';
$result['success'] = true;

echo json_encode($result, JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);

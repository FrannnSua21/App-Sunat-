<?php

// Interfaz web para generar y enviar una factura electrónica a SUNAT.
$baseDir = __DIR__;
$apiDir = $baseDir . '/cpe40_110823/cpe40/api';
$baseCpeDir = $baseDir . '/cpe40_110823/cpe40';

function ensureDirectoryExists($path) {
    if (!is_dir($path)) {
        mkdir($path, 0777, true);
    }
}

function sanitize($key, $default = '') {
    return isset($_POST[$key]) ? trim($_POST[$key]) : $default;
}

function sanitizeFloat($key, $default = 0.0) {
    if (!isset($_POST[$key]) || $_POST[$key] === '') {
        return $default;
    }
    return floatval(str_replace(',', '.', $_POST[$key]));
}

$defaultFecha = date('Y-m-d');
$defaultHora = date('H:i:s');

$processing = $_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['submit_invoice']);
$messages = [];
$result = null;

if ($processing) {
    $emisor = [
        'tipodoc'                  => sanitize('emisor_tipodoc', '6'),
        'nrodoc'                   => sanitize('emisor_nrodoc', '20123456789'),
        'razon_social'             => sanitize('emisor_razon_social', 'CETI ORG'),
        'nombre_comercial'         => sanitize('emisor_nombre_comercial', 'CETI'),
        'direccion'                => sanitize('emisor_direccion', 'VIRTUAL'),
        'ubigeo'                   => sanitize('emisor_ubigeo', '130101'),
        'departamento'             => sanitize('emisor_departamento', 'LAMBAYEQUE'),
        'provincia'                => sanitize('emisor_provincia', 'CHICLAYO'),
        'distrito'                 => sanitize('emisor_distrito', 'CHICLAYO'),
        'pais'                     => sanitize('emisor_pais', 'PE'),
        'usuario_secundario'       => sanitize('emisor_usuario_secundario', 'MODDATOS'),
        'clave_usuario_secundario' => sanitize('emisor_clave_usuario_secundario', 'MODDATOS')
    ];

    $cliente = [
        'tipodoc'      => sanitize('cliente_tipodoc', '6'),
        'nrodoc'       => sanitize('cliente_nrodoc', '10123456789'),
        'razon_social' => sanitize('cliente_razon_social', 'CLIENTE CON RUC'),
        'direccion'    => sanitize('cliente_direccion', 'VIRTUAL'),
        'pais'         => sanitize('cliente_pais', 'PE')
    ];

    $comprobante = [
        'tipodoc'            => sanitize('comprobante_tipodoc', '01'),
        'serie'              => sanitize('comprobante_serie', 'FACT'),
        'correlativo'        => intval(sanitize('comprobante_correlativo', '1')),
        'fecha_emision'      => sanitize('comprobante_fecha_emision', $defaultFecha),
        'hora'               => sanitize('comprobante_hora', $defaultHora),
        'fecha_vencimiento'  => sanitize('comprobante_fecha_vencimiento', $defaultFecha),
        'moneda'             => sanitize('comprobante_moneda', 'PEN'),
        'forma_pago'         => sanitize('comprobante_forma_pago', 'Contado'),
        'monto_pendiente'    => sanitizeFloat('comprobante_monto_pendiente', 0.0),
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

    $detalle = [
        [
            'item'                  => 1,
            'codigo'                => sanitize('detalle_codigo', 'PRO001'),
            'descripcion'           => sanitize('detalle_descripcion', 'IMPRESORA EPSON WIFI'),
            'cantidad'              => sanitizeFloat('detalle_cantidad', 1),
            'precio_unitario'       => sanitizeFloat('detalle_precio_unitario', 800.00),
            'valor_unitario'        => sanitizeFloat('detalle_valor_unitario', 677.97),
            'igv'                   => sanitizeFloat('detalle_igv', 122.30),
            'tipo_precio'           => sanitize('detalle_tipo_precio', '01'),
            'porcentaje_igv'        => sanitizeFloat('detalle_porcentaje_igv', 18),
            'unidad'                => sanitize('detalle_unidad', 'NIU'),
            'bolsa_plastica'        => sanitize('detalle_bolsa_plastica', 'NO'),
            'total_impuesto_bolsas' => sanitizeFloat('detalle_total_impuesto_bolsas', 0.00),
            'tipo_afectacion_igv'   => sanitize('detalle_tipo_afectacion_igv', '10'),
            'codigo_tipo_tributo'   => sanitize('detalle_codigo_tipo_tributo', '1000'),
            'tipo_tributo'          => sanitize('detalle_tipo_tributo', 'VAT'),
            'nombre_tributo'        => sanitize('detalle_nombre_tributo', 'IGV')
        ]
    ];

    if ($detalle[0]['valor_unitario'] <= 0) {
        $detalle[0]['valor_unitario'] = round($detalle[0]['precio_unitario'] / 1.18, 2);
    }
    $detalle[0]['importe_total'] = round($detalle[0]['cantidad'] * $detalle[0]['precio_unitario'], 2);
    $detalle[0]['valor_total'] = round($detalle[0]['cantidad'] * $detalle[0]['valor_unitario'], 2);

    $total_opgravadas = 0.0;
    $total_opexoneradas = 0.0;
    $total_opinafectas = 0.0;
    $total_impbolsas = 0.0;
    $total = 0.0;
    $igv = 0.0;
    $op_gratuitas1 = 0.0;
    $op_gratuitas2 = 0.0;

    foreach ($detalle as $value) {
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

    $comprobante['total_opgravadas']    = $total_opgravadas;
    $comprobante['total_opexoneradas']  = $total_opexoneradas;
    $comprobante['total_opinafectas']   = $total_opinafectas;
    $comprobante['total_impbolsas']     = $total_impbolsas;
    $comprobante['total_opgratuitas_1'] = $op_gratuitas1;
    $comprobante['total_opgratuitas_2'] = $op_gratuitas2;
    $comprobante['igv']                 = $igv;
    $comprobante['total']               = $total;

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
    $obj_xml->crea_xml_invoice($rutaXML . $nombreXML, $emisor, $cliente, $comprobante, $detalle, []);

    $xmlFile = $rutaXML . $nombreXML . '.XML';
    $zipFile = $rutaXML . $nombreXML . '.ZIP';

    if (!file_exists($xmlFile)) {
        $messages[] = 'No se generó el archivo XML. Verifique permisos y que la carpeta xml/ exista.';
    } else {
        $objEnvio = new api_cpe();
        $result = $objEnvio->enviar_invoice($emisor, $nombreXML, $rutaCertificado, $rutaXML, $rutaCdr);
        $result['xml_file'] = $xmlFile;
        $result['zip_file'] = $zipFile;
        $result['cdr_zip_file'] = $rutaCdr . 'R-' . $nombreXML . '.ZIP';
        $result['cdr_xml_file'] = $rutaCdr . 'R-' . $nombreXML . '.XML';
    }
}

function field($name, $default = '') {
    return htmlspecialchars(isset($_POST[$name]) ? $_POST[$name] : $default, ENT_QUOTES, 'UTF-8');
}

function fieldFloat($name, $default = 0) {
    return htmlspecialchars(isset($_POST[$name]) ? $_POST[$name] : number_format($default, 2, '.', ''), ENT_QUOTES, 'UTF-8');
}

function webPath($filePath) {
    global $baseDir;
    $normalized = str_replace(['\\', '/'], '/', $filePath);
    $base = str_replace(['\\', '/'], '/', $baseDir);
    if (strpos($normalized, $base) === 0) {
        $relative = ltrim(substr($normalized, strlen($base)), '/');
        return implode('/', array_map('rawurlencode', explode('/', $relative)));
    }
    return '';
}
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Generar factura SUNAT</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; background: #f4f6fb; }
        h1, h2 { color: #2a4b69; margin-bottom: 0.3em; }
        fieldset { margin-bottom: 18px; padding: 16px; border: 1px solid #ccd6e0; border-radius: 8px; background: white; }
        legend { font-weight: bold; padding: 0 8px; }
        label { display: block; margin: 8px 0 4px; font-size: 0.95em; color: #333; }
        input[type=text], input[type=number], input[type=date], select { width: 100%; padding: 8px; border: 1px solid #b8c3cf; border-radius: 4px; box-sizing: border-box; }
        .grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 14px; }
        .actions { display: flex; flex-wrap: wrap; gap: 12px; margin-bottom: 20px; }
        .btn { padding: 12px 18px; background: #2a4b69; color: white; border: none; border-radius: 5px; cursor: pointer; transition: background 0.2s ease; }
        .btn:hover { background: #1f3a56; }
        .notice { border-left: 4px solid #2a4b69; padding: 16px; margin-bottom: 18px; background: #f8fbff; }
        .success { border-color: #339933; background: #eef8ee; }
        .error { border-color: #d9534f; background: #fdeeef; }
        .small { font-size: 0.9em; color: #555; }
        .file-cards { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 14px; margin-top: 16px; }
        .file-card { background: #fff; border: 1px solid #d3dce6; padding: 14px; border-radius: 8px; }
        .file-card a { color: #2a4b69; text-decoration: none; font-weight: 600; }
        .file-card a:hover { text-decoration: underline; }
        .modal-backdrop { display: none; position: fixed; inset: 0; background: rgba(20,28,45,0.6); z-index: 999; align-items: center; justify-content: center; padding: 14px; }
        .modal-backdrop.active { display: flex; }
        .modal { width: 100%; max-width: 760px; background: white; border-radius: 10px; box-shadow: 0 16px 40px rgba(0,0,0,0.18); overflow: hidden; }
        .modal-header { display: flex; justify-content: space-between; align-items: center; padding: 16px 20px; background: #2a4b69; color: white; }
        .modal-body { padding: 20px; max-height: 80vh; overflow-y: auto; }
        .modal-body h3 { margin-top: 0; }
        .modal-body table { width: 100%; border-collapse: collapse; margin-top: 12px; }
        .modal-body th, .modal-body td { text-align: left; padding: 8px 6px; border-bottom: 1px solid #e1e6ee; }
        .modal-body th { width: 35%; color: #2a4b69; }
        .close-modal { background: transparent; border: none; color: white; font-size: 1.2rem; cursor: pointer; }
    </style>
</head>
<body>
    <h1>Generar y enviar factura a SUNAT</h1>
    <p>Complete los datos del formulario y pulse <strong>Generar factura</strong>. El XML se guardará en <code>xml/</code> y el CDR en <code>cdr/</code>.</p>

    <?php if (!empty($messages)): ?>
        <div class="notice error">
            <ul>
                <?php foreach ($messages as $message): ?>
                    <li><?php echo htmlspecialchars($message, ENT_QUOTES, 'UTF-8'); ?></li>
                <?php endforeach; ?>
            </ul>
        </div>
    <?php endif; ?>

    <?php if ($result): ?>
        <div class="notice success">
            <h2>Resultado</h2>
            <p><strong>Estado de envío:</strong> <?php echo htmlspecialchars($result['estado'], ENT_QUOTES, 'UTF-8'); ?></p>
            <p><strong>Mensaje:</strong> <?php echo htmlspecialchars($result['estado_mensaje'], ENT_QUOTES, 'UTF-8'); ?></p>
            <p><strong>Descripción:</strong> <?php echo htmlspecialchars($result['descripcion'], ENT_QUOTES, 'UTF-8'); ?></p>
            <p><strong>HTTP CODE:</strong> <?php echo htmlspecialchars($result['http_code'], ENT_QUOTES, 'UTF-8'); ?></p>
            <div class="file-cards">
                <?php $files = [
                    ['title' => 'XML', 'path' => $result['xml_file']],
                    ['title' => 'ZIP enviado', 'path' => $result['zip_file']],
                    ['title' => 'CDR ZIP', 'path' => $result['cdr_zip_file']],
                    ['title' => 'CDR XML', 'path' => $result['cdr_xml_file']],
                ]; ?>
                <?php foreach ($files as $file): ?>
                    <div class="file-card">
                        <strong><?php echo htmlspecialchars($file['title'], ENT_QUOTES, 'UTF-8'); ?></strong>
                        <p class="small"><?php echo htmlspecialchars($file['path'], ENT_QUOTES, 'UTF-8'); ?></p>
                        <?php $href = webPath($file['path']); ?>
                        <?php if ($href && file_exists($file['path'])): ?>
                            <p><a href="<?php echo htmlspecialchars($href, ENT_QUOTES, 'UTF-8'); ?>" download>Descargar <?php echo htmlspecialchars($file['title'], ENT_QUOTES, 'UTF-8'); ?></a></p>
                        <?php else: ?>
                            <p class="small">Archivo no disponible para descarga.</p>
                        <?php endif; ?>
                    </div>
                <?php endforeach; ?>
            </div>
        </div>
    <?php endif; ?>

    <div class="actions">
        <button class="btn" type="button" onclick="showBoleto()">Ver boleto</button>
        <button class="btn" form="invoice-form" name="submit_invoice" type="submit">Generar factura</button>
    </div>

    <form id="invoice-form" method="post">
        <fieldset>
            <legend>Datos del emisor</legend>
            <div class="grid">
                <div><label for="emisor_tipodoc">Tipo de documento</label><select id="emisor_tipodoc" name="emisor_tipodoc"><option value="6" <?php echo field('emisor_tipodoc', '6') === '6' ? 'selected' : ''; ?>>6 - RUC</option><option value="1" <?php echo field('emisor_tipodoc', '6') === '1' ? 'selected' : ''; ?>>1 - DNI</option></select></div>
                <div><label for="emisor_nrodoc">Número de documento</label><input id="emisor_nrodoc" name="emisor_nrodoc" type="text" maxlength="11" required placeholder="Ej: 20123456789" value="<?php echo field('emisor_nrodoc', '20123456789'); ?>"></div>
                <div><label for="emisor_razon_social">Razón social</label><input id="emisor_razon_social" name="emisor_razon_social" type="text" maxlength="100" required placeholder="Ej: CETI ORG" value="<?php echo field('emisor_razon_social', 'CETI ORG'); ?>"></div>
                <div><label for="emisor_nombre_comercial">Nombre comercial</label><input id="emisor_nombre_comercial" name="emisor_nombre_comercial" type="text" maxlength="80" placeholder="Ej: CETI" value="<?php echo field('emisor_nombre_comercial', 'CETI'); ?>"></div>
                <div><label for="emisor_direccion">Dirección</label><input id="emisor_direccion" name="emisor_direccion" type="text" maxlength="200" required placeholder="Ej: Av. Principal 123" value="<?php echo field('emisor_direccion', 'VIRTUAL'); ?>"></div>
                <div><label for="emisor_ubigeo">Ubigeo</label><input id="emisor_ubigeo" name="emisor_ubigeo" type="text" maxlength="6" required placeholder="Ej: 130101" value="<?php echo field('emisor_ubigeo', '130101'); ?>"></div>
                <div><label for="emisor_departamento">Departamento</label><input id="emisor_departamento" name="emisor_departamento" type="text" maxlength="50" required placeholder="Ej: LAMBAYEQUE" value="<?php echo field('emisor_departamento', 'LAMBAYEQUE'); ?>"></div>
                <div><label for="emisor_provincia">Provincia</label><input id="emisor_provincia" name="emisor_provincia" type="text" maxlength="50" required placeholder="Ej: CHICLAYO" value="<?php echo field('emisor_provincia', 'CHICLAYO'); ?>"></div>
                <div><label for="emisor_distrito">Distrito</label><input id="emisor_distrito" name="emisor_distrito" type="text" maxlength="50" required placeholder="Ej: CHICLAYO" value="<?php echo field('emisor_distrito', 'CHICLAYO'); ?>"></div>
                <div><label for="emisor_pais">País</label><input id="emisor_pais" name="emisor_pais" type="text" maxlength="2" required placeholder="Ej: PE" value="<?php echo field('emisor_pais', 'PE'); ?>"></div>
                <div><label for="emisor_usuario_secundario">Usuario secundario</label><input id="emisor_usuario_secundario" name="emisor_usuario_secundario" type="text" maxlength="30" required placeholder="Ej: MODDATOS" value="<?php echo field('emisor_usuario_secundario', 'MODDATOS'); ?>"></div>
                <div><label for="emisor_clave_usuario_secundario">Clave usuario secundario</label><input id="emisor_clave_usuario_secundario" name="emisor_clave_usuario_secundario" type="text" maxlength="30" required placeholder="Ej: MODDATOS" value="<?php echo field('emisor_clave_usuario_secundario', 'MODDATOS'); ?>"></div>
            </div>
        </fieldset>

        <fieldset>
            <legend>Datos del cliente</legend>
            <div class="grid">
                <div><label for="cliente_tipodoc">Tipo de documento</label><select id="cliente_tipodoc" name="cliente_tipodoc"><option value="6" <?php echo field('cliente_tipodoc', '6') === '6' ? 'selected' : ''; ?>>6 - RUC</option><option value="1" <?php echo field('cliente_tipodoc', '6') === '1' ? 'selected' : ''; ?>>1 - DNI</option></select></div>
                <div><label for="cliente_nrodoc">Número de documento</label><input id="cliente_nrodoc" name="cliente_nrodoc" type="text" maxlength="11" required placeholder="Ej: 10123456789" value="<?php echo field('cliente_nrodoc', '10123456789'); ?>"></div>
                <div><label for="cliente_razon_social">Razón social</label><input id="cliente_razon_social" name="cliente_razon_social" type="text" maxlength="100" required placeholder="Ej: CLIENTE CON RUC" value="<?php echo field('cliente_razon_social', 'CLIENTE CON RUC'); ?>"></div>
                <div><label for="cliente_direccion">Dirección</label><input id="cliente_direccion" name="cliente_direccion" type="text" maxlength="200" required placeholder="Ej: Calle Falsa 123" value="<?php echo field('cliente_direccion', 'VIRTUAL'); ?>"></div>
                <div><label for="cliente_pais">País</label><input id="cliente_pais" name="cliente_pais" type="text" maxlength="2" required placeholder="Ej: PE" value="<?php echo field('cliente_pais', 'PE'); ?>"></div>
            </div>
        </fieldset>

        <fieldset>
            <legend>Datos del comprobante</legend>
            <div class="grid">
                <div><label for="comprobante_tipodoc">Tipo de comprobante</label><select id="comprobante_tipodoc" name="comprobante_tipodoc"><option value="01" <?php echo field('comprobante_tipodoc', '01') === '01' ? 'selected' : ''; ?>>01 - Factura</option><option value="03" <?php echo field('comprobante_tipodoc', '01') === '03' ? 'selected' : ''; ?>>03 - Boleta</option><option value="07" <?php echo field('comprobante_tipodoc', '01') === '07' ? 'selected' : ''; ?>>07 - Nota de crédito</option><option value="08" <?php echo field('comprobante_tipodoc', '01') === '08' ? 'selected' : ''; ?>>08 - Nota de débito</option></select></div>
                <div><label for="comprobante_serie">Serie</label><input id="comprobante_serie" name="comprobante_serie" type="text" maxlength="4" required placeholder="Ej: FACT" value="<?php echo field('comprobante_serie', 'FACT'); ?>"></div>
                <div><label for="comprobante_correlativo">Correlativo</label><input id="comprobante_correlativo" name="comprobante_correlativo" type="number" min="1" step="1" required placeholder="Ej: 1" value="<?php echo field('comprobante_correlativo', '1'); ?>"></div>
                <div><label for="comprobante_fecha_emision">Fecha de emisión</label><input id="comprobante_fecha_emision" name="comprobante_fecha_emision" type="date" required placeholder="Ej: <?php echo $defaultFecha; ?>" value="<?php echo field('comprobante_fecha_emision', $defaultFecha); ?>"></div>
                <div><label for="comprobante_fecha_vencimiento">Fecha de vencimiento</label><input id="comprobante_fecha_vencimiento" name="comprobante_fecha_vencimiento" type="date" required placeholder="Ej: <?php echo $defaultFecha; ?>" value="<?php echo field('comprobante_fecha_vencimiento', $defaultFecha); ?>"></div>
                <div><label for="comprobante_hora">Hora</label><input id="comprobante_hora" name="comprobante_hora" type="text" maxlength="8" required placeholder="Ej: <?php echo $defaultHora; ?>" value="<?php echo field('comprobante_hora', $defaultHora); ?>"></div>
                <div><label for="comprobante_moneda">Moneda</label><select id="comprobante_moneda" name="comprobante_moneda"><option value="PEN" <?php echo field('comprobante_moneda', 'PEN') === 'PEN' ? 'selected' : ''; ?>>PEN - Sol</option><option value="USD" <?php echo field('comprobante_moneda', 'PEN') === 'USD' ? 'selected' : ''; ?>>USD - Dólar</option><option value="EUR" <?php echo field('comprobante_moneda', 'PEN') === 'EUR' ? 'selected' : ''; ?>>EUR - Euro</option></select></div>
                <div><label for="comprobante_forma_pago">Forma de pago</label><select id="comprobante_forma_pago" name="comprobante_forma_pago"><option value="Contado" <?php echo field('comprobante_forma_pago', 'Contado') === 'Contado' ? 'selected' : ''; ?>>Contado</option><option value="Credito" <?php echo field('comprobante_forma_pago', 'Contado') === 'Credito' ? 'selected' : ''; ?>>Crédito</option></select></div>
                <div><label for="comprobante_monto_pendiente">Monto pendiente</label><input id="comprobante_monto_pendiente" name="comprobante_monto_pendiente" type="number" step="0.01" min="0" placeholder="Ej: 0.00" value="<?php echo fieldFloat('comprobante_monto_pendiente', 0.0); ?>"></div>
            </div>
        </fieldset>

        <fieldset>
            <legend>Detalle de la línea</legend>
            <div class="grid">
                <div><label for="detalle_codigo">Código</label><input id="detalle_codigo" name="detalle_codigo" type="text" maxlength="30" required placeholder="Ej: PRO001" value="<?php echo field('detalle_codigo', 'PRO001'); ?>"></div>
                <div><label for="detalle_descripcion">Descripción</label><input id="detalle_descripcion" name="detalle_descripcion" type="text" maxlength="200" required placeholder="Ej: IMPRESORA EPSON WIFI" value="<?php echo field('detalle_descripcion', 'IMPRESORA EPSON WIFI'); ?>"></div>
                <div><label for="detalle_cantidad">Cantidad</label><input id="detalle_cantidad" name="detalle_cantidad" type="number" step="0.01" min="0.01" required placeholder="Ej: 1.00" value="<?php echo fieldFloat('detalle_cantidad', 1); ?>"></div>
                <div><label for="detalle_precio_unitario">Precio unitario</label><input id="detalle_precio_unitario" name="detalle_precio_unitario" type="number" step="0.01" min="0" required placeholder="Ej: 800.00" value="<?php echo fieldFloat('detalle_precio_unitario', 800.00); ?>"></div>
                <div><label for="detalle_valor_unitario">Valor unitario</label><input id="detalle_valor_unitario" name="detalle_valor_unitario" type="number" step="0.01" min="0" required placeholder="Ej: 677.97" value="<?php echo fieldFloat('detalle_valor_unitario', 677.97); ?>"></div>
                <div><label for="detalle_igv">IGV</label><input id="detalle_igv" name="detalle_igv" type="number" step="0.01" min="0" required placeholder="Ej: 122.30" value="<?php echo fieldFloat('detalle_igv', 122.30); ?>"></div>
                <div><label for="detalle_tipo_precio">Tipo precio</label><select id="detalle_tipo_precio" name="detalle_tipo_precio"><option value="01" <?php echo field('detalle_tipo_precio', '01') === '01' ? 'selected' : ''; ?>>01 - Precio incluye IGV</option><option value="02" <?php echo field('detalle_tipo_precio', '01') === '02' ? 'selected' : ''; ?>>02 - Precio no incluye IGV</option></select></div>
                <div><label for="detalle_porcentaje_igv">Porcentaje IGV</label><input id="detalle_porcentaje_igv" name="detalle_porcentaje_igv" type="number" step="0.01" min="0" max="100" required placeholder="Ej: 18" value="<?php echo fieldFloat('detalle_porcentaje_igv', 18); ?>"></div>
                <div><label for="detalle_unidad">Unidad</label><input id="detalle_unidad" name="detalle_unidad" type="text" maxlength="10" required placeholder="Ej: NIU" value="<?php echo field('detalle_unidad', 'NIU'); ?>"></div>
                <div><label for="detalle_bolsa_plastica">Bolsa plástica</label><select id="detalle_bolsa_plastica" name="detalle_bolsa_plastica"><option value="NO" <?php echo field('detalle_bolsa_plastica', 'NO') === 'NO' ? 'selected' : ''; ?>>NO</option><option value="SI" <?php echo field('detalle_bolsa_plastica', 'NO') === 'SI' ? 'selected' : ''; ?>>SI</option></select></div>
                <div><label for="detalle_total_impuesto_bolsas">Impuesto bolsas</label><input id="detalle_total_impuesto_bolsas" name="detalle_total_impuesto_bolsas" type="number" step="0.01" min="0" placeholder="Ej: 0.00" value="<?php echo fieldFloat('detalle_total_impuesto_bolsas', 0.00); ?>"></div>
                <div><label for="detalle_tipo_afectacion_igv">Tipo afectación IGV</label><select id="detalle_tipo_afectacion_igv" name="detalle_tipo_afectacion_igv"><option value="10" <?php echo field('detalle_tipo_afectacion_igv', '10') === '10' ? 'selected' : ''; ?>>10 - Gravado</option><option value="20" <?php echo field('detalle_tipo_afectacion_igv', '10') === '20' ? 'selected' : ''; ?>>20 - Exonerado</option><option value="30" <?php echo field('detalle_tipo_afectacion_igv', '10') === '30' ? 'selected' : ''; ?>>30 - Inafecto</option></select></div>
                <div><label for="detalle_codigo_tipo_tributo">Código tributo</label><select id="detalle_codigo_tipo_tributo" name="detalle_codigo_tipo_tributo"><option value="1000" <?php echo field('detalle_codigo_tipo_tributo', '1000') === '1000' ? 'selected' : ''; ?>>1000 - IGV</option><option value="2000" <?php echo field('detalle_codigo_tipo_tributo', '1000') === '2000' ? 'selected' : ''; ?>>2000 - ISC</option></select></div>
                <div><label for="detalle_tipo_tributo">Tipo tributo</label><input id="detalle_tipo_tributo" name="detalle_tipo_tributo" type="text" maxlength="10" placeholder="Ej: VAT" value="<?php echo field('detalle_tipo_tributo', 'VAT'); ?>"></div>
                <div><label for="detalle_nombre_tributo">Nombre tributo</label><input id="detalle_nombre_tributo" name="detalle_nombre_tributo" type="text" maxlength="25" placeholder="Ej: IGV" value="<?php echo field('detalle_nombre_tributo', 'IGV'); ?>"></div>
            </div>
        </fieldset>

        <button class="btn" type="submit" name="submit_invoice">Generar factura</button>
    </form>

    <div id="boleto-modal" class="modal-backdrop">
        <div class="modal">
            <div class="modal-header">
                <div>
                    <h2>Vista de boleto</h2>
                    <p class="small">Revisa los datos antes de generar la factura.</p>
                </div>
                <button class="close-modal" type="button" onclick="hideBoleto()">×</button>
            </div>
            <div class="modal-body" id="boleto-content"></div>
        </div>
    </div>

    <script>
        function getInputValue(id) {
            var element = document.getElementById(id);
            return element ? element.value : '';
        }

        function showBoleto() {
            var fields = {
                emisor_tipodoc: getInputValue('emisor_tipodoc'),
                emisor_nrodoc: getInputValue('emisor_nrodoc'),
                emisor_razon_social: getInputValue('emisor_razon_social'),
                emisor_nombre_comercial: getInputValue('emisor_nombre_comercial'),
                emisor_direccion: getInputValue('emisor_direccion'),
                emisor_ubigeo: getInputValue('emisor_ubigeo'),
                emisor_departamento: getInputValue('emisor_departamento'),
                emisor_provincia: getInputValue('emisor_provincia'),
                emisor_distrito: getInputValue('emisor_distrito'),
                emisor_pais: getInputValue('emisor_pais'),
                cliente_tipodoc: getInputValue('cliente_tipodoc'),
                cliente_nrodoc: getInputValue('cliente_nrodoc'),
                cliente_razon_social: getInputValue('cliente_razon_social'),
                cliente_direccion: getInputValue('cliente_direccion'),
                cliente_pais: getInputValue('cliente_pais'),
                comprobante_tipodoc: getInputValue('comprobante_tipodoc'),
                comprobante_serie: getInputValue('comprobante_serie'),
                comprobante_correlativo: getInputValue('comprobante_correlativo'),
                comprobante_fecha_emision: getInputValue('comprobante_fecha_emision'),
                comprobante_fecha_vencimiento: getInputValue('comprobante_fecha_vencimiento'),
                comprobante_hora: getInputValue('comprobante_hora'),
                comprobante_moneda: getInputValue('comprobante_moneda'),
                comprobante_forma_pago: getInputValue('comprobante_forma_pago'),
                comprobante_monto_pendiente: getInputValue('comprobante_monto_pendiente'),
                detalle_codigo: getInputValue('detalle_codigo'),
                detalle_descripcion: getInputValue('detalle_descripcion'),
                detalle_cantidad: getInputValue('detalle_cantidad'),
                detalle_precio_unitario: getInputValue('detalle_precio_unitario'),
                detalle_valor_unitario: getInputValue('detalle_valor_unitario'),
                detalle_igv: getInputValue('detalle_igv'),
                detalle_tipo_precio: getInputValue('detalle_tipo_precio'),
                detalle_porcentaje_igv: getInputValue('detalle_porcentaje_igv'),
                detalle_unidad: getInputValue('detalle_unidad'),
                detalle_bolsa_plastica: getInputValue('detalle_bolsa_plastica'),
                detalle_total_impuesto_bolsas: getInputValue('detalle_total_impuesto_bolsas'),
                detalle_tipo_afectacion_igv: getInputValue('detalle_tipo_afectacion_igv'),
                detalle_codigo_tipo_tributo: getInputValue('detalle_codigo_tipo_tributo'),
                detalle_tipo_tributo: getInputValue('detalle_tipo_tributo'),
                detalle_nombre_tributo: getInputValue('detalle_nombre_tributo')
            };

            var html = '<h3>Datos del emisor</h3>' +
                '<table>' +
                '<tr><th>Tipo documento</th><td>' + fields.emisor_tipodoc + '</td></tr>' +
                '<tr><th>Documento</th><td>' + fields.emisor_nrodoc + '</td></tr>' +
                '<tr><th>Razón social</th><td>' + fields.emisor_razon_social + '</td></tr>' +
                '<tr><th>Nombre comercial</th><td>' + fields.emisor_nombre_comercial + '</td></tr>' +
                '<tr><th>Dirección</th><td>' + fields.emisor_direccion + '</td></tr>' +
                '<tr><th>Ubigeo</th><td>' + fields.emisor_ubigeo + '</td></tr>' +
                '<tr><th>Departamento</th><td>' + fields.emisor_departamento + '</td></tr>' +
                '<tr><th>Provincia</th><td>' + fields.emisor_provincia + '</td></tr>' +
                '<tr><th>Distrito</th><td>' + fields.emisor_distrito + '</td></tr>' +
                '<tr><th>País</th><td>' + fields.emisor_pais + '</td></tr>' +
                '</table>' +
                '<h3>Datos del cliente</h3>' +
                '<table>' +
                '<tr><th>Tipo documento</th><td>' + fields.cliente_tipodoc + '</td></tr>' +
                '<tr><th>Documento</th><td>' + fields.cliente_nrodoc + '</td></tr>' +
                '<tr><th>Razón social</th><td>' + fields.cliente_razon_social + '</td></tr>' +
                '<tr><th>Dirección</th><td>' + fields.cliente_direccion + '</td></tr>' +
                '<tr><th>País</th><td>' + fields.cliente_pais + '</td></tr>' +
                '</table>' +
                '<h3>Datos del comprobante</h3>' +
                '<table>' +
                '<tr><th>Tipo</th><td>' + fields.comprobante_tipodoc + '</td></tr>' +
                '<tr><th>Serie</th><td>' + fields.comprobante_serie + '</td></tr>' +
                '<tr><th>Correlativo</th><td>' + fields.comprobante_correlativo + '</td></tr>' +
                '<tr><th>Fecha emisión</th><td>' + fields.comprobante_fecha_emision + '</td></tr>' +
                '<tr><th>Hora</th><td>' + fields.comprobante_hora + '</td></tr>' +
                '<tr><th>Fecha vencimiento</th><td>' + fields.comprobante_fecha_vencimiento + '</td></tr>' +
                '<tr><th>Moneda</th><td>' + fields.comprobante_moneda + '</td></tr>' +
                '<tr><th>Forma pago</th><td>' + fields.comprobante_forma_pago + '</td></tr>' +
                '<tr><th>Monto pendiente</th><td>' + fields.comprobante_monto_pendiente + '</td></tr>' +
                '</table>' +
                '<h3>Detalle del producto</h3>' +
                '<table>' +
                '<tr><th>Código</th><td>' + fields.detalle_codigo + '</td></tr>' +
                '<tr><th>Descripción</th><td>' + fields.detalle_descripcion + '</td></tr>' +
                '<tr><th>Cantidad</th><td>' + fields.detalle_cantidad + '</td></tr>' +
                '<tr><th>Precio unitario</th><td>' + fields.detalle_precio_unitario + '</td></tr>' +
                '<tr><th>Valor unitario</th><td>' + fields.detalle_valor_unitario + '</td></tr>' +
                '<tr><th>IGV</th><td>' + fields.detalle_igv + '</td></tr>' +
                '<tr><th>Tipo precio</th><td>' + fields.detalle_tipo_precio + '</td></tr>' +
                '<tr><th>% IGV</th><td>' + fields.detalle_porcentaje_igv + '</td></tr>' +
                '<tr><th>Unidad</th><td>' + fields.detalle_unidad + '</td></tr>' +
                '<tr><th>Bolsa plástica</th><td>' + fields.detalle_bolsa_plastica + '</td></tr>' +
                '<tr><th>Impuesto bolsas</th><td>' + fields.detalle_total_impuesto_bolsas + '</td></tr>' +
                '<tr><th>Tipo afectación IGV</th><td>' + fields.detalle_tipo_afectacion_igv + '</td></tr>' +
                '<tr><th>Código tributo</th><td>' + fields.detalle_codigo_tipo_tributo + '</td></tr>' +
                '<tr><th>Tipo tributo</th><td>' + fields.detalle_tipo_tributo + '</td></tr>' +
                '<tr><th>Nombre tributo</th><td>' + fields.detalle_nombre_tributo + '</td></tr>' +
                '</table>';

            document.getElementById('boleto-content').innerHTML = html;
            document.getElementById('boleto-modal').classList.add('active');
        }

        function hideBoleto() {
            document.getElementById('boleto-modal').classList.remove('active');
        }
    </script>
</body>
</html>

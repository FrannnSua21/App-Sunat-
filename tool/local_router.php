<?php
// The document root is build/web. Never serve the PHP project or certificates.
$host = $_SERVER['HTTP_HOST'] ?? '';
$origin = $_SERVER['HTTP_ORIGIN'] ?? '';
if (!in_array($host, ['localhost:8000', '127.0.0.1:8000'], true)
    || ($origin !== '' && !preg_match('~^http://(localhost|127\.0\.0\.1)(:[0-9]+)?$~D', $origin))) {
    http_response_code(403);
    exit;
}
$path = parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH);
$method = $_SERVER['REQUEST_METHOD'];
$api = __DIR__ . '/../lib/aplicativoSunatApi/prgs/';
if ($path === '/history.php') {
    require __DIR__ . '/history.php';
    exit;
}
if ($path === '/ping.php' && $method === 'GET') {
    header('Cache-Control: no-store');
    header('X-Sunat-Local: 1');
    require $api . 'ping.php';
    exit;
}
if ($path === '/send_invoice.php') {
    if (!in_array($method, ['POST', 'OPTIONS'], true)) {
        http_response_code(405);
        exit;
    }
    if ($method === 'POST' && !preg_match('~^application/json(?:;|$)~i', $_SERVER['CONTENT_TYPE'] ?? '')) {
        http_response_code(415);
        exit;
    }
    require $api . 'send_invoice.php';
    exit;
}
return false;

<?php
// Accessible only from the loopback router. Never invoke the invoice sender.
if (!isset($method, $origin) || PHP_SAPI !== 'cli-server') {
    http_response_code(404);
    exit;
}
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');
if ($origin !== '') {
    header('Access-Control-Allow-Origin: ' . $origin);
    header('Vary: Origin');
}
if ($method === 'OPTIONS') {
    header('Access-Control-Allow-Methods: POST, OPTIONS');
    header('Access-Control-Allow-Headers: Content-Type');
    http_response_code(204);
    exit;
}
if ($method !== 'POST' || !preg_match('~^application/json(?:;|$)~i', $_SERVER['CONTENT_TYPE'] ?? '')) {
    http_response_code(405);
    exit;
}
try {
    $input = json_decode(file_get_contents('php://input'), true, 64, JSON_THROW_ON_ERROR);
    $cursor = $input['cursor'] ?? null;
    $uploads = $input['entries'] ?? null;
    if (!is_int($cursor) || $cursor < 0 || !is_array($uploads) || count($uploads)>50) {
        throw new InvalidArgumentException();
    }

    $dir = getenv('SUNAT_HISTORY_DIR') ?: dirname(__DIR__) . '/.sunat-local';
    if (!is_dir($dir) && !mkdir($dir, 0700, true) && !is_dir($dir)) {
        throw new RuntimeException();
    }
    $db = new PDO('sqlite:' . $dir . '/history.sqlite', null, null, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
    ]);
    $db->exec('PRAGMA busy_timeout = 3000');
    $db->exec('CREATE TABLE IF NOT EXISTS history (
        seq INTEGER PRIMARY KEY, event_id TEXT UNIQUE NOT NULL, payload TEXT NOT NULL
    )');
    $db->beginTransaction();
    $insert = $db->prepare('INSERT INTO history(event_id,payload) VALUES (?,?) ON CONFLICT(event_id) DO NOTHING');
    foreach ($uploads as $row) {
        $request = $row['request'] ?? null;
        $response = $row['response'] ?? null;
        $stamp = $row['timestamp'] ?? null;
        if (!is_array($request) || !is_array($request['detalle'] ?? null)
            || ($response !== null && !is_array($response))
            || !is_string($stamp) || strtotime($stamp) === false) {
            throw new InvalidArgumentException();
        }
        unset($request['emisor_clave_usuario_secundario'], $request['emisor_usuario_secundario'], $response['output']);
        $id = [$stamp];
        foreach (['emisor_nrodoc','comprobante_tipodoc','comprobante_serie','comprobante_correlativo'] as $field) {
            if (!is_scalar($request[$field] ?? null)) throw new InvalidArgumentException();
            $id[] = (string)$request[$field];
        }
        $entry = ['timestamp'=>$stamp,'request'=>$request,'response'=>$response];
        $insert->execute([json_encode($id, JSON_THROW_ON_ERROR), json_encode($entry, JSON_THROW_ON_ERROR)]);
    }
    $query = $db->prepare('SELECT seq,payload FROM history WHERE seq > ? ORDER BY seq LIMIT 51');
    $query->execute([$cursor]);
    $rows = [];
    while ($record = $query->fetch(PDO::FETCH_ASSOC)) {
        if (count($rows) === 50) break;
        $cursor = (int)$record['seq'];
        $rows[] = json_decode($record['payload'], true, 64, JSON_THROW_ON_ERROR);
    }
    $db->commit();
    echo json_encode(['history'=>1, 'cursor'=>$cursor,'entries'=>$rows,'more'=>count($rows)===50], JSON_THROW_ON_ERROR);
} catch (Throwable $error) {
    if (isset($db) && $db->inTransaction()) $db->rollBack();
    http_response_code($error instanceof InvalidArgumentException || $error instanceof JsonException ? 400 : 500);
    echo '{"error":"No se pudo sincronizar el historial."}';
}

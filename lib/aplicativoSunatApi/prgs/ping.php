<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');

echo json_encode(["ok" => true, "message" => "ping ok"], JSON_UNESCAPED_UNICODE);

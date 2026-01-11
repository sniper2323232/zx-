<?php
// __500.php - show the real fatal error (no guessing)
ini_set('display_errors', 1);
ini_set('display_startup_errors', 1);
ini_set('html_errors', 1);
ini_set('log_errors', 1);
ini_set('error_log', __DIR__ . '/__500_error.log');
error_reporting(E_ALL);
// ensure no output is sent before includes that call session_start()
ob_start();

register_shutdown_function(function () {
  $e = error_get_last();
  if ($e && in_array($e['type'], [E_ERROR,E_PARSE,E_CORE_ERROR,E_COMPILE_ERROR], true)) {
    header('Content-Type: text/plain; charset=utf-8');
    echo "FATAL\n{$e['message']}\nFILE: {$e['file']}\nLINE: {$e['line']}\n";
  }
});

// require critical files first (no headers will be sent thanks to output buffering)
require __DIR__ . '/auth_admin.php';
require __DIR__ . '/db_connect.php';
require __DIR__ . '/PaymentConfig.php';

// now safe to emit diagnostic output
header('Content-Type: text/plain; charset=utf-8');
echo "PHP ".PHP_VERSION."\n";
echo "1) auth_admin... OK\n";
echo "2) db_connect... OK\n";
echo "3) PaymentConfig... OK\n";
echo "DONE\n";

// flush buffered output
@ob_end_flush();

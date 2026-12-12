<?php
// Load .env file if present (local development / non-Render environments)
$envPaths = array(
    __DIR__ . '/.env',
    dirname(__DIR__, 2) . '/.env',
    '/etc/secrets/.env',
);
foreach ($envPaths as $envFile) {
    if (is_file($envFile) && is_readable($envFile)) {
        $lines = file($envFile, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
        if ($lines !== false) {
            foreach ($lines as $line) {
                $line = trim($line);
                if ($line === '' || strpos($line, '#') === 0 || strpos($line, '=') === false) {
                    continue;
                }
                list($name, $value) = explode('=', $line, 2);
                $name = trim($name);
                $value = trim($value);
                $value = trim($value, "\"'");
                if ($name !== '' && getenv($name) === false) {
                    putenv("{$name}={$value}");
                    $_ENV[$name] = $value;
                    $_SERVER[$name] = $value;
                }
            }
        }
    }
}

$dev_data = array(
    'id' => '-1',
    'firstname' => 'Developer',
    'lastname' => '',
    'username' => 'dev_oretnom',
    'password' => '5da283a2d990e8d8512cf967df5bc0d0',
    'last_login' => '',
    'date_updated' => '',
    'date_added' => ''
);

if (!defined('base_url')) {
    $envAppUrl = getenv('APP_URL');
    if (!empty($envAppUrl)) {
        define('base_url', rtrim($envAppUrl, '/') . '/');
    } elseif (isset($_SERVER['HTTP_HOST'])) {
        $isHttps = (!empty($_SERVER['HTTP_X_FORWARDED_PROTO']) && strtolower($_SERVER['HTTP_X_FORWARDED_PROTO']) === 'https')
            || (!empty($_SERVER['HTTPS']) && strtolower($_SERVER['HTTPS']) !== 'off')
            || (isset($_SERVER['SERVER_PORT']) && (int)$_SERVER['SERVER_PORT'] === 443);
        $scheme = $isHttps ? 'https' : 'http';
        $host = $_SERVER['HTTP_HOST'];
        $docRoot = isset($_SERVER['DOCUMENT_ROOT']) ? rtrim(str_replace('\\', '/', realpath($_SERVER['DOCUMENT_ROOT']) ?: $_SERVER['DOCUMENT_ROOT']), '/') : '';
        $appDir = rtrim(str_replace('\\', '/', realpath(__DIR__) ?: __DIR__), '/');
        $subPath = '';
        if ($docRoot !== '' && strpos($appDir, $docRoot) === 0) {
            $subPath = trim(substr($appDir, strlen($docRoot)), '/');
        }
        $basePath = $subPath === '' ? '/' : '/' . $subPath . '/';
        define('base_url', $scheme . '://' . $host . $basePath);
    } else {
        define('base_url', 'http://localhost/');
    }
}

if (!defined('base_app')) define('base_app', str_replace('\\', '/', __DIR__) . '/');
if (!defined('dev_data')) define('dev_data', $dev_data);

// Cloudflare D1 Configuration
$cf_account = getenv('CF_ACCOUNT_ID') ?: ($_ENV['CF_ACCOUNT_ID'] ?? ($_SERVER['CF_ACCOUNT_ID'] ?? '32cbc60d58af68dc6887fa102e910269'));
$cf_db = getenv('CF_D1_DATABASE_ID') ?: ($_ENV['CF_D1_DATABASE_ID'] ?? ($_SERVER['CF_D1_DATABASE_ID'] ?? '9735b27e-0315-4780-9bae-39063f9d4539'));
$cf_token = getenv('CF_API_TOKEN') ?: ($_ENV['CF_API_TOKEN'] ?? ($_SERVER['CF_API_TOKEN'] ?? ''));

if (!defined('CF_ACCOUNT_ID')) define('CF_ACCOUNT_ID', trim((string)$cf_account));
if (!defined('CF_D1_DATABASE_ID')) define('CF_D1_DATABASE_ID', trim((string)$cf_db));
if (!defined('CF_API_TOKEN')) define('CF_API_TOKEN', trim((string)$cf_token));

// Legacy constants retained for compatibility
if (!defined('DB_SERVER')) define('DB_SERVER', getenv('DB_SERVER') ?: 'cloudflare-d1');
if (!defined('DB_USERNAME')) define('DB_USERNAME', getenv('DB_USERNAME') ?: '');
if (!defined('DB_PASSWORD')) define('DB_PASSWORD', getenv('DB_PASSWORD') ?: '');
if (!defined('DB_NAME')) define('DB_NAME', getenv('DB_NAME') ?: 'ABAD');
?>

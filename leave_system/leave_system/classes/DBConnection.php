<?php
if (!defined('CF_ACCOUNT_ID')) {
    require_once(__DIR__ . '/../initialize.php');
}

if (!defined('MYSQLI_ASSOC')) define('MYSQLI_ASSOC', 1);
if (!defined('MYSQLI_NUM')) define('MYSQLI_NUM', 2);
if (!defined('MYSQLI_BOTH')) define('MYSQLI_BOTH', 3);

/**
 * Mysqli-compatible result wrapper for Cloudflare D1 query responses.
 */
class D1Result
{
    /** @var array<int, array<string, mixed>> */
    private $rows = array();
    /** @var int */
    private $cursor = 0;
    /** @var int */
    public $num_rows = 0;

    /**
     * @param array<int, array<string, mixed>> $rows
     */
    public function __construct($rows = array())
    {
        $this->rows = is_array($rows) ? array_values($rows) : array();
        $this->num_rows = count($this->rows);
    }

    /**
     * Fetch next row as an associative array.
     *
     * @return array<string, mixed>|null
     */
    public function fetch_assoc()
    {
        if ($this->cursor >= $this->num_rows) {
            return null;
        }
        return $this->rows[$this->cursor++];
    }

    /**
     * Fetch next row as associative, numeric, or both (defaults to MYSQLI_BOTH).
     *
     * @param int $mode
     * @return array<int|string, mixed>|null
     */
    public function fetch_array($mode = MYSQLI_BOTH)
    {
        $row = $this->fetch_assoc();
        if ($row === null) {
            return null;
        }
        if ($mode === MYSQLI_ASSOC) {
            return $row;
        }
        $num = array_values($row);
        if ($mode === MYSQLI_NUM) {
            return $num;
        }
        return array_merge($num, $row);
    }

    /**
     * Fetch all rows in the requested format.
     *
     * @param int $mode
     * @return array<int, array<int|string, mixed>>
     */
    public function fetch_all($mode = MYSQLI_NUM)
    {
        if ($mode === MYSQLI_ASSOC) {
            return $this->rows;
        }
        $out = array();
        foreach ($this->rows as $row) {
            $num = array_values($row);
            $out[] = ($mode === MYSQLI_BOTH) ? array_merge($num, $row) : $num;
        }
        return $out;
    }

    public function data_seek($offset = 0)
    {
        $offset = (int)$offset;
        if ($offset >= 0 && $offset < $this->num_rows) {
            $this->cursor = $offset;
            return true;
        }
        return false;
    }

    public function free()
    {
        $this->rows = array();
        $this->num_rows = 0;
        $this->cursor = 0;
    }
}

/**
 * Mysqli-compatible HTTP client for Cloudflare D1 REST API.
 */
class D1Connection
{
    private $accountId;
    private $databaseId;
    private $apiToken;
    private $endpoint;

    /** @var string */
    public $error = '';
    /** @var int */
    public $errno = 0;
    /** @var int */
    public $insert_id = 0;
    /** @var int */
    public $affected_rows = 0;

    public function __construct($accountId, $databaseId, $apiToken)
    {
        $this->accountId = $accountId;
        $this->databaseId = $databaseId;
        $this->apiToken = $apiToken;
        $this->endpoint = "https://api.cloudflare.com/client/v4/accounts/{$this->accountId}/d1/database/{$this->databaseId}/query";
    }

    /**
     * Escape a string literal for SQLite.
     */
    public function real_escape_string($str)
    {
        return str_replace(array("\0", "'"), array('', "''"), (string)$str);
    }

    /**
     * Translate common MySQL idioms into SQLite-compatible SQL as a safety layer.
     */
    private function translateSql($sql)
    {
        $trimmed = ltrim($sql);

        // Convert MySQL "INSERT INTO table SET col1 = val1, ..." to SQLite "INSERT INTO table (col1, ...) VALUES (val1, ...)"
        if (preg_match('/^INSERT\s+(?:IGNORE\s+)?INTO\s+(`?[a-zA-Z0-9_]+`?)\s+SET\s+(.+)$/is', $trimmed, $m)) {
            $table = $m[1];
            $assignments = $this->splitTopLevelCsv($m[2]);
            $cols = array();
            $vals = array();
            foreach ($assignments as $assign) {
                if (preg_match('/^\s*(`?[a-zA-Z0-9_]+`?)\s*=\s*(.+)$/is', $assign, $pair)) {
                    $cols[] = $pair[1];
                    $vals[] = trim($pair[2]);
                }
            }
            if (!empty($cols)) {
                $prefix = stripos($trimmed, 'INSERT IGNORE') === 0 ? 'INSERT OR IGNORE INTO' : 'INSERT INTO';
                $sql = $prefix . ' ' . $table . ' (' . implode(', ', $cols) . ') VALUES (' . implode(', ', $vals) . ')';
            }
        }

        // Convert date_format(expr, '%Y') -> strftime('%Y', expr)
        $sql = preg_replace_callback('/\bdate_format\s*\(\s*([^,]+?)\s*,\s*\'([^\']+)\'\s*\)/i', function ($m) {
            $fmt = str_replace(array('%i', '%s'), array('%M', '%S'), $m[2]);
            return "strftime('{$fmt}', {$m[1]})";
        }, $sql);

        // Convert unix_timestamp(expr) -> unixepoch(expr)
        $sql = preg_replace('/\bunix_timestamp\s*\(/i', 'unixepoch(', $sql);

        // Convert FIELD(expr, v1, v2, ...) -> CASE expr WHEN v1 THEN 1 WHEN v2 THEN 2 ... END
        $sql = preg_replace_callback('/\bFIELD\s*\(([^()]+)\)/i', function ($m) {
            $parts = $this->splitTopLevelCsv($m[1]);
            if (count($parts) < 2) {
                return $m[0];
            }
            $col = trim(array_shift($parts));
            $case = "CASE {$col}";
            foreach ($parts as $idx => $val) {
                $case .= " WHEN " . trim($val) . " THEN " . ($idx + 1);
            }
            $case .= " ELSE " . (count($parts) + 1) . " END";
            return $case;
        }, $sql);

        // Convert MySQL md5('literal') -> PHP md5 literal
        $sql = preg_replace_callback("/\bmd5\s*\(\s*'((?:[^'\\\\]|\\\\.)*)'\s*\)/i", function ($m) {
            $raw = stripcslashes($m[1]);
            return "'" . md5($raw) . "'";
        }, $sql);

        return $sql;
    }

    /**
     * Split comma-separated SQL clauses while respecting single quotes and parentheses.
     *
     * @return array<int, string>
     */
    private function splitTopLevelCsv($str)
    {
        $items = array();
        $buf = '';
        $inSingle = false;
        $depth = 0;
        $len = strlen($str);
        for ($i = 0; $i < $len; $i++) {
            $ch = $str[$i];
            if ($inSingle) {
                $buf .= $ch;
                if ($ch === '\\' && $i + 1 < $len) {
                    $buf .= $str[++$i];
                } elseif ($ch === "'") {
                    if ($i + 1 < $len && $str[$i + 1] === "'") {
                        $buf .= $str[++$i];
                    } else {
                        $inSingle = false;
                    }
                }
                continue;
            }
            if ($ch === "'") {
                $inSingle = true;
                $buf .= $ch;
            } elseif ($ch === '(') {
                $depth++;
                $buf .= $ch;
            } elseif ($ch === ')') {
                if ($depth > 0) {
                    $depth--;
                }
                $buf .= $ch;
            } elseif ($ch === ',' && $depth === 0) {
                $items[] = trim($buf);
                $buf = '';
            } else {
                $buf .= $ch;
            }
        }
        if (trim($buf) !== '') {
            $items[] = trim($buf);
        }
        return $items;
    }

    /**
     * Execute SQL against Cloudflare D1 REST API.
     *
     * @param string $sql
     * @return D1Result|bool
     */
    public function query($sql)
    {
        $this->error = '';
        $this->errno = 0;

        if (empty($this->apiToken) || empty($this->accountId) || empty($this->databaseId)) {
            $this->error = 'Cloudflare D1 credentials (CF_API_TOKEN / CF_ACCOUNT_ID / CF_D1_DATABASE_ID) are not configured.';
            $this->errno = 1;
            error_log('D1Connection Error: ' . $this->error);
            return false;
        }

        $sql = $this->translateSql($sql);
        $payload = json_encode(array('sql' => $sql));

        $ch = curl_init($this->endpoint);
        curl_setopt_array($ch, array(
            CURLOPT_POST => true,
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_HTTP_VERSION => CURL_HTTP_VERSION_1_1,
            CURLOPT_HTTPHEADER => array(
                'Authorization: Bearer ' . $this->apiToken,
                'Content-Type: application/json',
                'User-Agent: OnlineLeaveManagement/1.0',
                'Expect:',
            ),
            CURLOPT_POSTFIELDS => $payload,
            CURLOPT_TIMEOUT => 30,
            CURLOPT_CONNECTTIMEOUT => 10,
        ));

        $response = curl_exec($ch);
        $curlErr = curl_error($ch);
        $httpCode = (int)curl_getinfo($ch, CURLINFO_HTTP_CODE);
        curl_close($ch);

        if ($response === false) {
            $this->error = 'Cloudflare D1 request failed: ' . $curlErr;
            $this->errno = 2;
            error_log('D1Connection Error: ' . $this->error);
            return false;
        }

        $decoded = json_decode($response, true);
        if (!is_array($decoded) || empty($decoded['success'])) {
            $errMsg = 'Cloudflare D1 query error (HTTP ' . $httpCode . ')';
            if (!empty($decoded['errors'][0]['message'])) {
                $errMsg = $decoded['errors'][0]['message'];
            }
            $errCode = !empty($decoded['errors'][0]['code']) ? (int)$decoded['errors'][0]['code'] : $httpCode;
            $tokSha = substr(hash('sha256', $this->apiToken), 0, 6);
            $diag = " [acct={$this->accountId}, db={$this->databaseId}, tok_len=" . strlen($this->apiToken) . ", tok_sha={$tokSha}, http={$httpCode}, code={$errCode}]";
            $this->error = $errMsg . $diag;
            $this->errno = $errCode;
            error_log('D1Connection Error: ' . $this->error);
            return false;
        }

        $firstResult = isset($decoded['result'][0]) ? $decoded['result'][0] : array();
        if (isset($firstResult['success']) && !$firstResult['success']) {
            $this->error = isset($firstResult['error']) ? $firstResult['error'] : 'D1 statement execution failed.';
            $this->errno = 3;
            return false;
        }

        $meta = isset($firstResult['meta']) ? $firstResult['meta'] : array();
        $this->insert_id = isset($meta['last_row_id']) ? (int)$meta['last_row_id'] : 0;
        $this->affected_rows = isset($meta['changes']) ? (int)$meta['changes'] : 0;

        if (preg_match('/^\s*(SELECT|WITH|PRAGMA|EXPLAIN)\b/i', $sql) || preg_match('/\bRETURNING\b/i', $sql)) {
            $rows = isset($firstResult['results']) && is_array($firstResult['results']) ? $firstResult['results'] : array();
            return new D1Result($rows);
        }

        return true;
    }

    public function close()
    {
        return true;
    }
}

class DBConnection
{
    public $conn;

    public function __construct()
    {
        if (!isset($this->conn)) {
            $this->conn = new D1Connection(CF_ACCOUNT_ID, CF_D1_DATABASE_ID, CF_API_TOKEN);
            if (!$this->conn) {
                echo 'Cannot connect to database server';
                exit;
            }
        }
    }

    public function __destruct()
    {
        if (isset($this->conn) && is_object($this->conn)) {
            $this->conn->close();
        }
    }
}
?>

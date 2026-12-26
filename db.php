<?php
declare(strict_types=1);
date_default_timezone_set('Europe/Amsterdam');

/** Database: één SQLite-bestand in data/, met een onraadbare naam. */
function db(): PDO
{
    static $pdo = null;
    if ($pdo) return $pdo;
    $map = getenv('VERSTEEN_DATA') ?: __DIR__ . '/data';
    if (!is_dir($map)) mkdir($map, 0750, true);
    $naamfile = "$map/naam.php";
    if (!is_file($naamfile)) {
        $f = @fopen($naamfile, 'x');
        if ($f) { fwrite($f, '<?php return "' . bin2hex(random_bytes(12)) . '";'); fclose($f); }
    }
    $naam = require $naamfile;
    $pdo = new PDO("sqlite:$map/$naam.sqlite", null, null, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    ]);
    $pdo->exec('PRAGMA journal_mode=WAL; PRAGMA busy_timeout=4000; PRAGMA synchronous=NORMAL;');
    $pdo->exec('CREATE TABLE IF NOT EXISTS run (
        dag TEXT NOT NULL, speler TEXT NOT NULL, naam TEXT NOT NULL, dm INTEGER NOT NULL,
        ms INTEGER NOT NULL, kleur INTEGER NOT NULL DEFAULT 0, pad TEXT, om INTEGER NOT NULL,
        PRIMARY KEY (dag, speler));
      CREATE INDEX IF NOT EXISTS run_top ON run (dag, dm DESC, ms);
      CREATE TABLE IF NOT EXISTS beeld (
        id INTEGER PRIMARY KEY, dag TEXT NOT NULL, speler TEXT NOT NULL, naam TEXT NOT NULL,
        x INTEGER NOT NULL, y INTEGER NOT NULL, z INTEGER NOT NULL);
      CREATE INDEX IF NOT EXISTS beeld_dag ON beeld (dag, id);
      CREATE TABLE IF NOT EXISTS rem (wie TEXT NOT NULL, minuut INTEGER NOT NULL, n INTEGER NOT NULL, PRIMARY KEY (wie, minuut));');
    if (!in_array('stijl', array_column($pdo->query('PRAGMA table_info(beeld)')->fetchAll(), 'name'), true)) {
        try { $pdo->exec('ALTER TABLE beeld ADD COLUMN stijl INTEGER NOT NULL DEFAULT 0'); } catch (PDOException) { /* ander verzoek was net eerder */ }
    }
    return $pdo;
}

<?php
declare(strict_types=1);
require __DIR__ . '/db.php';
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');
header('X-Content-Type-Options: nosniff');

function uit(array $d, int $code = 200): never
{
    http_response_code($code);
    echo json_encode($d, JSON_UNESCAPED_UNICODE);
    exit;
}
function nette_naam(mixed $n): string
{
    $n = is_string($n) ? $n : '';
    $n = trim(preg_replace('/[^\p{L}\p{N} _-]+/u', '', $n) ?? '');
    $n = mb_substr(preg_replace('/\s+/u', ' ', $n), 0, 14);
    $plat = strtr(mb_strtolower(preg_replace('/[\s_-]+/u', '', $n)), ['0' => 'o', '1' => 'i', '3' => 'e', '4' => 'a', '5' => 's']);
    foreach (['kanker', 'tering', 'tyfus', 'hoer', 'neuk', 'nigg', 'neger', 'fuck', 'shit', 'bitch', 'hitler', 'nazi', 'porn', 'penis', 'vagina', 'slet', 'mongool', 'flikker', 'cunt', 'rape'] as $w) {
        if (str_contains($plat, $w)) return 'Speler';
    }
    return $n === '' ? 'Speler' : $n;
}
function getal(mixed $v, int $min, int $max): int
{
    if (!is_int($v) && !is_float($v)) uit(['fout' => 'ongeldig'], 400);
    return (int) max($min, min($max, round((float) $v)));
}
function rang(PDO $db, string $dag, string $speler): ?array
{
    $q = $db->prepare('SELECT dm, ms FROM run WHERE dag=? AND speler=?');
    $q->execute([$dag, $speler]);
    if (!$r = $q->fetch()) return null;
    $q = $db->prepare('SELECT COUNT(*) FROM run WHERE dag=? AND (dm>? OR (dm=? AND ms<?))');
    $q->execute([$dag, $r['dm'], $r['dm'], $r['ms']]);
    return ['plek' => 1 + (int) $q->fetchColumn(), 'dm' => $r['dm']];
}
function lijst(PDO $db, string $dag, string $speler): array
{
    $q = $db->prepare('SELECT speler, naam, dm, ms, kleur FROM run WHERE dag=? ORDER BY dm DESC, ms LIMIT 50');
    $q->execute([$dag]);
    return array_map(fn($r) => ['naam' => $r['naam'], 'dm' => $r['dm'], 'ms' => $r['ms'], 'kleur' => $r['kleur'], 'ik' => hash_equals($r['speler'], $speler)], $q->fetchAll());
}

try {
    $db = db();
    $dag = date('Y-m-d');
    $spel = ($_GET['spel'] ?? '') === 'stuiter' ? 'stuiter' : 'versteen';
    $vak = $dag . ($spel === 'stuiter' ? 's' : ''); // elke game een eigen ranglijst per dag
    $actie = $_GET['a'] ?? '';
    $sleutel = $_SERVER['HTTP_X_SPELER'] ?? '';
    $speler = preg_match('/^[a-f0-9]{32}$/', $sleutel) ? hash('sha256', $sleutel) : '';

    if ($actie === 'dag') {
        $q = $db->prepare('SELECT naam, kleur, dm, pad FROM run WHERE dag=? AND speler<>? AND pad IS NOT NULL ORDER BY dm DESC, ms LIMIT 4');
        $q->execute([$vak, $speler]);
        $geesten = array_map(fn($r) => ['naam' => $r['naam'], 'kleur' => $r['kleur'], 'dm' => $r['dm'], 'pad' => json_decode($r['pad'])], $q->fetchAll());
        // Beelden: nieuwste eerst, met wat afstand ertussen
        $q = $db->prepare('SELECT naam, x, y, z, stijl FROM beeld WHERE dag=? ORDER BY id DESC LIMIT 500');
        $q->execute([$vak]);
        $beelden = [];
        foreach ($q as $b) {
            foreach ($beelden as $a) {
                if (($a['x'] - $b['x']) ** 2 + ($a['y'] - $b['y']) ** 2 + ($a['z'] - $b['z']) ** 2 < 45 ** 2) continue 2;
            }
            $beelden[] = $b;
            if (count($beelden) >= 50) break;
        }
        uit(['dag' => $dag, 'seed' => (int) date('Ymd'), 'lijst' => lijst($db, $vak, $speler), 'ik' => rang($db, $vak, $speler), 'geesten' => $geesten, 'beelden' => $beelden]);
    }

    if ($actie === 'run' && $_SERVER['REQUEST_METHOD'] === 'POST') {
        if ($speler === '') uit(['fout' => 'geen speler'], 400);
        $wie = hash('sha256', ($_SERVER['REMOTE_ADDR'] ?? '') . $dag);
        $min = intdiv(time(), 60);
        $db->prepare('INSERT INTO rem VALUES (?,?,1) ON CONFLICT(wie,minuut) DO UPDATE SET n=n+1')->execute([$wie, $min]);
        $q = $db->prepare('SELECT n FROM rem WHERE wie=? AND minuut=?');
        $q->execute([$wie, $min]);
        if ((int) $q->fetchColumn() > 60) uit(['fout' => 'te snel'], 429);

        $ruw = file_get_contents('php://input', false, null, 0, 200001);
        if (strlen($ruw) > 200000) uit(['fout' => 'te groot'], 413);
        $in = json_decode($ruw, true);
        if (!is_array($in)) uit(['fout' => 'ongeldig'], 400);
        // Een run die over middernacht heen ging hoort bij een andere toren
        if (($in['dag'] ?? '') !== $dag) uit(['fout' => 'andere dag', 'dag' => $dag], 409);
        $dm = getal($in['dm'] ?? null, 0, 100000);
        $ms = getal($in['ms'] ?? null, 0, 7200000);
        $kleur = getal($in['kleur'] ?? 0, 0, 50);
        $naam = nette_naam($in['naam'] ?? '');
        if ($dm > 200 + $ms / 1000 * ($spel === 'stuiter' ? 130 : 45)) uit(['fout' => 'onmogelijk'], 422);

        $pad = [];
        foreach (array_slice(is_array($in['pad'] ?? null) ? $in['pad'] : [], 0, 12000) as $v) $pad[] = getal($v, -100000, 100000);
        $pad = array_slice($pad, 0, intdiv(count($pad), 3) * 3);

        $db->beginTransaction();
        $db->prepare('INSERT INTO run (dag,speler,naam,dm,ms,kleur,pad,om) VALUES (?,?,?,?,?,?,?,?)
            ON CONFLICT(dag,speler) DO UPDATE SET naam=excluded.naam, dm=excluded.dm, ms=excluded.ms, kleur=excluded.kleur, pad=excluded.pad, om=excluded.om
            WHERE excluded.dm > run.dm OR (excluded.dm = run.dm AND excluded.ms < run.ms)')
            ->execute([$vak, $speler, $naam, $dm, $ms, $kleur, $pad ? json_encode($pad) : null, time()]);
        $q = $db->prepare('INSERT INTO beeld (dag,speler,naam,x,y,z,stijl) VALUES (?,?,?,?,?,?,?)');
        foreach (array_slice(is_array($in['beelden'] ?? null) ? $in['beelden'] : [], -6) as $b) {
            if (!is_array($b) || count($b) < 3) continue;
            [$x, $y, $z] = [getal($b[0] ?? null, -200, 200), getal($b[1] ?? null, 0, 100000), getal($b[2] ?? null, -200, 200)];
            $r = hypot($x, $z);
            if ($r < 62 || $r > 180 || $y < 60 || $y > $dm + 150) continue;
            $q->execute([$vak, $speler, $naam, $x, $y, $z, getal($b[3] ?? 0, 0, 30)]);
        }
        $db->commit();
        if (random_int(1, 50) === 1) {
            $oud = date('Y-m-d', time() - 14 * 86400);
            $db->prepare('UPDATE run SET pad=NULL WHERE dag<?')->execute([$oud]);
            $db->prepare('DELETE FROM beeld WHERE dag<?')->execute([$oud]);
            $db->prepare('DELETE FROM rem WHERE minuut<?')->execute([$min - 5]);
        }
        uit(['ik' => rang($db, $vak, $speler), 'lijst' => lijst($db, $vak, $speler)]);
    }
    uit(['fout' => 'onbekend'], 404);
} catch (Throwable $e) {
    error_log('versteen: ' . $e->getMessage());
    uit(['fout' => 'server'], 500);
}

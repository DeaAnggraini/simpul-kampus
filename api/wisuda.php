<?php
require __DIR__ . '/koneksi.php';
$saya = penggunaDariToken();
$pdo = db();
$me = (int) $saya['id'];
$metode = $_SERVER['REQUEST_METHOD'];

if ($saya['peran'] === 'admin') {
    if ($metode === 'GET') {
        kirim(200, ['data' => $pdo->query(
            'SELECT w.mahasiswa_id, p.nama, p.nomor_induk AS nim, w.status, w.catatan, w.dibuat
             FROM wisuda w JOIN pengguna p ON p.id = w.mahasiswa_id
             ORDER BY FIELD(w.status, "diajukan", "valid", "ditolak"), w.dibuat'
        )->fetchAll()]);
    }
    if ($metode !== 'POST') kirim(405, ['pesan' => 'Gunakan metode POST.']);
    $in = bacaJson();
    $status = $in['status'] ?? '';
    if (!in_array($status, ['valid', 'ditolak'], true)) kirim(422, ['pesan' => 'Status tidak valid.']);
    $catatan = mb_substr(trim((string) ($in['catatan'] ?? '')), 0, 255) ?: null;
    $q = $pdo->prepare("UPDATE wisuda SET status = ?, catatan = ?, divalidasi = NOW() WHERE mahasiswa_id = ? AND status = 'diajukan'");
    $q->execute([$status, $catatan, (int) ($in['mahasiswa_id'] ?? 0)]);
    if ($q->rowCount() === 0) kirim(404, ['pesan' => 'Pendaftaran tidak ditemukan.']);
    kirim(200, ['pesan' => 'Validasi tersimpan.']);
}
if ($saya['peran'] !== 'mahasiswa') kirim(403, ['pesan' => 'Khusus mahasiswa.']);

function syarat(PDO $pdo, int $me): array
{
    $q = $pdo->prepare('SELECT pr.sks_lulus FROM mahasiswa m JOIN prodi pr ON pr.id = m.prodi_id WHERE m.pengguna_id = ?');
    $q->execute([$me]);
    $target = (int) $q->fetchColumn();

    $q = $pdo->prepare(
        'SELECT k.matakuliah_id AS mk, m.sks, r.nilai_huruf AS n
         FROM krs r JOIN kelas k ON k.id = r.kelas_id JOIN matakuliah m ON m.id = k.matakuliah_id
         WHERE r.mahasiswa_id = ? AND r.nilai_huruf IS NOT NULL'
    );
    $q->execute([$me]);
    $bobot = ['A' => 4, 'B' => 3, 'C' => 2, 'D' => 1, 'E' => 0];
    $sks = 0;
    $mutu = 0;
    $lulus = [];
    foreach ($q->fetchAll() as $b) {
        $sks += (int) $b['sks'];
        $mutu += (int) $b['sks'] * ($bobot[$b['n']] ?? 0);
        if ($b['n'] <= 'C') $lulus[(int) $b['mk']] = (int) $b['sks']; // A, B, C dianggap lulus
    }
    $sksLulus = array_sum($lulus);
    $ipk = $sks > 0 ? round($mutu / $sks, 2) : 0.0;

    $q = $pdo->prepare("SELECT COUNT(*) FROM tagihan WHERE mahasiswa_id = ? AND status = 'belum'");
    $q->execute([$me]);
    $tagihan = (int) $q->fetchColumn();
    $q = $pdo->prepare('SELECT COUNT(*) FROM peminjaman WHERE mahasiswa_id = ? AND dikembalikan IS NULL');
    $q->execute([$me]);
    $buku = (int) $q->fetchColumn();

    return [
        ['nama' => "SKS lulus minimal $target", 'ok' => $sksLulus >= $target, 'detail' => "$sksLulus dari $target SKS"],
        ['nama' => 'IPK minimal 2,00', 'ok' => $ipk >= 2.0, 'detail' => 'IPK ' . number_format($ipk, 2, ',', '.')],
        ['nama' => 'Tidak ada tagihan belum lunas', 'ok' => $tagihan === 0, 'detail' => "$tagihan tagihan belum lunas"],
        ['nama' => 'Tidak ada buku belum dikembalikan', 'ok' => $buku === 0, 'detail' => "$buku buku belum dikembalikan"],
    ];
}

$syarat = syarat($pdo, $me);
$memenuhi = !in_array(false, array_column($syarat, 'ok'), true);

if ($metode === 'GET') {
    $q = $pdo->prepare('SELECT status, catatan, dibuat FROM wisuda WHERE mahasiswa_id = ?');
    $q->execute([$me]);
    kirim(200, ['syarat' => $syarat, 'memenuhi' => $memenuhi, 'pendaftaran' => $q->fetch() ?: null]);
}

if ($metode !== 'POST') kirim(405, ['pesan' => 'Metode tidak didukung.']);
if (!$memenuhi) kirim(422, ['pesan' => 'Syarat wisuda belum terpenuhi.']);
$q = $pdo->prepare("SELECT status FROM wisuda WHERE mahasiswa_id = ?");
$q->execute([$me]);
$ada = $q->fetchColumn();
if ($ada === 'diajukan' || $ada === 'valid') kirim(409, ['pesan' => 'Anda sudah terdaftar.']);
$pdo->prepare(
    "INSERT INTO wisuda (mahasiswa_id) VALUES (?)
     ON DUPLICATE KEY UPDATE status = 'diajukan', catatan = NULL, dibuat = NOW(), divalidasi = NULL"
)->execute([$me]);
kirim(200, ['pesan' => 'Pendaftaran wisuda terkirim.']);
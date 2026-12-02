<?php
require __DIR__ . '/koneksi.php';
$saya = penggunaDariToken();
if ($saya['peran'] !== 'mahasiswa') kirim(403, ['pesan' => 'Khusus mahasiswa.']);
$pdo = db();
$me = (int) $saya['id'];

$ta = $pdo->query('SELECT id, nama, semester FROM tahun_akademik WHERE aktif = 1 LIMIT 1')->fetch();
if (!$ta) kirim(409, ['pesan' => 'Belum ada tahun akademik aktif.']);

$q = $pdo->prepare(
    'SELECT COUNT(*) FROM krs r JOIN kelas k ON k.id = r.kelas_id
     WHERE r.mahasiswa_id = ? AND k.tahun_akademik_id = ?'
);
$q->execute([$me, $ta['id']]);
$aktif = (int) $q->fetchColumn() > 0; // aktif = sudah mengisi KRS semester ini

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!$aktif) kirim(422, ['pesan' => 'Surat hanya dapat dibuat bila Anda memiliki KRS semester aktif.']);
    $keperluan = trim((string) (bacaJson()['keperluan'] ?? ''));
    if ($keperluan === '' || mb_strlen($keperluan) > 150) {
        kirim(422, ['pesan' => 'Keperluan wajib diisi, maksimal 150 karakter.']);
    }
    // shortcut: tidak ada batas jumlah surat per hari; tambahkan bila perlu
    $pdo->beginTransaction();
    $pdo->prepare('INSERT INTO surat (mahasiswa_id, tahun_akademik_id, keperluan) VALUES (?, ?, ?)')
        ->execute([$me, $ta['id'], $keperluan]);
    $id = (int) $pdo->lastInsertId();
    $pdo->prepare('UPDATE surat SET nomor = ? WHERE id = ?')
        ->execute([sprintf('%03d/SA/SIMPUL/%d', $id, (int) date('Y')), $id]);
    $pdo->commit();
    kirim(200, ['pesan' => 'Surat diterbitkan.']);
}

$q = $pdo->prepare(
    'SELECT s.id, s.nomor, s.keperluan, s.dibuat, t.nama AS tahun, t.semester
     FROM surat s JOIN tahun_akademik t ON t.id = s.tahun_akademik_id
     WHERE s.mahasiswa_id = ? ORDER BY s.id DESC LIMIT 50'
);
$q->execute([$me]);
$daftar = $q->fetchAll();
foreach ($daftar as &$d) {
    $d['periode'] = $d['tahun'] . ' ' . ucfirst($d['semester']);
    unset($d['tahun'], $d['semester']);
}
unset($d);
kirim(200, ['aktif' => $aktif, 'data' => $daftar]);
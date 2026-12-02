<?php
require __DIR__ . '/koneksi.php';
$saya = penggunaDariToken();
if ($saya['peran'] !== 'mahasiswa') kirim(403, ['pesan' => 'Khusus mahasiswa.']);
$pdo = db();

$q = $pdo->prepare(
    'SELECT m.kurikulum_id, kr.nama FROM mahasiswa m
     JOIN kurikulum kr ON kr.id = m.kurikulum_id WHERE m.pengguna_id = ?'
);
$q->execute([$saya['id']]);
$kur = $q->fetch();
if (!$kur) kirim(409, ['pesan' => 'Data mahasiswa tidak lengkap.']);

// Semua percobaan mahasiswa per mata kuliah (nilai null = sedang diambil)
$q = $pdo->prepare(
    'SELECT k.matakuliah_id AS mk_id, r.nilai_huruf
     FROM krs r JOIN kelas k ON k.id = r.kelas_id WHERE r.mahasiswa_id = ?'
);
$q->execute([$saya['id']]);
$percobaan = [];
foreach ($q->fetchAll() as $b) $percobaan[(int) $b['mk_id']][] = $b['nilai_huruf'];

$q = $pdo->prepare(
    'SELECT km.semester_ke, mk.id, mk.kode, mk.nama, mk.sks
     FROM kurikulum_matakuliah km JOIN matakuliah mk ON mk.id = km.matakuliah_id
     WHERE km.kurikulum_id = ? ORDER BY km.semester_ke, mk.kode'
);
$q->execute([$kur['kurikulum_id']]);

$semua = [];
$total = 0;
$lulus = 0;
foreach ($q->fetchAll() as $b) {
    $n = $percobaan[(int) $b['id']] ?? [];
    $bernilai = array_values(array_filter($n, fn ($x) => $x !== null));
    $terbaik = $bernilai ? min($bernilai) : null; // 'A' < 'B' < ... < 'E'
    $status = 'belum';
    if ($terbaik !== null && $terbaik <= 'C') $status = 'lulus';
    elseif (count($bernilai) < count($n)) $status = 'diambil';
    elseif ($terbaik !== null) $status = 'mengulang';

    $sks = (int) $b['sks'];
    $total += $sks;
    if ($status === 'lulus') $lulus += $sks;
    $ke = (int) $b['semester_ke'];
    $semua[$ke]['semester_ke'] = $ke;
    $semua[$ke]['matakuliah'][] = [
        'kode' => $b['kode'], 'nama' => $b['nama'], 'sks' => $sks,
        'status' => $status, 'nilai' => $terbaik,
    ];
}
kirim(200, [
    'kurikulum' => $kur['nama'], 'total_sks' => $total, 'sks_lulus' => $lulus,
    'data' => array_values($semua),
]);
<?php
require __DIR__ . '/koneksi.php';
$saya = penggunaDariToken();
if ($saya['peran'] !== 'mahasiswa') kirim(403, ['pesan' => 'Khusus mahasiswa.']);

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $b      = bacaJson();
    $nama   = trim((string)($b['nama'] ?? ''));
    $hp     = trim((string)($b['no_hp'] ?? ''));
    $alamat = trim((string)($b['alamat'] ?? ''));
    if ($nama === '' || mb_strlen($nama) > 100)
        kirim(422, ['pesan' => 'Nama wajib diisi (maksimal 100 karakter).']);
    if ($hp !== '' && !preg_match('/^\+?[0-9]{8,15}$/', $hp))
        kirim(422, ['pesan' => 'Nomor HP tidak valid. Contoh: 081234567890.']);
    if (mb_strlen($alamat) > 255)
        kirim(422, ['pesan' => 'Alamat maksimal 255 karakter.']);

    $pdo = db();
    $pdo->beginTransaction();
    $pdo->prepare('UPDATE pengguna SET nama = ? WHERE id = ?')
        ->execute([$nama, $saya['id']]);
    $pdo->prepare('UPDATE mahasiswa SET no_hp = ?, alamat = ? WHERE pengguna_id = ?')
        ->execute([$hp ?: null, $alamat ?: null, $saya['id']]);
    $pdo->commit();
    kirim(200, ['pesan' => 'Profil diperbarui.']);
}

$q = db()->prepare(
    'SELECT p.nomor_induk AS nim, p.nama, p.email, pr.nama AS prodi,
            f.nama AS fakultas, kr.nama AS kurikulum, m.angkatan, dp.nama AS dosen_pa,
            m.no_hp, m.alamat, m.foto
     FROM mahasiswa m
     JOIN pengguna p ON p.id = m.pengguna_id
     JOIN prodi pr ON pr.id = m.prodi_id
     JOIN fakultas f ON f.id = pr.fakultas_id
     JOIN kurikulum kr ON kr.id = m.kurikulum_id
     LEFT JOIN pengguna dp ON dp.id = m.dosen_pa_id
     WHERE m.pengguna_id = ?'
);
$q->execute([$saya['id']]);
kirim(200, ['data' => $q->fetch()]);
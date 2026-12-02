<?php
require __DIR__ . '/koneksi.php';
$saya = penggunaDariToken();
if ($saya['peran'] !== 'dosen') kirim(403, ['pesan' => 'Khusus dosen.']);

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $b = bacaJson();
    $noHp   = trim((string)($b['no_hp'] ?? ''));
    $alamat = trim((string)($b['alamat'] ?? ''));
    $bidang = trim((string)($b['bidang'] ?? ''));
    if ($noHp !== '' && !preg_match('/^[0-9+][0-9]{7,14}$/', $noHp)) {
        kirim(422, ['pesan' => 'Nomor HP tidak valid (8 sampai 15 angka).']);
    }
    if (mb_strlen($alamat) > 200 || mb_strlen($bidang) > 100) {
        kirim(422, ['pesan' => 'Teks terlalu panjang.']);
    }
    $u = db()->prepare(
        'INSERT INTO dosen_profil (pengguna_id, no_hp, alamat, bidang) VALUES (?, ?, ?, ?)
         ON DUPLICATE KEY UPDATE no_hp = VALUES(no_hp), alamat = VALUES(alamat), bidang = VALUES(bidang)'
    );
    $u->execute([$saya['id'], $noHp ?: null, $alamat ?: null, $bidang ?: null]);
    kirim(200, ['pesan' => 'Profil diperbarui.']);
}

$q = db()->prepare(
    'SELECT p.nomor_induk AS id_dosen, p.nama, p.email, d.nip, d.jabatan, d.bidang,
            d.no_hp, d.alamat, (d.foto IS NOT NULL) AS ada_foto
     FROM pengguna p LEFT JOIN dosen_profil d ON d.pengguna_id = p.id
     WHERE p.id = ?'
);
$q->execute([$saya['id']]);
kirim(200, ['data' => $q->fetch()]);
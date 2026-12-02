<?php
require __DIR__ . '/koneksi.php';
$saya = penggunaDariToken();
$pdo = db();
$me = (int) $saya['id'];
$metode = $_SERVER['REQUEST_METHOD'];

if ($saya['peran'] === 'dosen') {
    if ($metode === 'GET') {
        $q = $pdo->prepare(
            'SELECT s.id, s.judul, s.status, s.dibuat, p.nama AS mahasiswa, p.nomor_induk AS nim
             FROM skripsi s JOIN pengguna p ON p.id = s.mahasiswa_id
             WHERE s.dosen_id = ? ORDER BY s.id DESC'
        );
        $q->execute([$me]);
        $masuk = $q->fetchAll();
        $q = $pdo->prepare(
            'SELECT b.id, b.skripsi_id, b.catatan, b.dibuat, p.nama AS mahasiswa
             FROM bimbingan b
             JOIN skripsi s ON s.id = b.skripsi_id
             JOIN pengguna p ON p.id = s.mahasiswa_id
             WHERE s.dosen_id = ? AND b.tanggapan IS NULL ORDER BY b.id'
        );
        $q->execute([$me]);
        kirim(200, ['masuk' => $masuk, 'menunggu' => $q->fetchAll()]);
    }
    if ($metode !== 'POST') kirim(405, ['pesan' => 'Metode tidak didukung.']);
    $in = bacaJson();
    $aksi = $in['aksi'] ?? '';
    if ($aksi === 'putuskan') {
        $status = $in['status'] ?? '';
        if (!in_array($status, ['disetujui', 'ditolak'], true)) kirim(422, ['pesan' => 'Status tidak valid.']);
        $alasan = mb_substr(trim((string) ($in['alasan'] ?? '')), 0, 255) ?: null;
        $q = $pdo->prepare("UPDATE skripsi SET status = ?, alasan = ? WHERE id = ? AND dosen_id = ? AND status = 'diajukan'");
        $q->execute([$status, $alasan, (int) ($in['skripsi_id'] ?? 0), $me]);
        if ($q->rowCount() === 0) kirim(404, ['pesan' => 'Pengajuan tidak ditemukan.']);
        kirim(200, ['pesan' => 'Keputusan tersimpan.']);
    }
    if ($aksi === 'tanggapi') {
        $t = trim((string) ($in['tanggapan'] ?? ''));
        if ($t === '' || mb_strlen($t) > 2000) kirim(422, ['pesan' => 'Tanggapan wajib diisi, maksimal 2000 karakter.']);
        $q = $pdo->prepare(
            'UPDATE bimbingan b JOIN skripsi s ON s.id = b.skripsi_id
             SET b.tanggapan = ?, b.ditanggapi = NOW() WHERE b.id = ? AND s.dosen_id = ?'
        );
        $q->execute([$t, (int) ($in['bimbingan_id'] ?? 0), $me]);
        if ($q->rowCount() === 0) kirim(404, ['pesan' => 'Catatan tidak ditemukan.']);
        kirim(200, ['pesan' => 'Tanggapan tersimpan.']);
    }
    kirim(422, ['pesan' => 'Aksi tidak dikenal.']);
}

if ($saya['peran'] !== 'mahasiswa') kirim(403, ['pesan' => 'Khusus mahasiswa dan dosen.']);

if ($metode === 'GET') {
    $q = $pdo->prepare(
        'SELECT s.id, s.judul, s.status, s.alasan, s.dibuat, p.nama AS dosen
         FROM skripsi s JOIN pengguna p ON p.id = s.dosen_id
         WHERE s.mahasiswa_id = ? ORDER BY s.id DESC LIMIT 1'
    );
    $q->execute([$me]);
    $s = $q->fetch() ?: null;
    if ($s) {
        $q = $pdo->prepare('SELECT id, catatan, tanggapan, dibuat FROM bimbingan WHERE skripsi_id = ? ORDER BY id DESC');
        $q->execute([$s['id']]);
        $s['bimbingan'] = $q->fetchAll();
    }
    $dosen = $pdo->query("SELECT id, nama FROM pengguna WHERE peran = 'dosen' ORDER BY nama")->fetchAll();
    kirim(200, ['skripsi' => $s, 'dosen' => $dosen]);
}

if ($metode !== 'POST') kirim(405, ['pesan' => 'Metode tidak didukung.']);
$in = bacaJson();
$aksi = $in['aksi'] ?? '';

if ($aksi === 'ajukan') {
    $judul = trim((string) ($in['judul'] ?? ''));
    if ($judul === '' || mb_strlen($judul) > 200) kirim(422, ['pesan' => 'Judul wajib diisi, maksimal 200 karakter.']);
    $dosenId = (int) ($in['dosen_id'] ?? 0);
    $q = $pdo->prepare("SELECT COUNT(*) FROM pengguna WHERE id = ? AND peran = 'dosen'");
    $q->execute([$dosenId]);
    if ((int) $q->fetchColumn() === 0) kirim(422, ['pesan' => 'Dosen pembimbing tidak valid.']);
    $q = $pdo->prepare("SELECT COUNT(*) FROM skripsi WHERE mahasiswa_id = ? AND status IN ('diajukan','disetujui')");
    $q->execute([$me]);
    if ((int) $q->fetchColumn() > 0) kirim(409, ['pesan' => 'Anda sudah memiliki pengajuan yang masih berjalan.']);
    // shortcut: syarat minimal SKS untuk skripsi belum diperiksa; tambahkan seperti pada wisuda.php bila kampus mewajibkan
    $pdo->prepare('INSERT INTO skripsi (mahasiswa_id, dosen_id, judul) VALUES (?, ?, ?)')
        ->execute([$me, $dosenId, $judul]);
    kirim(200, ['pesan' => 'Pengajuan terkirim.']);
}

if ($aksi === 'catat') {
    $catatan = trim((string) ($in['catatan'] ?? ''));
    if ($catatan === '' || mb_strlen($catatan) > 2000) kirim(422, ['pesan' => 'Catatan wajib diisi, maksimal 2000 karakter.']);
    $q = $pdo->prepare("SELECT id FROM skripsi WHERE mahasiswa_id = ? AND status = 'disetujui' ORDER BY id DESC LIMIT 1");
    $q->execute([$me]);
    $id = $q->fetchColumn();
    if (!$id) kirim(409, ['pesan' => 'Bimbingan dapat dicatat setelah pengajuan disetujui.']);
    $pdo->prepare('INSERT INTO bimbingan (skripsi_id, catatan) VALUES (?, ?)')->execute([$id, $catatan]);
    kirim(200, ['pesan' => 'Catatan bimbingan terkirim.']);
}
kirim(422, ['pesan' => 'Aksi tidak dikenal.']);
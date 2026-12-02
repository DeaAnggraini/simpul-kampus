#!/usr/bin/env bash
# Uji API tahap 1-3 + 4. Pemakaian: bash uji/uji_tahap3.sh http://localhost/simpul_kampus/api
# Variabel opsional: SANDI SANDI_DOSEN SANDI_ADMIN NIM_MHS NIM_DOSEN NIM_ADMIN DOSEN_ID KELAS_DOSEN TUGAS_ID
B="${1:?Beri alamat API, contoh: http://localhost/simpul_kampus/api}"
SANDI="${SANDI:-rahasia123}"
SANDI_DOSEN="${SANDI_DOSEN:-$SANDI}"
SANDI_ADMIN="${SANDI_ADMIN:-$SANDI}"
NIM_MHS="${NIM_MHS:-4240000001}"; NIM_DOSEN="${NIM_DOSEN:-D001}"; NIM_ADMIN="${NIM_ADMIN:-A001}"
KELAS_DOSEN="${KELAS_DOSEN:-1}"   # id kelas yang DIAMPU dosen di atas
TUGAS_ID="${TUGAS_ID:-1}"         # id tugas pada kelas tersebut
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
lulus=0; gagal=0

cek() { # nama, kode_yang_diharapkan (boleh "200|422"), kode_asli
  if [[ "$3" =~ ^($2)$ ]]; then echo "LULUS  $1"; lulus=$((lulus+1))
  else echo "GAGAL  $1 (harap $2, dapat $3)"; gagal=$((gagal+1)); fi
}
req() { # token metode jalur [opsi curl...]  -> kode HTTP; badan di $T/b
  local t=$1 m=$2 j=$3; shift 3
  local h=(); [ -n "$t" ] && h=(-H "Authorization: Bearer $t")
  curl -s -o "$T/b" -w '%{http_code}' -X "$m" "$B/$j" "${h[@]}" "$@"
}
jpost() { req "$1" POST "$2" -H "Content-Type: application/json" -d "$3"; }
masuk() { # nim sandi -> token
  curl -s -X POST "$B/masuk.php" -H "Content-Type: application/json" \
    -d "{\"nim\":\"$1\",\"sandi\":\"$2\"}" | grep -o '"token":"[a-f0-9]\{64\}"' | head -1 | cut -d'"' -f4
}

M=$(masuk "$NIM_MHS" "$SANDI"); D=$(masuk "$NIM_DOSEN" "$SANDI_DOSEN"); A=$(masuk "$NIM_ADMIN" "$SANDI_ADMIN")
if [ -z "$M" ] || [ -z "$D" ] || [ -z "$A" ]; then
  echo "Login gagal (mahasiswa/dosen/admin). Periksa NIM, sandi, dan nama field di masuk.php."; exit 1
fi

printf '%%PDF-1.4\n%%%%EOF\n' > "$T/uji.pdf"
echo "isi teks biasa" > "$T/uji.txt"

echo "== Tanpa token =="
for j in skripsi.php surat.php wisuda.php kalender.php kurikulum.php "materi.php?kelas_id=1"; do
  cek "tanpa token $j" 401 "$(req '' GET "$j")"
done
cek "tanpa token bayar.php" 401 "$(jpost '' bayar.php '{}')"

echo "== Hak akses =="
cek "dosen ke surat.php ditolak" 403 "$(req "$D" GET surat.php)"
cek "dosen ke kurikulum.php ditolak" 403 "$(req "$D" GET kurikulum.php)"
cek "dosen ke wisuda.php ditolak" 403 "$(req "$D" GET wisuda.php)"
cek "admin ke skripsi.php ditolak" 403 "$(req "$A" GET skripsi.php)"
cek "mahasiswa unggah materi ditolak" 403 "$(req "$M" POST materi.php -F kelas_id=$KELAS_DOSEN -F judul=Uji -F "berkas=@$T/uji.pdf")"
cek "mahasiswa hapus materi ditolak" 403 "$(jpost "$M" materi_hapus.php '{"id":1}')"
cek "mahasiswa lihat pengumpulan ditolak" 403 "$(req "$M" GET "pengumpulan_daftar.php?tugas_id=$TUGAS_ID")"
cek "dosen lampirkan berkas tugas ditolak" 403 "$(req "$D" POST pengumpulan_berkas.php -F tugas_id=$TUGAS_ID -F "berkas=@$T/uji.pdf")"

echo "== Validasi dan data tidak ada =="
cek "skripsi judul kosong" 422 "$(jpost "$M" skripsi.php '{"aksi":"ajukan","dosen_id":1,"judul":""}')"
cek "skripsi dosen tidak valid" 422 "$(jpost "$M" skripsi.php '{"aksi":"ajukan","dosen_id":999999,"judul":"Uji"}')"
cek "skripsi aksi tidak dikenal" 422 "$(jpost "$M" skripsi.php '{"aksi":"xyz"}')"
cek "keputusan skripsi status salah" 422 "$(jpost "$D" skripsi.php '{"aksi":"putuskan","status":"mungkin","skripsi_id":1}')"
cek "keputusan skripsi tidak ada" 404 "$(jpost "$D" skripsi.php '{"aksi":"putuskan","status":"disetujui","skripsi_id":999999}')"
cek "surat keperluan kosong" 422 "$(jpost "$M" surat.php '{"keperluan":""}')"
cek "bayar tagihan tidak ada" 404 "$(jpost "$M" bayar.php '{"tagihan_id":999999}')"
cek "materi kelas tidak ada" 404 "$(req "$M" GET 'materi.php?kelas_id=999999')"
cek "unduh materi tidak ada" 404 "$(req "$M" GET 'materi_unduh.php?id=999999')"
cek "hapus materi tidak ada" 404 "$(jpost "$D" materi_hapus.php '{"id":999999}')"
cek "pengumpulan tugas tidak ada" 404 "$(req "$D" GET 'pengumpulan_daftar.php?tugas_id=999999')"
cek "wisuda admin status salah" 422 "$(jpost "$A" wisuda.php '{"mahasiswa_id":1,"status":"mungkin"}')"
cek "wisuda admin pendaftaran tidak ada" 404 "$(jpost "$A" wisuda.php '{"mahasiswa_id":999999,"status":"valid"}')"
cek "materi berkas ekstensi salah" 422 "$(req "$D" POST materi.php -F kelas_id=$KELAS_DOSEN -F judul=Uji -F "berkas=@$T/uji.txt")"
cp "$T/uji.txt" "$T/palsu.pdf"   # teks biasa bernama .pdf
cek "materi isi tidak sesuai ekstensi" 422 "$(req "$D" POST materi.php -F kelas_id=$KELAS_DOSEN -F judul=Uji -F "berkas=@$T/palsu.pdf")"

echo "== Data dasar =="
cek "kalender" 200 "$(req "$M" GET kalender.php)"
cek "kalender berisi data" 1 "$(grep -c '"data":\[{' "$T/b")"
cek "kurikulum" 200 "$(req "$M" GET kurikulum.php)"
cek "kurikulum berisi semester" 1 "$(grep -c '"semester_ke"' "$T/b")"
cek "keuangan memuat nama dan nim" 1 "$(req "$M" GET keuangan.php >/dev/null; grep -c '"nim"' "$T/b")"
cek "daftar surat" 200 "$(req "$M" GET surat.php)"
cek "terbit surat (butuh KRS aktif)" "200|422" "$(jpost "$M" surat.php '{"keperluan":"Uji otomatis"}')"
cek "wisuda: syarat" 200 "$(req "$M" GET wisuda.php)"
cek "wisuda: daftar" "200|409|422" "$(req "$M" POST wisuda.php)"
cek "wisuda admin: daftar pendaftar" 200 "$(req "$A" GET wisuda.php)"

echo "== Alur skripsi =="
req "$M" GET skripsi.php >/dev/null
DOSEN_ID="${DOSEN_ID:-$(sed -n 's/.*"dosen":\[{"id":"\{0,1\}\([0-9]\+\).*/\1/p' "$T/b")}"
cek "skripsi diajukan" "200|409" "$(jpost "$M" skripsi.php "{\"aksi\":\"ajukan\",\"dosen_id\":$DOSEN_ID,\"judul\":\"Judul uji otomatis\"}")"
cek "skripsi ganda ditolak" 409 "$(jpost "$M" skripsi.php "{\"aksi\":\"ajukan\",\"dosen_id\":$DOSEN_ID,\"judul\":\"Ganda\"}")"
cek "dosen melihat pengajuan" 200 "$(req "$D" GET skripsi.php)"
SID=$(sed -n 's/.*"masuk":\[{"id":"\{0,1\}\([0-9]\+\).*/\1/p' "$T/b")
cek "dosen menyetujui" "200|404" "$(jpost "$D" skripsi.php "{\"aksi\":\"putuskan\",\"status\":\"disetujui\",\"skripsi_id\":${SID:-0}}")"
cek "mahasiswa mencatat bimbingan" "200|409" "$(jpost "$M" skripsi.php '{"aksi":"catat","catatan":"Catatan uji otomatis"}')"
req "$D" GET skripsi.php >/dev/null
BID=$(sed -n 's/.*"menunggu":\[{"id":"\{0,1\}\([0-9]\+\).*/\1/p' "$T/b")
if [ -n "$BID" ]; then
  cek "dosen menanggapi" 200 "$(jpost "$D" skripsi.php "{\"aksi\":\"tanggapi\",\"bimbingan_id\":$BID,\"tanggapan\":\"Tanggapan uji\"}")"
fi

echo "== Alur materi =="
cek "dosen unggah materi" 200 "$(req "$D" POST materi.php -F kelas_id=$KELAS_DOSEN -F judul="Materi uji" -F "berkas=@$T/uji.pdf")"
req "$D" GET "materi.php?kelas_id=$KELAS_DOSEN" >/dev/null
MID=$(sed -n 's/.*"data":\[{"id":"\{0,1\}\([0-9]\+\).*/\1/p' "$T/b")
cek "dosen unduh materi" 200 "$(req "$D" GET "materi_unduh.php?id=${MID:-0}")"
cek "isi unduhan adalah PDF" 1 "$(head -c 4 "$T/b" | grep -c '%PDF')"
cek "dosen hapus materi" 200 "$(jpost "$D" materi_hapus.php "{\"id\":${MID:-0}}")"
cek "hapus materi dua kali" 404 "$(jpost "$D" materi_hapus.php "{\"id\":${MID:-0}}")"

echo "== Alur berkas tugas =="
cek "mahasiswa lampirkan berkas tugas" "200|422|404" "$(req "$M" POST pengumpulan_berkas.php -F tugas_id=$TUGAS_ID -F "berkas=@$T/uji.pdf")"
cek "berkas tugas ekstensi salah" "422|404" "$(req "$M" POST pengumpulan_berkas.php -F tugas_id=$TUGAS_ID -F "berkas=@$T/uji.txt")"
cek "dosen melihat pengumpul" "200|404" "$(req "$D" GET "pengumpulan_daftar.php?tugas_id=$TUGAS_ID")"

echo
echo "Lulus $lulus, gagal $gagal"
[ "$gagal" -eq 0 ]
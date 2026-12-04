# analisis-Kemudahan-Penggunaan-dan-Keamanan-terhadap-Minat-Penggunaan-Dompet-Digital
# Kemudahan, Keamanan, dan Promosi: Apa yang Memengaruhi Minat Mahasiswa Teknik Memakai Dompet Digital?

Tugas Proyek Akhir mata kuliah Statistika (Project Based Learning), Kelompok 4.
Tema: perbankan dan dompet digital. Analisis memakai regresi linear berganda di R.

## Anggota kelompok

| [Mutiara kyala tri ahmadi] | [3337260164] |
| [Laila Fitriani] | [3337260160] |
| [Rachel Aulia Ramadhani ] | [3337260167] |
| [Najwa sevtia] | [3337260150] |
| [Shereen Ayu Titis fadila] | [3337260162] |

## Pertanyaan penelitian

Dompet digital sudah dipakai sehari-hari oleh mahasiswa. Kami ingin tahu faktor apa yang paling berkaitan dengan minat memakainya. Ada tiga pertanyaan:

1. Apakah kemudahan penggunaan berpengaruh terhadap minat penggunaan dompet digital?
2. Apakah rasa aman berpengaruh terhadap minat penggunaan dompet digital?
3. Apakah promosi (promo, voucher, poin) berpengaruh terhadap minat penggunaan dompet digital?

Tugas meminta minimal tiga variabel bebas, jadi promosi kami tambahkan sebagai variabel ketiga di samping kemudahan dan keamanan.

## Isi repositori

| File atau folder | Isi |
|---|---|
| `README.md` | Penjelasan proyek (file ini) |
| `[nama file PDF kuesioner]` | Kuesioner yang disebarkan |
| `data_survei_anonim.csv` | Jawaban responden yang dipakai, tanpa email dan tanpa nama |
| `analisis_dompet_digital.R` | Kode analisis lengkap |
| `hasil/` | Tabel (CSV) dan gambar (PNG) yang dihasilkan kode |

Isi folder `hasil/`: `validitas.csv`, `reliabilitas.csv`, `deskriptif.csv`, `korelasi.csv`, `koefisien_regresi.csv`, `evaluasi_rmse.csv`, `aktual_vs_prediksi.png`, `diagnostik_residual.png`, dan `beta_terstandar.png`.

## Data

- Pengumpulan: kuesioner online (Google Form), 25 sampai 30 November 2026.
- Responden yang masuk: 68. Empat orang menjawab bukan mahasiswa aktif Fakultas Teknik Untirta, jadi tidak kami pakai. Responden yang dianalisis: **n = 64**.
- Program studi: Informatika 33 (51,6%), Teknik Mesin 17 (26,6%), Teknik Sipil 6, Statistika 4, Teknik Kimia 2, Teknik Elektro 1, Teknik Metalurgi 1.
- Dompet digital yang paling sering dipakai: DANA 40 (62,5%), GoPay 13, ShopeePay 6, lainnya 5.

## Variabel

| Variabel | Arti | Butir | Bentuk jawaban | Skor yang dipakai |
|---|---|---|---|---|
| X1 | Kemudahan penggunaan | 2 | Likert 1 sampai 5 | Rata-rata butir |
| X2 | Keamanan | 2 | Likert 1 sampai 5 | Rata-rata butir |
| X3 | Promosi | 2 | Likert 1 sampai 5 | Rata-rata butir |
| Y | Minat penggunaan | 3 (dipakai 2) | Ya atau Tidak | Jumlah jawaban "Ya", rentang 0 sampai 2 |

Skala Likert: SS = 5, S = 4, N = 3, TS = 2, STS = 1.

## Metode

- Validitas: korelasi Pearson butir dengan total butir lain dalam variabel yang sama (terkoreksi), taraf 5%.
- Reliabilitas: Cronbach's alpha, batas 0,70. Untuk variabel dengan dua butir, nilainya sama dengan Spearman-Brown.
- Model: regresi linear berganda, `Y ~ X1 + X2 + X3`, diuji dengan uji F, uji t, dan R².
- Asumsi: Shapiro-Wilk (normalitas), RESET (spesifikasi), Breusch-Pagan (ragam galat), Breusch-Godfrey dan Durbin-Watson (autokorelasi), VIF (multikolinearitas).
- Pembanding tambahan: galat baku robust HC3 dan korelasi Spearman.
- Evaluasi prediksi: setiap baris ke-5 menjadi data uji (12 data), sisanya data latih (52 data), lalu dihitung RMSE. Pemisahan ini tidak memakai bilangan acak, jadi hasilnya sama di komputer mana pun. Kami juga menghitung RMSE leave-one-out karena data uji kecil.
- Perangkat: R versi [isi hasil `R.version.string`], paket `lmtest`, `car`, `sandwich`, dan `readxl` bila data dibaca dari file Excel.

## Hasil

### Validitas dan reliabilitas

- Delapan dari sembilan butir valid (r terkoreksi 0,52 sampai 0,76; r tabel 0,246 untuk n = 64).
- Butir minat nomor 10 (tertarik mencoba fitur lain) tidak valid (r = 0,20; p = 0,114), sehingga dibuang. Skor minat dihitung dari butir 8 dan 9.
- Cronbach's alpha: kemudahan 0,846; keamanan 0,684; promosi 0,865; minat 0,839. Alpha keamanan sedikit di bawah batas 0,70.

### Gambaran data

| Variabel | Rata-rata | SD |
|---|---|---|
| Kemudahan (X1, skala 1 sampai 5) | 4,32 | 0,80 |
| Keamanan (X2, skala 1 sampai 5) | 4,09 | 0,81 |
| Promosi (X3, skala 1 sampai 5) | 3,79 | 0,92 |
| Minat (Y, skor 0 sampai 2) | 1,67 | 0,69 |

Sebanyak 51 dari 64 responden mendapat skor minat tertinggi (2), 5 responden skor 1, dan 8 responden skor 0.

### Regresi linear berganda (n = 64)

Model signifikan secara simultan: *F*(3, 60) = 6,16; *p* = 0,001; *R*² = 0,236; *R*² adj. = 0,197.

| Variabel | *B* | *SE* | *t* | *p* | Beta |
|---|---|---|---|---|---|
| Konstanta | 1,089 | 0,456 | 2,39 | 0,020* | |
| Kemudahan (X1) | 0,097 | 0,132 | 0,73 | 0,466 | 0,113 |
| Keamanan (X2) | −0,407 | 0,156 | −2,62 | 0,011* | −0,475 |
| Promosi (X3) | 0,483 | 0,117 | 4,14 | < 0,001*** | 0,643 |

Variabel dependen: skor minat (0 sampai 2). \*p < 0,05; \*\*\*p < 0,001.

- Promosi berpengaruh positif. Tiap kenaikan 1 poin skor promosi berkaitan dengan kenaikan skor minat sebesar 0,483.
- Kemudahan tidak berpengaruh signifikan.
- Keamanan berpengaruh negatif, tetapi tanda ini perlu dibaca hati-hati. Korelasi sederhana keamanan dengan minat hampir nol (*r* = 0,04), sedangkan keamanan berkorelasi tinggi dengan promosi (*r* = 0,69) dan kemudahan (*r* = 0,68). Tanda negatif muncul setelah promosi ikut dikendalikan di model. Kami membacanya sebagai hubungan statistik antarvariabel, bukan bahwa rasa aman menurunkan minat.
- Galat baku robust (HC3) dan korelasi Spearman memberi kesimpulan yang sama: promosi signifikan, kemudahan tidak, dan keamanan signifikan di model berganda saja.

### Uji asumsi

| Uji | Hasil | Keputusan |
|---|---|---|
| Shapiro-Wilk | *W* = 0,834; *p* < 0,001 | Normalitas galat tidak terpenuhi |
| RESET | *F* = 0,52; *p* = 0,597 | Terpenuhi |
| Breusch-Pagan | LM = 5,27; *p* = 0,153 | Terpenuhi |
| Breusch-Godfrey | LM = 0,05; *p* = 0,829 | Terpenuhi |
| Durbin-Watson | 1,94 | Terpenuhi |
| VIF | 1,86 (X1); 2,58 (X2); 1,90 (X3) | Terpenuhi |

Tidak ada pencilan (|residual studentized| terbesar 2,83; jarak Cook terbesar 0,132).

### Evaluasi prediksi

| Ukuran | Nilai |
|---|---|
| RMSE data uji (latih 52, uji 12) | 0,708 |
| MAE data uji | 0,560 |
| RMSE pembanding (menebak rata-rata) | 0,891 |
| RMSE leave-one-out (n = 64) | 0,638 |

Model memprediksi skor minat lebih baik daripada menebak rata-rata, dengan selisih rata-rata sekitar 0,6 sampai 0,7 poin pada rentang 0 sampai 2.

## Keterbatasan

1. Sampel tidak merata: separuh lebih responden dari Informatika, sehingga hasil belum tentu berlaku untuk semua mahasiswa Teknik.
2. Skor minat hanya terdiri dari dua butir Ya/Tidak dan menumpuk di nilai tertinggi (51 dari 64 responden). Akibatnya normalitas galat tidak terpenuhi dan sebaran Y terbatas. Hasil regresi sebaiknya dibaca sebagai gambaran, bukan angka yang pasti.
3. Tiap variabel bebas hanya diukur dengan dua butir. Alpha keamanan (0,684) sedikit di bawah batas 0,70.
4. Satu butir minat tidak valid dan dibuang, sehingga cakupan konsep minat menyempit.
5. Data berasal dari persepsi responden pada satu waktu, jadi yang ditemukan adalah hubungan, bukan sebab-akibat.
6. Kemudahan, keamanan, dan promosi berkorelasi cukup tinggi satu sama lain, sehingga tanda dan besar koefisien tiap variabel bisa bergeser bila model berubah.
7. Skor rata-rata butir Likert diperlakukan sebagai data interval. Ini praktik yang umum, tetapi tetap sebuah asumsi.
8. Semua variabel diisi oleh responden yang sama dalam satu kuesioner, sehingga sebagian hubungan bisa muncul karena cara menjawab.
9. Responden dijaring lewat penyebaran form, bukan pengambilan sampel acak.
10. Data uji hanya 12 responden, jadi RMSE data uji kurang stabil.

## Cara mengulang analisis

1. Unduh seluruh isi repositori ke satu folder.
2. Pasang paket sekali saja: `install.packages(c("lmtest", "car", "sandwich"))`.
3. Di R: `setwd("folder tempat file berada")`.
4. Jalankan `source("analisis_dompet_digital.R", echo = TRUE)`.

File mentah dari Google Form tidak kami unggah. Bila file mentah tidak ditemukan, skrip otomatis membaca `data_survei_anonim.csv`, dan hasilnya sama dengan yang tertulis di atas.

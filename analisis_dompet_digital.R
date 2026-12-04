# =====================================================================
# Pengaruh kemudahan penggunaan, keamanan, dan promosi terhadap minat
# penggunaan dompet digital pada mahasiswa Fakultas Teknik Untirta
# Kelompok 4 | Statistika
#
# Y  = Minat penggunaan     (Y1..Y3, jawaban Ya/Tidak)
# X1 = Kemudahan penggunaan (X1_1..X1_2, skala Likert 1-5)
# X2 = Keamanan             (X2_1..X2_2, skala Likert 1-5)
# X3 = Promosi              (X3_1..X3_2, skala Likert 1-5)
#
# Cara pakai:
#   1. Taruh file respons dari Google Form di folder yang sama dengan skrip ini.
#      Disarankan CSV. Kalau file Excel (.xlsx), install dulu readxl.
#      (Kalau file mentah tidak ada, skrip memakai data_survei_anonim.csv.)
#   2. Ganti isi FILE di bawah dengan nama file Anda (di dalam skrip, bukan konsol).
#   3. install.packages(c("lmtest", "car", "sandwich"))   # sekali saja
#   4. setwd("C:/folder/anda")  lalu  source("analisis_dompet_digital.R", echo = TRUE)
# =====================================================================

library(lmtest)
library(car)
library(sandwich)

FILE  <- "DataKuesionerKel4.xlsx"
ALPHA <- 0.05
dir.create("hasil", showWarnings = FALSE)

if (file.exists(FILE)) {
  # Jalur 1: data mentah dari Google Form
  raw <- if (grepl("\\.xlsx?$", FILE, ignore.case = TRUE)) {
    as.data.frame(readxl::read_excel(FILE))
  } else {
    read.csv(FILE, check.names = FALSE, stringsAsFactors = FALSE)
  }
  names(raw) <- trimws(names(raw))
  cat("Baris awal:", nrow(raw), "\n")
  
  # ---------- 1. Siapkan data ----------
  cari <- function(pola) {
    i <- grep(pola, names(raw), ignore.case = TRUE)
    if (length(i) != 1)
      stop("Kolom untuk pola '", pola, "' ditemukan ", length(i),
           " kali (harus tepat 1). Cek teks pertanyaan di form.")
    raw[[i]]
  }
  
  # Skala Likert: boleh berupa angka, singkatan (SS, S, N, TS, STS), atau teks lengkap
  label <- c("sangat tidak setuju" = 1, "sts" = 1, "tidak setuju" = 2, "ts" = 2,
             "netral" = 3, "n" = 3, "setuju" = 4, "s" = 4,
             "sangat setuju" = 5, "ss" = 5)
  lik <- function(x) {
    if (is.numeric(x)) return(x)
    y <- suppressWarnings(as.numeric(x))
    if (!anyNA(y)) return(y)
    unname(label[tolower(trimws(x))])
  }
  # Ya/Tidak menjadi 1/0; nilai lain dihentikan agar salah ketik tidak lolos diam-diam
  yt <- function(x) {
    if (is.numeric(x)) return(x)
    z <- tolower(trimws(x))
    if (!all(z %in% c("ya", "tidak"))) stop("Ada jawaban selain Ya/Tidak pada butir minat.")
    as.integer(z == "ya")
  }
  
  # ---------- Saring baris sebelum dibaca ----------
  # Hanya mahasiswa aktif Fakultas Teknik Untirta
  ia <- grep("mahasiswa aktif", names(raw), ignore.case = TRUE)
  if (length(ia) == 1) {
    cat("Bukan mahasiswa aktif FT Untirta (dikeluarkan):",
        sum(tolower(trimws(raw[[ia]])) != "ya"), "\n")
    raw <- raw[tolower(trimws(raw[[ia]])) == "ya", ]
  }
  # Email (bila dikumpulkan): buang jawaban ganda, ambil yang terakhir
  ie <- grep("^Email", names(raw), ignore.case = TRUE)
  if (length(ie) == 1) raw <- raw[!duplicated(tolower(trimws(raw[[ie]])), fromLast = TRUE), ]
  
  # Rapikan penulisan prodi dan dompet digital
  rapikan <- function(x, peta) {
    k <- tolower(trimws(x))
    unname(ifelse(k %in% names(peta), peta[k], trimws(x)))
  }
  peta_prodi  <- c("statiska" = "Statistika", "statistika" = "Statistika",
                   "teknik kima" = "Teknik Kimia", "teknik kimia" = "Teknik Kimia",
                   "teknik mesin" = "Teknik Mesin", "teknik sipil" = "Teknik Sipil",
                   "teknik elektro" = "Teknik Elektro", "informatika" = "Informatika")
  peta_dompet <- c("dana" = "DANA", "gopay" = "GoPay", "shopeepay" = "ShopeePay",
                   "dll" = "Lainnya")
  
  d <- data.frame(
    waktu     = as.character(cari("^Timestamp")),
    prodi     = rapikan(cari("Program Studi"), peta_prodi),
    dompet    = rapikan(cari("yang paling sering di pakai"), peta_dompet),
    frekuensi = trimws(cari("Berapa kali")),
    X1_1 = lik(cari("waktu yang singkat")),
    X1_2 = lik(cari("lebih praktis")),
    X2_1 = lik(cari("saldo kamu aman")),
    X2_2 = lik(cari("sidik jari")),
    X3_1 = lik(cari("promo yang")),
    X3_2 = lik(cari("voucher atau poin")),
    Y1   = yt(cari("lebih memilih membayar")),
    Y2   = yt(cari("kebutuhan kuliah")),
    Y3   = yt(cari("tertarik mencoba")),
    stringsAsFactors = FALSE
  )
} else {
  # Jalur 2: data anonim yang ada di repositori GitHub
  cat("File mentah tidak ditemukan, memakai data_survei_anonim.csv\n")
  d <- read.csv("data_survei_anonim.csv", stringsAsFactors = FALSE)
}

kolom_likert <- c("X1_1","X1_2","X2_1","X2_2","X3_1","X3_2")
kolom_minat  <- c("Y1","Y2","Y3")
stopifnot(!anyNA(d[, c(kolom_likert, kolom_minat)]))
stopifnot(all(unlist(d[, kolom_likert]) %in% 1:5))
stopifnot(all(unlist(d[, kolom_minat]) %in% 0:1))
n <- nrow(d)
cat("Jumlah responden dipakai: n =", n, "\n")
if (n < 50 || n > 100) cat("PERINGATAN: ketentuan tugas meminta 50-100 responden.\n")

if (file.exists(FILE)) write.csv(d, "data_survei_anonim.csv", row.names = FALSE)

butir <- list(X1 = c("X1_1","X1_2"), X2 = c("X2_1","X2_2"),
              X3 = c("X3_1","X3_2"), Y  = c("Y1","Y2","Y3"))

# ---------- 2. Profil responden ----------
for (v in c("prodi","dompet","frekuensi")) {
  cat("\n", v, "\n"); print(table(d[[v]]))
  print(round(prop.table(table(d[[v]])) * 100, 1))
}

# ---------- 3. Validitas: Pearson butir vs total terkoreksi ----------
valid <- data.frame()
for (v in names(butir)) {
  total <- rowSums(d[, butir[[v]]])
  for (b in butir[[v]]) {
    uji <- cor.test(d[[b]], total - d[[b]])
    valid <- rbind(valid, data.frame(Variabel = v, Butir = b,
                                     r = round(unname(uji$estimate), 3), p = signif(uji$p.value, 3),
                                     Keputusan = ifelse(uji$p.value < ALPHA, "Valid", "TIDAK valid")))
  }
}
rt <- qt(1 - ALPHA/2, n - 2); r_tabel <- rt / sqrt(rt^2 + (n - 2))
cat("\n=== Uji validitas (r tabel 5% =", round(r_tabel, 3), ") ===\n")
print(valid, row.names = FALSE)
write.csv(valid, "hasil/validitas.csv", row.names = FALSE)

# Butir tidak valid dibuang dari skor variabel; butir yang dibuang dicetak
buang <- valid$Butir[valid$Keputusan != "Valid"]
if (length(buang)) cat("\nButir dibuang dari skor:", buang, "\n")
pakai <- lapply(butir, function(b) setdiff(b, buang))

# ---------- 4. Reliabilitas: Cronbach's alpha (butir yang dipakai) ----------
# Catatan: untuk variabel dengan 2 butir, alpha sama dengan Spearman-Brown.
alpha_cb <- function(x) {
  k <- ncol(x)
  k / (k - 1) * (1 - sum(apply(x, 2, var)) / var(rowSums(x)))
}
rel <- data.frame()
for (v in names(pakai)) {
  a <- alpha_cb(d[, pakai[[v]]])
  rel <- rbind(rel, data.frame(Variabel = v, Jumlah_butir = length(pakai[[v]]), Alpha = round(a, 3),
                               Keputusan = ifelse(a >= 0.7, "Reliabel", "Kurang reliabel")))
}
cat("\n=== Reliabilitas (batas 0,70) ===\n"); print(rel, row.names = FALSE)
write.csv(rel, "hasil/reliabilitas.csv", row.names = FALSE)

# ---------- 5. Skor variabel ----------
# X: rata-rata butir (skala 1-5). Y: jumlah jawaban "Ya" pada butir yang dipakai.
skor <- data.frame(
  X1 = rowMeans(d[, pakai$X1, drop = FALSE]),
  X2 = rowMeans(d[, pakai$X2, drop = FALSE]),
  X3 = rowMeans(d[, pakai$X3, drop = FALSE]),
  Y  = rowSums(d[, pakai$Y, drop = FALSE])
)

desk <- t(sapply(skor, function(x) c(mean = mean(x), sd = sd(x), min = min(x), max = max(x))))
cat("\n=== Deskriptif skor variabel (X skala 1-5; Y jumlah jawaban Ya) ===\n"); print(round(desk, 2))
write.csv(round(desk, 3), "hasil/deskriptif.csv")
cat("\nSebaran skor Y:\n"); print(table(skor$Y))

cat("\n=== Korelasi Pearson ===\n");  print(round(cor(skor), 3))
cat("\n=== Korelasi Spearman ===\n"); print(round(cor(skor, method = "spearman"), 3))
write.csv(round(cor(skor), 3), "hasil/korelasi.csv")

# ---------- 6. Regresi linear berganda ----------
m <- lm(Y ~ X1 + X2 + X3, data = skor)
print(summary(m)); print(confint(m)); print(anova(m))
s <- summary(m)
pF <- pf(s$fstatistic[1], 3, n - 4, lower.tail = FALSE)
cat(sprintf("\nF(3, %d) = %.2f; p %s; F tabel 5%% = %.2f; R2 = %.3f; R2 adj = %.3f\n",
            n - 4, s$fstatistic[1], ifelse(pF < 0.001, "< 0,001", sprintf("= %.3f", pF)),
            qf(1 - ALPHA, 3, n - 4), s$r.squared, s$adj.r.squared))

tabel <- data.frame(B = coef(m), SE = s$coefficients[, 2],
                    t = s$coefficients[, 3], p = s$coefficients[, 4], confint(m))
write.csv(round(tabel, 4), "hasil/koefisien_regresi.csv")

z <- as.data.frame(scale(skor))
beta_std <- coef(lm(Y ~ X1 + X2 + X3, data = z))[-1]
cat("\nBeta terstandar:\n"); print(round(beta_std, 3))

# ---------- 7. Asumsi klasik ----------
cat("\n=== Asumsi klasik ===\n")
print(shapiro.test(residuals(m)))                       # normalitas
print(bptest(m))                                        # heteroskedastisitas
print(bgtest(m, order = 1))                             # autokorelasi
print(dwtest(m))                                        # Durbin-Watson
print(resettest(m, power = 2:3, type = "fitted"))       # spesifikasi model
cat("\nVIF:\n"); print(round(vif(m), 2))                # multikolinearitas
cat("\nOutlier (|residual stud.| > 3):", sum(abs(rstudent(m)) > 3),
    "; Cook maks =", round(max(cooks.distance(m)), 3), "\n")

# Uji tambahan: skor Y menumpuk di nilai tertinggi, sehingga normalitas galat sulit terpenuhi.
cat("\n=== Galat baku robust (HC3) sebagai pembanding ===\n")
print(coeftest(m, vcov = vcovHC(m, type = "HC3")))

# ---------- 8. Evaluasi prediksi (RMSE) ----------
# (a) Pisah data tanpa acak: setiap baris ke-5 menjadi data uji, sisanya data latih.
#     Hasilnya sama di komputer siapa pun.
idx_uji <- seq(5, n, by = 5)
latih <- skor[-idx_uji, ];  uji <- skor[idx_uji, ]
m_lat <- lm(Y ~ X1 + X2 + X3, data = latih)
pred  <- predict(m_lat, newdata = uji)
rmse  <- function(a, b) sqrt(mean((a - b)^2))
mae   <- function(a, b) mean(abs(a - b))
rmse_uji  <- rmse(uji$Y, pred)
mae_uji   <- mae(uji$Y, pred)
rmse_base <- rmse(uji$Y, rep(mean(latih$Y), nrow(uji)))   # pembanding: tebak rata-rata
cat(sprintf("\n=== Evaluasi data uji (latih n = %d, uji n = %d) ===\n", nrow(latih), nrow(uji)))
cat(sprintf("RMSE data uji = %.3f; MAE = %.3f; RMSE pembanding (rata-rata) = %.3f\n",
            rmse_uji, mae_uji, rmse_base))

# (b) Leave-one-out cross-validation: lebih stabil untuk sampel kecil
h <- hatvalues(m)
rmse_loo <- sqrt(mean((residuals(m) / (1 - h))^2))
cat(sprintf("RMSE leave-one-out (n = %d) = %.3f\n", n, rmse_loo))
write.csv(data.frame(Ukuran = c("RMSE uji", "MAE uji", "RMSE pembanding", "RMSE LOO"),
                     Nilai = round(c(rmse_uji, mae_uji, rmse_base, rmse_loo), 3)),
          "hasil/evaluasi_rmse.csv", row.names = FALSE)

# ---------- 9. Gambar (300 dpi) ----------
png("hasil/aktual_vs_prediksi.png", 1500, 1500, res = 300)
plot(fitted(m), jitter(skor$Y, 0.3), pch = 19, col = "#2a6fdb99",
     xlab = "Minat prediksi (skor)", ylab = "Minat aktual (skor)",
     main = paste0("Aktual vs prediksi (n = ", n, ")"))
abline(0, 1, col = "red", lwd = 2); dev.off()

png("hasil/diagnostik_residual.png", 2400, 1200, res = 300)
par(mfrow = c(1, 2)); plot(m, which = 1:2); dev.off()

png("hasil/beta_terstandar.png", 1800, 1200, res = 300)
barplot(beta_std, names.arg = c("Kemudahan", "Keamanan", "Promosi"),
        ylab = "Beta terstandar", col = "#2a6fdb",
        main = "Pengaruh relatif terhadap minat penggunaan"); dev.off()

cat("\nSelesai. Lihat folder hasil/ dan file data_survei_anonim.csv\n")
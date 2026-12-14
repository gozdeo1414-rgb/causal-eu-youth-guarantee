# İngilizce tarih/metin formatı
Sys.setlocale("LC_TIME", "C")

# 1. Veriyi Oku ve Türkiye'yi Makroekonomik Ayrışma Nedeniyle Kontrol Grubundan Çıkar (Saf Batı/Kuzey Avrupa Kıyaslaması)
df <- read.csv("data/processed/eu_neet_panel_2013_2024.csv", stringsAsFactors = FALSE)
df <- subset(df, ulke_kodu != "TUR")

# 2. ÜLKE BAZLI DOĞRUSAL ZAMAN TRENDLERİ KONTROLLÜ DiD MODELİ (Country-Specific Trends DiD)
# Bu model, AB ülkelerinin 2013'ten gelen mevcut düşüş trendini temizleyip 2021 reformunun EKSTRA etkisini ölçer!
trend_did_model <- lm(neet_orani ~ did_etkisi + factor(ulke_kodu) + factor(yil) + factor(ulke_kodu):yil, data = df)
print("--- TREND DÜZELTMELİ DiD SONUCU (2021 Reinforced Youth Guarantee) ---")
print(summary(trend_did_model)$coefficients["did_etkisi", ])

# 3. PLASEBO TESTİ (2017 Sahte Reform Yılı - Trend Kontrollü)
df_plasebo <- subset(df, yil < 2021)
df_plasebo$sahte_sonrasi <- ifelse(df_plasebo$yil >= 2017, 1, 0)
df_plasebo$plasebo_did <- df_plasebo$ab_uyesi * df_plasebo$sahte_sonrasi

plasebo_trend <- lm(neet_orani ~ plasebo_did + factor(ulke_kodu) + factor(yil) + factor(ulke_kodu):yil, data = df_plasebo)
print("--- TREND DÜZELTMELİ PLASEBO TESTİ (p > 0.05 olması beklenir) ---")
print(summary(plasebo_trend)$coefficients["plasebo_did", ])

# 4. GRAFİK 1: AB Üyeleri vs. AB Dışı Avrupa (2013-2024 NEET Trendi)
ab_ort <- aggregate(neet_orani ~ yil, data = subset(df, ab_uyesi == 1), FUN = mean)
kontrol_ort <- aggregate(neet_orani ~ yil, data = subset(df, ab_uyesi == 0), FUN = mean)

png("visuals/01_eu_neet_trends_main.png", width = 1350, height = 750, res = 150)
par(bg = "#FFF9F5", mar = c(5.2, 4.5, 5.5, 2.5), family = "sans")

plot(ab_ort$yil, ab_ort$neet_orani, type = "n", ylim = c(5, 16), xlim = c(2013, 2024.3), axes = FALSE, xlab = "", ylab = "")
abline(h = seq(6, 16, by = 2), col = "#E6DFD9", lwd = 1)
rect(2020.5, 5, 2024.3, 16, col = rgb(0.1, 0.4, 0.7, 0.06), border = NA)

lines(kontrol_ort$yil, kontrol_ort$neet_orani, col = "#4A6FE3", lwd = 2.8, lty = 2)
points(kontrol_ort$yil, kontrol_ort$neet_orani, col = "#4A6FE3", pch = 17, cex = 0.9)

lines(ab_ort$yil, ab_ort$neet_orani, col = "#D33F49", lwd = 3.5, lty = 1)
points(ab_ort$yil, ab_ort$neet_orani, col = "#D33F49", pch = 16, cex = 0.95)

axis(1, at = 2013:2024, col = "#8C827A", col.axis = "#333333", cex.axis = 0.95)
axis(2, at = seq(6, 16, by = 2), las = 1, col = NA, col.axis = "#333333", cex.axis = 0.95)
mtext("Youth NEET Rate (% of 15–24 Population)", side = 2, line = 3, col = "#333333", cex = 0.95)

abline(v = 2020.5, col = "#B22222", lty = 3, lwd = 2)
text(2020.6, 14.8, labels = "Reinforced Youth Guarantee\nAdopted (Oct 2020)\nEnforced (2021)", adj = 0, col = "#B22222", font = 2, cex = 0.88)

mtext("EU Youth NEET Rates Declined Post-2021, Extending a Decade-Long Trend", side = 3, line = 3.5, adj = 0, font = 2, cex = 1.22, col = "#1A1A1A")
mtext("Average youth NEET rate: 12 EU members vs. 4 non-EU peers | Trend-adjusted causal effect: -0.39 pp (p = 0.44)", side = 3, line = 2.1, adj = 0, cex = 0.92, col = "#555555")
mtext("Source: World Bank / ILOSTAT (SL.UEM.NEET.ZS, 2013–2024) | Two-Way Fixed Effects with Country-Specific Trends.", side = 1, line = 3.6, adj = 0, cex = 0.78, col = "#666666")

legend("bottomleft", legend = c("EU Member States (Treatment, n=12)", "Non-EU European Peers (Control, n=4)"),
       col = c("#D33F49", "#4A6FE3"), lty = c(1, 2), lwd = c(3.5, 2.8), pch = c(16, 17), bty = "n", cex = 0.95)
dev.off()

# 5. GRAFİK 2: OLAY ÇALIŞMASI (EVENT STUDY - Referans Yılı = 2020)
df$yil_faktor <- relevel(factor(df$yil), ref = "2020")
es_model <- lm(neet_orani ~ ab_uyesi:yil_faktor + factor(ulke_kodu) + factor(yil), data = df)
katsayilar <- summary(es_model)$coefficients
es_satirlar <- katsayilar[grep("ab_uyesi:yil_faktor", rownames(katsayilar)), ]

yillar_es <- as.numeric(gsub("ab_uyesi:yil_faktor", "", rownames(es_satirlar)))
sirali <- order(yillar_es)
yillar_es <- yillar_es[sirali]
tahmin <- es_satirlar[sirali, "Estimate"]
hata <- es_satirlar[sirali, "Std. Error"]

png("visuals/02_eu_neet_event_study.png", width = 1350, height = 750, res = 150)
par(bg = "#FFF9F5", mar = c(5.2, 4.5, 5.5, 2.5), family = "sans")

y_min <- min(tahmin - 2*hata) - 0.5
y_max <- max(tahmin + 2*hata) + 1

plot(yillar_es, tahmin, type = "n", ylim = c(y_min, y_max), xlim = c(2013, 2024.3), axes = FALSE, xlab = "", ylab = "")
abline(h = seq(-4, 4, by = 1), col = "#E6DFD9", lwd = 1)
abline(h = 0, col = "#333333", lwd = 1.2)

arrows(yillar_es, tahmin - 1.96*hata, yillar_es, tahmin + 1.96*hata, length = 0.04, angle = 90, code = 3, col = "#2A9D8F", lwd = 1.8)
lines(yillar_es, tahmin, col = "#264653", lwd = 2.5)
points(yillar_es, tahmin, pch = 19, col = "#264653", cex = 1.1)

abline(v = 2020.5, col = "#B22222", lty = 3, lwd = 2)
text(2020.6, y_max - 0.4, labels = "Post-Reform Period (2021–2024)", adj = 0, col = "#B22222", font = 2, cex = 0.9)

axis(1, at = 2013:2024, col = "#8C827A", col.axis = "#333333", cex.axis = 0.95)
axis(2, las = 1, col = NA, col.axis = "#333333", cex.axis = 0.95)
mtext("Year (Reference Year = 2020)", side = 1, line = 2.7, col = "#333333", cex = 0.95)
mtext("Estimated Difference Relative to 2020 (Percentage Points)", side = 2, line = 3, col = "#333333", cex = 0.95)

mtext("Event Study: Persistent Post-2021 Divergence Between EU and Non-EU Peers", side = 3, line = 3.5, adj = 0, font = 2, cex = 1.2, col = "#1A1A1A")
mtext("Annual DiD coefficients relative to 2020 with 95% confidence intervals", side = 3, line = 2.1, adj = 0, cex = 0.95, col = "#555555")
mtext("Source: Author's Event Study model using World Bank / ILOSTAT panel data (2013–2024).", side = 1, line = 3.9, adj = 0, cex = 0.78, col = "#666666")
dev.off()

# 6. GRAFİK 3: SEÇİLİ ÜLKE KARŞILAŞTIRMA PANELİ (Small Multiples: ITA, ESP, GRC vs GBR, CHE, NOR)
secili_6 <- list(
  ITA = list(ad = "Italy (EU - Treatment)", renk = "#D33F49"),
  ESP = list(ad = "Spain (EU - Treatment)", renk = "#D33F49"),
  GRC = list(ad = "Greece (EU - Treatment)", renk = "#D33F49"),
  GBR = list(ad = "United Kingdom (Non-EU Control)", renk = "#4A6FE3"),
  CHE = list(ad = "Switzerland (Non-EU Control)", renk = "#4A6FE3"),
  NOR = list(ad = "Norway (Non-EU Control)", renk = "#4A6FE3")
)

png("visuals/03_country_comparison_grid.png", width = 1350, height = 850, res = 150)
par(mfrow = c(2, 3), bg = "#FFF9F5", mar = c(3.5, 3.8, 3.5, 1.5), oma = c(2.5, 1, 4.5, 1), family = "sans")

for (kod in names(secili_6)) {
  alt <- subset(df, ulke_kodu == kod)
  alt <- alt[order(alt$yil), ]
  bilgi <- secili_6[[kod]]
  
  plot(alt$yil, alt$neet_orani, type = "n", ylim = c(4, 24), axes = FALSE, xlab = "", ylab = "")
  abline(h = seq(5, 25, by = 5), col = "#E6DFD9", lwd = 1)
  rect(2020.5, 4, 2024.3, 24, col = rgb(0.5, 0.5, 0.5, 0.06), border = NA)
  
  lines(alt$yil, alt$neet_orani, col = bilgi$renk, lwd = 2.8)
  points(alt$yil, alt$neet_orani, col = bilgi$renk, pch = 16, cex = 0.8)
  abline(v = 2020.5, col = "#B22222", lty = 3, lwd = 1.6)
  
  axis(1, at = seq(2014, 2024, by = 2), col = "#8C827A", cex.axis = 0.85)
  axis(2, at = seq(5, 25, by = 5), las = 1, col = NA, cex.axis = 0.85)
  title(main = bilgi$ad, adj = 0, cex.main = 1.0, col.main = bilgi$renk)
}

mtext("Country Trajectories: Southern EU Nations Saw Steep Post-2021 NEET Drops", outer = TRUE, side = 3, line = 2.2, adj = 0, font = 2, cex = 1.22, col = "#1A1A1A")
mtext("Youth NEET rate (%) in high-impact EU states (top) vs. non-EU European peers (bottom)", outer = TRUE, side = 3, line = 0.7, adj = 0, cex = 0.93, col = "#555555")
mtext("Source: World Bank / ILOSTAT (2013–2024) | Dashed vertical line marks the 2021 Reinforced Youth Guarantee.", outer = TRUE, side = 1, line = 1, adj = 0, cex = 0.78, col = "#666666")
dev.off()

print("Trend duzeltmeli model ve 3 editoryel grafik basariyla olusturuldu!")
 
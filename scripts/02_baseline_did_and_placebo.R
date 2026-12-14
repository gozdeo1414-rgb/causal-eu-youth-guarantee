# 1. Ham CSV dosyasını bul ve oku
dosyalar <- list.files("data/raw", pattern = "^API_SL\\.UEM\\.NEET\\.ZS.*\\.csv$", full.names = TRUE)
ham <- read.csv(dosyalar[1], skip = 4, stringsAsFactors = FALSE)

# 2. Ülkeleri tanımla:
# Müdahale Grubu (AB Üyeleri - Reinforced Youth Guarantee, Ekim 2020): 12 ülke
ab_ulkeleri <- c("ESP", "ITA", "GRC", "PRT", "FRA", "DEU", "POL", "NLD", "BEL", "SWE", "AUT", "FIN")
# Kontrol Grubu (AB Dışı Avrupa Ülkeleri): 5 ülke
kontrol_ulkeleri <- c("CHE", "NOR", "ISL", "GBR", "TUR")
tum_ulkeler <- c(ab_ulkeleri, kontrol_ulkeleri)

alt <- subset(ham, Country.Code %in% tum_ulkeler)

# 3. Geniş formattan (Wide) Panel formata (Long: Ülke - Yıl - NEET) çevir (2013 - 2024 arası)
yillar <- 2013:2024
panel_listesi <- lapply(yillar, function(y) {
  sutun <- paste0("X", y)
  data.frame(
    ulke_adi = alt$Country.Name,
    ulke_kodu = alt$Country.Code,
    yil = y,
    neet_orani = as.numeric(alt[[sutun]]),
    stringsAsFactors = FALSE
  )
})

panel_df <- do.call(rbind, panel_listesi)
panel_df <- panel_df[!is.na(panel_df$neet_orani), ]

# 4. Nedensel Çıkarım Değişkenlerini Oluştur
# Müdahale Grubu: AB üyesi ise 1, değilse 0
panel_df$ab_uyesi <- ifelse(panel_df$ulke_kodu %in% ab_ulkeleri, 1, 0)

# Reform Sonrası: Güçlendirilmiş Gençlik Garantisi 2020 sonunda kabul edildi, 2021 itibarıyla tam uygulamaya geçti
panel_df$reform_sonrasi <- ifelse(panel_df$yil >= 2021, 1, 0)

# Etkileşim Terimi (DiD Katsayısı)
panel_df$did_etkisi <- panel_df$ab_uyesi * panel_df$reform_sonrasi

# Temizlenmiş panel veriyi data/processed klasörüne kaydet
write.csv(panel_df, "data/processed/eu_neet_panel_2013_2024.csv", row.names = FALSE)

# 5. İki Yönlü Sabit Etkili (Two-Way Fixed Effects) Farkların Farkı Regresyonu
did_model <- lm(neet_orani ~ did_etkisi + factor(ulke_kodu) + factor(yil), data = panel_df)
print("--- FARKLARIN FARKI (DiD) NEDENSEL ETKİ SONUCU ---")
print(summary(did_model)$coefficients["did_etkisi", ])

# 6. PLASEBO TESTİ (Sahte Reform Yılı: 2017, sadece 2021 öncesi verilerle)
df_plasebo <- subset(panel_df, yil < 2021)
df_plasebo$sahte_sonrasi <- ifelse(df_plasebo$yil >= 2017, 1, 0)
df_plasebo$plasebo_did <- df_plasebo$ab_uyesi * df_plasebo$sahte_sonrasi

plasebo_model <- lm(neet_orani ~ plasebo_did + factor(ulke_kodu) + factor(yil), data = df_plasebo)
print("--- PLASEBO TESTİ SONUCU (2017 Sahte Reform Yılı) ---")
print(summary(plasebo_model)$coefficients["plasebo_did", ])
 
# Dünya Bankası / ILOSTAT Resmi Küresel Veri İndirme API'si (downloadformat=csv)
sunucu <- paste0("https://api.", "worldbank", ".org")
yol <- "/v2/en/indicator/SL.UEM.NEET.ZS?downloadformat=csv"
tam_url <- paste0(sunucu, yol)

# Küresel veri paketini data/raw klasörüne indir
download.file(tam_url, destfile = "data/raw/wb_neet_global.zip", mode = "wb")

# ZIP içerisindeki asıl veri CSV'sini çıkart ve oku
dosyalar <- unzip("data/raw/wb_neet_global.zip", exdir = "data/raw")
veri_csv <- dosyalar[grep("^API_SL\\.UEM\\.NEET\\.ZS", basename(dosyalar))][1]

ham_veri <- read.csv(veri_csv, skip = 4, stringsAsFactors = FALSE)

# Avrupa ülkelerini filtreleyelim (AB Üyeleri + AB Dışı Kontrol Ülkeleri)
secili_ulkeler <- c("ESP", "ITA", "GRC", "PRT", "FRA", "DEU", "POL", "NLD", "BEL", "SWE", "AUT", "FIN", "CHE", "NOR", "ISL", "GBR", "TUR")
avrupa_veri <- subset(ham_veri, Country.Code %in% secili_ulkeler)

# Sonucu kontrol et
print(dim(avrupa_veri))
print(avrupa_veri[, c("Country.Name", "Country.Code", "X2015", "X2020", "X2023", "X2024")])
 
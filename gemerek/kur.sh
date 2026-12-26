#!/bin/bash
# Gemerek köy oyununa ADI.web.app adresi açar. Firebase Cloud Shell içinde çalıştırılır.
# Kullanım: bash <(curl -sL https://yusufozdemir3.github.io/gemerek/kur.sh) ADI [PROJE]
AD="${1:-gemerekoyunu}"; PROJE="${2:-gemerek-6c1fb}"
KAYNAK="${KAYNAK:-https://yusufozdemir3.github.io/gemerek}"
if ! [[ "$AD" =~ ^[a-z0-9]([a-z0-9-]{1,28})[a-z0-9]$ ]]; then
  echo "HATA: Ad yalnız küçük harf (Türkçe harf yok), rakam ve tire içerebilir, en çok 30 karakter."; exit 1
fi
FB=firebase; command -v firebase >/dev/null || FB="npx -y firebase-tools"
D=$(mktemp -d); mkdir "$D/public"; cd "$D" || exit 1
echo "1/3 Dosyalar alınıyor…"
curl -fsSL "$KAYNAK/adres.html" -o public/index.html || { echo "HATA: Oyun dosyası alınamadı."; exit 1; }
for f in manifest.webmanifest icon-192.png icon-512.png version.json; do
  curl -fsSL "$KAYNAK/$f" -o "public/$f" || { echo "HATA: $f alınamadı."; exit 1; }
done
cat > firebase.json <<J
{"hosting":{"site":"$AD","public":"public","headers":[{"source":"**","headers":[{"key":"Cache-Control","value":"no-cache"}]}]}}
J
echo "2/3 $AD.web.app adresi ayrılıyor…"
if ! $FB hosting:sites:get "$AD" --project "$PROJE" >/dev/null 2>&1; then
  if ! $FB hosting:sites:create "$AD" --project "$PROJE"; then
    echo; echo "OLMADI: Adres alınamadı. Üstteki kırmızı yazıyı Claude'a gönder."
    echo "Ad başkasındaysa sondaki adı değiştirip komutu tekrar çalıştır."; exit 1
  fi
fi
echo "3/3 Yayınlanıyor…"
if $FB deploy --only hosting --project "$PROJE"; then
  echo; echo "TAMAM! Oyunun adresi: https://$AD.web.app"
else
  echo; echo "OLMADI: Yayınlanamadı. Üstteki yazıyı Claude'a gönder."; exit 1
fi

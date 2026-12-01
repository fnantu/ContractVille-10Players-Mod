<p align="center">
  <img src="https://img.shields.io/badge/Unreal_Engine-4.27-0E1128?style=for-the-badge&logo=unrealengine" />
  <img src="https://img.shields.io/badge/RE--UE4SS-v4.0.0-4B32C3?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Lua-Scripting-2C2D72?style=for-the-badge&logo=lua" />
  <img src="https://img.shields.io/badge/Platform-Windows-0078D6?style=for-the-badge&logo=windows" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge" />
</p>

<h1 align="center">ContractVille 10 Players Mod</h1>

<p align="center">
  <b>ContractVille</b> co-op oyuncu sınırını <b>4</b> kişiden <b>10</b> kişiye (<b>16</b>'ya kadar ayarlanabilir) çıkaran RE-UE4SS Lua modu.
  <br />
  <a href="./README.md"><strong>🇬🇧 English Documentation →</strong></a>
</p>

---

## ✨ Özellikler

- **Oyuncu Sınırı Yaması (4 → 10+)** — `GameInfoInstance_C["Maximum Joinable Players"]` değerini dinamik olarak günceller ve `Get Maximum Joinable Players` fonksiyonunu hook'layarak Host menüsünün (`WBP_SelectGame_Option_MaxPlayer`) 10 kişiye kadar çıkmasını sağlar.
- **Steam ve EOS Oturum Desteği** — `F_Save Session Settings in Game Instance`, `StartSession`, `GI Update Session` ve `BP_LobbyGM:LaunchLobby` çağrılarını takip ederek **AdvancedSessions (Steam)** ve **EOSCore (Epic Online Services)** oturumlarını yeni sınırla uyumlu tutar.
- **10 Oyuncu Renk Paleti** — `BP_GameplayGM.PlayerColorsArray` içindeki orijinal 4 rengi korur, 5–16. oyuncular için otomatik olarak farklı renkler ekler (`FLinearColor` / `FColor` otomatik algılanır).
- **Sadece Host Tarafında & Güvenli** — Orijinal `.pak` ve `.exe` dosyalarına dokunmaz; `Game Version` değişmediği için modsuz arkadaşlar Steam/EOS davetiyle katılabilir.
- **Kolay Yapılandırma (`config.lua`)** — Kod değiştirmeden `MaxPlayers` değerini (16'ya kadar) ve log ayarını düzenleyebilirsiniz.

---

## 🧱 Mimari

```
┌─────────────────────────────────────────────────────────────┐
│                   HOST (ContractVille + RE-UE4SS)           │
│                                                             │
│  config.lua (MaxPlayers = 10)                               │
│       │                                                     │
│       ▼                                                     │
│  ContractVille10Players/Scripts/main.lua                    │
│   ├──► GameInfoInstance_C["Maximum Joinable Players"] = 10  │
│   │      └──► WBP_SelectGame_Option_MaxPlayer (UI: 1..10)   │
│   ├──► GameSession.MaxPlayers >= 10 (UE4 varsayılanı: 16)   │
│   ├──► Steam (AdvancedSessions) / EOS (EOSCore) Oturumu     │
│   └──► BP_GameplayGM.PlayerColorsArray (4 ──► 10 renk)      │
└──────────────────────────────┬──────────────────────────────┘
                               │ Steam / EOS Daveti
                               ▼
┌─────────────────────────────────────────────────────────────┐
│             İSTEMCİLER (Standart ContractVille)             │
│   Orijinal oyun — katılmak için ek mod kurulumu gerekmez    │
└─────────────────────────────────────────────────────────────┘
```

---

## 🚀 Hızlı Kurulum (Host)

1. **[Releases](https://github.com/fnantu/ContractVille-10Players-Mod/releases)** sayfasından `ContractVille-10Players-Mod.zip` dosyasını indirin.
2. Steam'de **ContractVille** → sağ tık → **Yönet** → **Yerel dosyalara göz at**.
3. `ContractVille\Binaries\Win64\` klasörüne girin (`ContractVille-Win64-Shipping.exe` dosyasının yanı).
4. Zip içeriğini doğrudan `Win64\` klasörüne çıkartın (`dwmapi.dll` ve `ue4ss\` klasörü `ContractVille-Win64-Shipping.exe` ile aynı klasörde olmalı).
5. Oyunu Steam'den normal şekilde başlatın, **Multiplayer / Oyun Kur** ekranında oyuncu sayısını **10** seçip arkadaşlarınızı davet edin.

---

## ⚙️ Yapılandırma

`ContractVille\Binaries\Win64\ue4ss\Mods\ContractVille10Players\Scripts\config.lua` dosyasını düzenleyebilirsiniz:

```lua
return {
    MaxPlayers = 10, -- Önerilen: 6 - 10 arası (UE4 GameSession varsayılan tavanı 16)
    DebugLog = true, -- Log çıktısını ue4ss/Mods/ContractVille10Players/mod.log dosyasına yazar
}
```

Oyun içindeyken istediğiniz zaman **`F9`** tuşuna basarak yamayı manuel olarak tekrar uygulayabilirsiniz.

---

## 🛠️ Kaynak Koddan Kurulum ve Paketleme

```powershell
# Lua modunu yerel Steam kurulumuna kopyala (Win64 içinde RE-UE4SS kurulu olmalı)
powershell -ExecutionPolicy Bypass -File .\tools\deploy.ps1

# Paylaşılabilir zip paketini oluştur (.\release\ContractVille-10Players-Mod.zip)
powershell -ExecutionPolicy Bypass -File .\tools\package.ps1
```

---

## 🗑️ Kaldırma

`ContractVille\Binaries\Win64\` klasöründen `dwmapi.dll` dosyasını ve `ue4ss` klasörünü silmeniz yeterlidir.

---

## 📄 Lisans

Bu proje **MIT Lisansı** ile lisanslanmıştır. Detaylar için [LICENSE](./LICENSE) dosyasına bakın.

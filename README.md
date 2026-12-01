<p align="center">
  <img src="https://img.shields.io/badge/Unreal_Engine-4.27-0E1128?style=for-the-badge&logo=unrealengine" />
  <img src="https://img.shields.io/badge/RE--UE4SS-v4.0.0-4B32C3?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Lua-Scripting-2C2D72?style=for-the-badge&logo=lua" />
  <img src="https://img.shields.io/badge/Platform-Windows-0078D6?style=for-the-badge&logo=windows" />
  <img src="https://img.shields.io/badge/License-MIT-green?style=for-the-badge" />
</p>

<h1 align="center">ContractVille 10 Players Mod</h1>

<p align="center">
  RE-UE4SS Lua mod that raises the cooperative player limit in <b>ContractVille</b> from <b>4</b> up to <b>10</b> (configurable up to <b>16</b>).
  <br />
  <a href="./README.tr.md"><strong>🇹🇷 Türkçe Dokümantasyon →</strong></a>
</p>

---

## ✨ Features

- **Multiplayer Limit Patch (4 → 10+)** — Dynamically updates `GameInfoInstance_C["Maximum Joinable Players"]` and hooks `Get Maximum Joinable Players` so the Host UI (`WBP_SelectGame_Option_MaxPlayer`) scales smoothly up to `MaxPlayers`.
- **Steam & EOS Session Support** — Hooks `F_Save Session Settings in Game Instance`, `StartSession`, `GI Update Session`, and `BP_LobbyGM:LaunchLobby` to keep **AdvancedSessions (Steam)** and **EOSCore (Epic Online Services)** aligned with the higher slot count.
- **Extended 10-Player Color Palette** — Preserves the original 4 player colors in `BP_GameplayGM.PlayerColorsArray` and appends distinct colors for players 5–16 (auto-detecting `FLinearColor` vs `FColor`).
- **Host-Side & Non-Destructive** — Leaves original `.pak` and `.exe` files untouched and keeps `Game Version` intact so vanilla clients can join via Steam/EOS invites.
- **Configurable (`config.lua`)** — Change `MaxPlayers` (up to `16`) and toggle diagnostic logging without editing code.

---

## 🧱 Architecture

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
│   ├──► GameSession.MaxPlayers >= 10 (UE4 default: 16)       │
│   ├──► Steam (AdvancedSessions) / EOS (EOSCore) Session     │
│   └──► BP_GameplayGM.PlayerColorsArray (4 ──► 10 colors)    │
└──────────────────────────────┬──────────────────────────────┘
                               │ Steam / EOS Invite
                               ▼
┌─────────────────────────────────────────────────────────────┐
│             CLIENTS (Standard ContractVille)                │
│   Vanilla game — no mod installation required to join       │
└─────────────────────────────────────────────────────────────┘
```

---

## 🚀 Quick Installation (Host)

1. Download `ContractVille-10Players-Mod.zip` from the **[Releases](https://github.com/fnantu/ContractVille-10Players-Mod/releases)** page.
2. In Steam, right-click **ContractVille** → **Manage** → **Browse local files**.
3. Open `ContractVille\Binaries\Win64\` (next to `ContractVille-Win64-Shipping.exe`).
4. Extract the zip contents directly into `Win64\` (`dwmapi.dll` and `ue4ss\` must be next to `ContractVille-Win64-Shipping.exe`).
5. Launch the game normally, go to **Multiplayer / Host**, set **Max Players** to **10**, and invite your friends.

---

## ⚙️ Configuration

Edit `ContractVille\Binaries\Win64\ue4ss\Mods\ContractVille10Players\Scripts\config.lua`:

```lua
return {
    MaxPlayers = 10, -- Recommended: 6 to 10 (UE4 GameSession default max is 16)
    DebugLog = true, -- Writes log to ue4ss/Mods/ContractVille10Players/mod.log
}
```

Press **`F9`** in-game anytime to manually re-apply patches.

---

## 🛠️ Build & Deploy from Source

```powershell
# Deploy Lua mod to local Steam installation (requires RE-UE4SS in Win64)
powershell -ExecutionPolicy Bypass -File .\tools\deploy.ps1

# Build standalone release zip in .\release\ContractVille-10Players-Mod.zip
powershell -ExecutionPolicy Bypass -File .\tools\package.ps1
```

---

## 🗑️ Uninstallation

Delete `dwmapi.dll` and the `ue4ss` folder from `ContractVille\Binaries\Win64\`.

---

## 📄 License

Distributed under the **MIT License**. See [LICENSE](./LICENSE) for details.

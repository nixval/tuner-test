# Analisis Lengkap: Bugs dan Dependencies

## 📋 Ringkasan

Saya telah menganalisis seluruh codebase dan menemukan **6 bugs terkonfirmasi** dan **14 dependencies** yang perlu diinstal sebelum menggunakan Tuner.

---

## 🐛 Bugs Terkonfirmasi (6 Item)

### 1. **HIGH: media.sh Tidak Cek Dependencies**
**Lokasi:** `tuner/scripts/ui/media.sh`

**Masalah:**
Script langsung memanggil `pamixer` dan `brightnessctl` tanpa mengecek apakah aplikasi tersebut terinstall.

```bash
# Line 23-24: Langsung pakai tanpa cek
VOL=$(pamixer --get-volume)
MUTE=$(pamixer --get-mute)
```

**Jika Tidak Terinstall:**
```
media.sh: line 23: pamixer: command not found
```

**Solusi:** Tambah cek dependency di awal script.

---

### 2. **MEDIUM: settings.py Tidak Cek PyGObject**
**Lokasi:** `tuner/scripts/ui/settings.py`

**Masalah:**
Import PyGObject (GTK) tanpa error handling jika tidak tersedia.

```python
# Line 11-12: Import langsung
from gi.repository import Gtk, Gdk, GLib
```

**Jika Tidak Terinstall:**
```
ModuleNotFoundError: No module named 'gi'
```

**Solusi:** Tambah try/except untuk import PyGObject.

---

### 3. **MEDIUM: Shell Scripts Asumsikan systemd**
**Lokasi:** Multiple shell scripts (start.sh, kill.sh)

**Masalah:**
Script menggunakan `systemctl` tanpa fallback untuk init system lain (runit, openrc, s6).

**Dampak:** Pengguna non-systemd akan mengalami masalah.

**Catatan:** Sebagian besar distro modern menggunakan systemd, jadi ini bukan masalah besar.

---

### 4. **MEDIUM: Tidak Ada Error Handling untuk hyprctl**
**Lokasi:** Semua UI scripts (gaps.sh, opacity.sh, dll)

**Masalah:**
Script memanggil `hyprctl` tanpa mengecek apakah berhasil. Jika Hyprland tidak berjalan, script tetap lanjut dengan nilai invalid.

**Dampak:**
- Settings mungkin tidak tersimpan dengan benar
- Perilaku membingungkan jika Hyprland tidak berjalan

---

### 5. **LOW: Hardcoded Rofi Config Path**
**Lokasi:** `tuner/scripts/ui/rofi_theme_selector.sh`

**Masalah:**
Script mengasumsikan Rofi config ada di `~/.config/rofi/config.rasi`.

**Dampak:**
- Rofi theme selector tidak bekerja untuk user dengan lokasi config berbeda

---

### 6. **LOW: Profile Manager Tidak Cek Directory**
**Lokasi:** `tuner/scripts/ui/theme_profile.sh`

**Masalah:**
Script mencoba membuat/membaca profiles di `$TUNER_DIR/profiles/` tanpa memastikan directory tersebut ada.

**Dampak:**
- Operasi profile gagal
- Error "No such file or directory"

---

## 📦 Dependencies (14 Item)

### 🔵 CORE DEPENDENCIES (WAJIB - 4 item)

#### 1. hyprctl
- **Penting:** Hyprland control interface
- **Package Names:**
  - Arch: `hyprland`
  - Debian/Ubuntu: `hyprland`
  - Fedora: `hyprland`
  - openSUSE: `hyprland`
  - Gentoo: `gui-wm/hyprland`

#### 2. jq
- **Penting:** JSON processor untuk parse hyprctl output
- **Package Names:**
  - Semua distro: `jq` (Gentoo: `app-misc/jq`)

#### 3. bc
- **Penting:** Kalkulator untuk floating-point arithmetic
- **Package Names:**
  - Semua distro: `bc` (Gentoo: `sys-devel/bc`)

#### 4. notify-send (libnotify)
- **Penting:** Desktop notification system
- **Package Names:**
  - Arch: `libnotify`
  - Debian/Ubuntu: `libnotify-bin`
  - Fedora: `libnotify`
  - openSUSE: `libnotify-tools`
  - Gentoo: `x11-libs/libnotify`

---

### 🟡 UI/INTERFACE DEPENDENCIES (RECOMMENDED - 2 item)

#### 5. rofi
- **Penting:** Application launcher dan menu interface
- **Package Names:**
  - Semua distro: `rofi` (Gentoo: `x11-misc/rofi`)

#### 6. Python + PyGObject (GTK)
- **Penting:** Settings GUI
- **Package Names:**
  - Arch: `python-gobject`
  - Debian/Ubuntu: `python3-gi`, `gir1.2-gtk-3.0`
  - Fedora: `python3-gobject`, `gtk3`
  - openSUSE: `python3-gobject`, `typelib-1_0-Gtk-3_0`
  - Gentoo: `dev-python/pygobject`, `x11-libs/gtk+`

---

### 🟠 MEDIA CONTROL DEPENDENCIES (OPTIONAL - 2 item)

#### 7. pamixer
- **Penting:** Volume control (PulseAudio/PipeWire)
- **Package Names:**
  - Semua distro: `pamixer` (Gentoo: `media-sound/pamixer`)

#### 8. brightnessctl
- **Penting:** Screen brightness control
- **Package Names:**
  - Semua distro: `brightnessctl` (Gentoo: `app-misc/brightnessctl`)

⚠️ **Peringatan:** Tanpa pamixer/brightnessctl, `media.sh` akan GAGAL TOTAL!

---

### 🔴 SHELL SYSTEM DEPENDENCIES (TERGANTUNG KONFIGURASI - 4 item)

#### 9. systemd/systemctl
- **Penting:** Service manager (biasanya sudah terinstall)
- **Catatan:** Sudah terinstall di sebagian besar distro modern

#### 10. waybar (Default Shell)
- **Package Names:**
  - Semua distro: `waybar` (Gentoo: `gui-apps/waybar`)

#### 11. mako (Default Shell)
- **Package Names:**
  - Semua distro: `mako` (Gentoo: `x11-misc/mako`)

#### 12. swww (Default Shell)
- **Package Names:**
  - Arch: `swww`
  - Debian/Ubuntu: `swww` (mungkin perlu build dari source)
  - Fedora: `swww`
  - Gentoo: `x11-misc/swww`

---

### 🟣 OPTIONAL SHELLS (UNTUK DMS/Noctalia - 2 item)

#### 13. quickshell
- **Penting:** Advanced Wayland widget system
- **Package Names:**
  - Arch: `quickshell` (dari AUR: `yay -S quickshell`)
  - Distro lain: Manual install

#### 14. uwsm
- **Penting:** Wayland session manager integration
- **Package Names:**
  - Arch: `uwsm` (dari AUR: `yay -S uwsm`)
  - Distro lain: Manual install

---

## 🚀 Quick Installation Commands

### Arch Linux
```bash
# Core (WAJIB)
sudo pacman -S hyprland jq bc libnotify

# UI (RECOMMENDED)
sudo pacman -S rofi python python-gobject

# Media Control (OPTIONAL)
sudo pacman -S pamixer brightnessctl

# Default Shell
sudo pacman -S waybar mako swww

# Optional Shells (AUR)
yay -S quickshell uwsm
```

### Debian/Ubuntu
```bash
# Core (WAJIB)
sudo apt install hyprland jq bc libnotify-bin

# UI (RECOMMENDED)
sudo apt install rofi python3 python3-gi gir1.2-gtk-3.0

# Media Control (OPTIONAL)
sudo apt install pamixer brightnessctl

# Default Shell
sudo apt install waybar mako

# Optional: swww (from source)
git clone https://github.com/LGFae/swww.git
cd swww && cargo build --release
sudo cp target/release/swww* /usr/bin/
```

### Fedora
```bash
# Core (WAJIB)
sudo dnf install hyprland jq bc libnotify

# UI (RECOMMENDED)
sudo dnf install rofi python3 python3-gobject gtk3

# Media Control (OPTIONAL)
sudo dnf install pamixer brightnessctl

# Default Shell
sudo dnf install waybar mako
```

### openSUSE Tumbleweed
```bash
# Core (WAJIB)
sudo zypper install hyprland jq bc libnotify-tools

# UI (RECOMMENDED)
sudo zypper install rofi python3 python3-gobject typelib-1_0-Gtk-3_0

# Media Control (OPTIONAL)
sudo zypper install pamixer brightnessctl

# Default Shell
sudo zypper install waybar mako
```

---

## 🔍 Cara Cek Dependencies

Gunakan script checker yang sudah disediakan:

```bash
cd /path/to/hyprland-tuner
bash check_dependencies.sh
```

Output contoh:
```
========================================
  Tuner Dependency Checker
========================================

CORE DEPENDENCIES (REQUIRED)
----------------------------------------
✓ hyprctl
✓ jq
✓ bc
✓ notify-send

UI/INTERFACE DEPENDENCIES
----------------------------------------
✓ rofi
✓ Python gi.repository.Gtk

MEDIA CONTROL DEPENDENCIES
----------------------------------------
✓ pamixer
✓ brightnessctl

SHELL SYSTEM DEPENDENCIES
----------------------------------------
✓ systemctl
✓ waybar
✓ mako
✓ swww

OPTIONAL SHELL DEPENDENCIES
----------------------------------------
✓ quickshell
✓ uwsm

========================================
  Summary
========================================
Total Checks: 14
✓ Passed: 14
✗ Failed: 0

✓ All dependencies installed!
✓ Tuner is ready to use!
```

---

## 📊 Perbedaan Nama Package

| Distro | jq | bc | rofi | pamixer | brightnessctl |
|--------|-----|----|------|---------|---------------|
| Arch | jq | bc | rofi | pamixer | brightnessctl |
| Debian/Ubuntu | jq | bc | rofi | pamixer | brightnessctl |
| Fedora | jq | bc | rofi | pamixer | brightnessctl |
| openSUSE | jq | bc | rofi | pamixer | brightnessctl |
| Gentoo | app-misc/jq | sys-devel/bc | x11-misc/rofi | media-sound/pamixer | app-misc/brightnessctl |

| Distro | libnotify | python-gobject |
|--------|-----------|----------------|
| Arch | libnotify | python-gobject |
| Debian/Ubuntu | libnotify-bin | python3-gi, gir1.2-gtk-3.0 |
| Fedora | libnotify | python3-gobject |
| openSUSE | libnotify-tools | python3-gobject |
| Gentoo | x11-libs/libnotify | dev-python/pygobject |

---

## ✅ Kesimpulan

**Total Dependencies:** 14
- **WAJIB:** 4 (Core)
- **RECOMMENDED:** 2 (UI)
- **OPTIONAL:** 2 (Media)
- **TERGANTUNG:** 4 (Shell)
- **OPTIONAL:** 2 (DMS/Noctalia)

**Total Bugs:** 6
- **HIGH:** 1 (media.sh dependency check)
- **MEDIUM:** 2 (PyGObject check, systemd fallback)
- **LOW:** 2 (Rofi path, profile directory)

**Rekomendasi:**
1. Install semua **Core** dependencies (WAJIB)
2. Install **UI** dependencies untuk GUI settings
3. Install **Media** dependencies jika mau kontrol volume/brightness
4. Install **Shell** dependencies sesuai shell yang mau digunakan
5. Pertimbangkan untuk fix bugs HIGH dan MEDIUM priority

---

## 📚 Dokumentasi Lengkap

Untuk detail lebih lengkap:
- **DEPENDENCIES.md** - Panduan dependencies lengkap
- **BUGS.md** - Analisis bugs mendalam
- **check_dependencies.sh** - Script otomatis pengecek dependencies

---

## 🎯 Status Project

✅ **PROJECT STABLE** - Bisa digunakan dengan dependencies yang tepat
⚠️ **BUGS MINOR** - Ada beberapa bugs tapi tidak mematikan fungsi utama
📝 **DOCUMENTASI LENGKAP** - Semua sudah didokumentasikan dengan baik

---

## 🚨 Peringatan Penting

1. **media.sh GAGAL TOTAL** tanpa pamixer dan brightnessctl
2. **settings.py GAGAL** tanpa PyGObject
3. **CLI scripts tetap bekerja** meskipun GUI tidak tersedia
4. **Core dependencies WAJIB** ada untuk semua fungsi

---

**Dokumentasi ini dibuat untuk membantu user menginstal Tuner dengan lancar di berbagai distro Linux.**

# 🔥 Acrobat DC Firewall Tool

A focused Windows batch script designed to automatically **block** or **unblock** internet access for **Adobe Acrobat DC** using the native Windows Firewall.

This tool recursively searches your Adobe installation directories (both 64-bit and 32-bit) and applies firewall rules to every executable (`.exe`) found. This prevents the application from "phoning home," auto-updating, or syncing data to the cloud, ensuring a completely offline experience.

## 🚀 Features

* **Smart Detection:** Automatically finds Adobe Acrobat DC in default install locations (`C:\Program Files` & `C:\Program Files (x86)`).
* **Deep Blocking:** Doesn't just block the main app; it recursively blocks *every* helper executable inside the Acrobat folder to prevent background updates.
* **Toggle On/Off:** Simple menu to Block (Offline Mode) or Unblock (Online Mode).
* **Safe Unblocking:** The "Unblock" feature only removes the specific rules created by this tool (tagged `AcrobatDC-Block`), leaving your other firewall settings untouched.
* **No Third-Party Apps:** Uses only built-in Windows commands (`netsh`, `PowerShell`).

## 📂 File Info

* **File Name:** `Adobe_DC_Firewall_Manager.bat`
* **Target App:** Adobe Acrobat DC (Continuous / Classic / Reader)

## ⚙️ Usage Guide

### 1. Download & Run
1.  Download the **`Adobe_DC_Firewall_Manager.bat`** file.
2.  **Right-click** the file and select **Run as Administrator** (Required to change Firewall settings).

### 2. The Menu
Once the script opens, you will see a simple interface:

```text
========================================================
        Adobe Acrobat DC Firewall Tool
========================================================

1: BLOCK Internet Access for Acrobat DC
2: UNBLOCK Internet Access (Delete Rules)
3: Exit

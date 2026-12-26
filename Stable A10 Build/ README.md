Arch R Port — A10 Mini V2 (RK3326, Stickless, 640×480)
Base Image: ArchR-R36S.aarch64-20261207-clone.img.gz (V3.2.0)

==================================================
INSTALLATION INSTRUCTIONS (A10 MINI V2)
==================================================
1. Flash & Copy Patched DTB:
   • Flash ArchR-R36S.aarch64-20261207-clone.img.gz to your microSD card.
   • Open the boot partition (ARCHR) and copy rk3326-a10mini-archr.dtb into the /dtbs/ folder.

2. Replace Boot Config (/extlinux/extlinux.conf):
   • Copy the included extlinux.conf into the /extlinux/ folder on the boot partition (ARCHR) and overwrite the existing file.
   • Keep the clean baseline APPEND line (including printk.time=1 and no experimental flags like nowatchdog or usbcore.autosuspend=-1).
   • (Note: If you ever use a newer Arch R base image, open /extlinux/extlinux.conf in a text editor and change line 3 so it reads: FDT /dtbs/rk3326-a10mini-archr.dtb)
   • Safely eject the microSD card and boot your A10 Mini V2 (first boot expands partitions and creates ARCHR_ROMS).

3. Run One-Click Post-Install Setup (A10Mini_PostInstall.sh):
   • Copy the LF-encoded A10Mini_PostInstall.sh into /ports/ on the ARCHR_ROMS partition.
   • Connect to Wi-Fi on your A10 Mini V2, go to Ports, and run A10Mini_PostInstall once (wait ~15 seconds while it configures RetroArch controls, persists the RTL8188FTV Wi-Fi power-save fix to /storage/.config/rtl8188fu.conf with an autostart.sh restore hook, initializes the pacman keyring for OTA updates, enables SSH, and backs up Arch R's PortMaster hook).
   • Reboot your handheld once so the Wi-Fi stability fix takes effect, then delete A10Mini_PostInstall.sh from /ports/ so it is not accidentally re-run.

4. Run Online OTA Update (Recommended):
   • Go to Settings > System > Updates on the device to install the latest Arch R updates over Wi-Fi. (If a major kernel update ever resets /extlinux/extlinux.conf, copy the included baseline extlinux.conf back into /extlinux/.)

5. PortMaster Self-Updates:
   • If PortMaster updates itself online and breaks Sway/window behavior, reboot the device once—autostart.sh will automatically restore Arch R's compatible mod_ArchR.txt file.

6. Optional: Clean Up Multi-Disc Games (Organize_MultiDisc.sh):
   • If you add multi-disc games (Disc 1, Disc 2, etc.) for systems like PlayStation, Sega Saturn, Sega CD, or Dreamcast and want them to appear as a single entry in your game list instead of separate discs:
     - Copy Organize_MultiDisc.sh into /ports/ on the ARCHR_ROMS partition.
     - Go to Ports on your handheld and run Organize_MultiDisc.
     - It automatically scans every system folder on your ROMs partition, moves individual disc files (.chd, .cue/.bin, .iso, and .gdi) into a hidden .discs folder, creates clean .m3u playlists, preserves existing saves, and cleans up duplicate disc entries in gamelist.xml while keeping your scraped box art—safely skipping single-disc folders and games that already have a .m3u file (such as Tiny Best Set: GO).
     - The launcher will automatically refresh when finished. To swap discs in-game, press Function + X > Disc Control.

==================================================
WHAT WAS CHANGED & WHY
==================================================
1. Stopped Constant Vibration (Rumble Motor):
   - Turned off the rumble motor pin (GPIO0_B7) at boot so the device doesn't buzz nonstop when powered on.

2. Screen & Sound Setup:
   - Configured the A10 Mini V2's 640×480 screen timings and display reset pin so the image displays properly.
   - Enabled speaker amplification and automatic headphone jack switching.

3. Board Power & Voltage Alignment:
   - Matched the chip's I/O voltage settings to the A10 Mini V2's motherboard so the screen, buttons, and SD card run reliably.

4. Power Button & Better Sleep Battery Life:

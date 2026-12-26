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
   - Enabled the power button for putting the handheld to sleep and shutting it down.
   - Turned off an unused camera power rail during sleep mode to stop battery drain and prevent wake-up freezes.

5. Stickless Button & D-Pad Mapping:
   - Removed the R36S's analog thumbstick settings from the device tree—without a physical stick, floating signals caused phantom "Up" scrolling in menus and apps.
   - Enabled internal pull-up resistors on all button pins so every press registers cleanly.
   - Mapped the Volume Up and Volume Down buttons, and grouped all 17 gameplay and system buttons (D-Pad, A/B/X/Y, L1/R1, L2/R2, Select, Start, Function) into a single "GO-Super Gamepad" controller profile.

6. One-Click Post-Install Fixes (A10Mini_PostInstall.sh):
   - RetroArch D-Pad Fix: Because the A10 Mini V2 doesn't have thumbstick click buttons (L3/R3), its D-Pad shifts to buttons 11–14 instead of 13–16. The script automatically remaps RetroArch's controller profile, removes leftover analog stick entries, and re-applies this fix on every boot.
   - Wi-Fi Connection Stability: Disables aggressive USB/Wi-Fi power-saving on the internal RTL8188FTV chip, saves the config to /storage/.config/rtl8188fu.conf, copies it to /etc/modprobe.d/rtl8188fu.conf, and adds a persistence guard in /storage/.config/autostart.sh so /etc resets and OTA updates do not revert it.
   - Wi-Fi Updates & SSH: Sets up Arch R's security keys so online updates (Settings > System > Updates) work over Wi-Fi, and turns on SSH permanently for wireless file transfers.
   - PortMaster Update Protection: Saves a backup of Arch R's custom Sway/Wayland compatibility file (mod_ArchR.txt) and automatically restores it on every boot so PortMaster self-updates won't break the launcher.

==================================================
GOOD TO KNOW & HARDWARE NOTES
==================================================
• USB-C Port Is for Charging Only: The built-in Wi-Fi chip uses the processor's only USB data line, so USB adapters, keyboards, and thumb drives won't work in the USB-C port. Use Wi-Fi for SSH, wireless file transfers, and system updates.
• Wi-Fi Router Tips: The A10 Mini V2 uses a 2.4GHz-only Wi-Fi chip. If you still see drops after running the post-install script and rebooting, make sure you're connecting to a 2.4GHz network using standard WPA2 security (older chips often struggle with 5GHz or WPA3-only networks).
• Boot Time Expectation: Expect roughly 19–20 seconds from power-on to the frontend on this port.
• Linux Storage Partition Visibility: Files under /storage/.config/ (such as autostart.sh and rtl8188fu.conf) live on the Linux storage partition and will not show up in Windows File Explorer on the boot/ROM drive letters.
• Fixing Duplicate or Mislabeled Games in Your Library (gamelist.xml):
  - Duplicate File Formats: If a game shows up twice, check the system's ROM folder on your PC to make sure you don't have both a .chd and a .bin/.cue copy of the same game. Delete the larger .bin/.cue files to keep the smaller .chd version.
  - Mislabeled Titles from Scrapers: Sometimes artwork scrapers accidentally give two different games the exact same display name (for example, naming Alundra "Alundra 2", or naming a Bonus Disc the exact same title as the main game). To fix this, open the system's gamelist.xml file on your PC in a text editor (like Notepad or Notepad++), find the <path> for the mislabeled file, edit the <name> tag right below it to the correct title, and save.
  - Refreshing Cached Lists: If you edit gamelist.xml or delete duplicate ROMs on your PC and the old entries still show up on screen, either delete/rename gamelist.xml so Arch R rescans the folder fresh, or trigger a game list rescan from your launcher menu.
  - 
• Copying Pre-Made Multi-Disc Sets (e.g., Tiny Best Set: GO): Packs with pre-made .m3u playlists store their disc files inside a hidden .multi-disc folder. On Windows, make sure "Hidden items" is enabled in File Explorer's View tab before copying your game folders so the hidden disc folders transfer over with your .m3u files.

• System Updates (OTA): If a major system update in Settings > System > Updates ever resets your boot config, copy the included baseline extlinux.conf file back into the /extlinux/ folder on your SD card.

• PortMaster Updates: If PortMaster updates itself online and stops launching or displaying properly, reboot your handheld once—the startup script will automatically restore the working Arch R compatibility file.

• Games That Require an Analog Stick: Because the A10 Mini V2 has no thumbstick, PortMaster games that force left-stick movement (such as some GameMaker titles like Dijeweled Remastered) won't respond to the D-Pad out of the box. You can fix those individual games by editing their .gptk control file to map the D-Pad to the left stick (for example: up = left_analog_up). Standard D-Pad games (like Apotris, My Sudoku, and PyxelJack) work right away.

• Faster Game Switching: Turn off animations/transitions in Settings > Appearance for snappier menu and launch response.

• Device Compatibility: Built and tested specifically for the A10 Mini V2 (640×480 screen). It will likely not work on the A10 Mini V4 (which uses a 720×540 screen).
```[cite: 1, 2, 3]

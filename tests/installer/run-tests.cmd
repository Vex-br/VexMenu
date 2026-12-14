@echo off
rem VexMenu - tests for release\install.bat (the installer in the release zips).
rem
rem   Double-click, or run from a console: tests\installer\run-tests.cmd
rem
rem Everything happens in %TEMP%\vexmenu-installer-test: fake zips (small text files that carry the same
rem marker strings as the real VexMenu.asi and ViceHook.dll), fake emulator folders and fake larp folders.
rem LOCALAPPDATA and USERPROFILE point there while the installer runs, and larp, Nerr and Vodka are only
rem searched for there (VEXMENU_LARP_SEARCH: running programs and the Vodka launcher's settings aren't read then), so your real game folders are never touched. Close VIctory, darner, larp and Vodka first
rem (the installer stops when they run).
setlocal EnableExtensions DisableDelayedExpansion
set "HERE=%~dp0"
set "INSTALLER=%HERE%..\..\release\install.bat"
if not "%~1"=="" set "INSTALLER=%~f1"
if not exist "%INSTALLER%" (echo install.bat not found: "%INSTALLER%" & exit /b 1)
set "ROOT=%TEMP%\vexmenu-installer-test"
set /a PASS=0, FAIL=0
set "REAL_LOCAL=%LOCALAPPDATA%"
set "REAL_HOME=%USERPROFILE%"
rem Results go to last-run.log and the installer's own output to last-run-installer.log, beside this file.
set "LOG=%HERE%last-run-installer.log"
set "RESULTS=%HERE%last-run.log"
> "%LOG%" echo VexMenu installer test, installer output
> "%RESULTS%" echo Testing "%INSTALLER%"

echo Testing "%INSTALLER%"
echo (installer output goes to "%LOG%")
echo.

rem =============================== VIctory / darner zip ===============================

call :reset
call :zip_vd "%ROOT%\zip-vd"
mkdir "%LOCAL%\victory"
call :run "%ROOT%\zip-vd" /y
call :rc 0 "V1 fresh VIctory: succeeds"
call :same "%ROOT%\zip-vd\mods\VexMenu.asi" "%LOCAL%\victory\mods\VexMenu.asi" "V1 VexMenu.asi installed"
call :same "%ROOT%\zip-vd\mods\ViceHook.dll" "%LOCAL%\victory\mods\ViceHook.dll" "V1 ViceHook.dll installed"
call :same "%ROOT%\zip-vd\mods\VexMenu\banner.png" "%LOCAL%\victory\mods\VexMenu\banner.png" "V1 data folder installed"
call :missing "%LOCAL%\darner" "V1 darner folder not made"
call :missing "%LOCAL%\victory\VexMenu-backup" "V1 no backup when there was nothing to replace"

call :reset
call :zip_vd "%ROOT%\zip-vd"
set "M=%LOCAL%\victory\mods"
mkdir "%M%\VexMenu" "%M%\mods\VexMenu"
call :old_vexmenu "%M%\VexMenu.asi"
call :old_vexmenu "%M%\VexMenu - Copy.asi"
call :old_vexmenu "%M%\mods\VexMenu.asi"
> "%M%\ViceVI.asi" echo [ViceVI] old Vice VI Despawn Previous
> "%M%\OtherMod.asi" echo some other mod, also has a Despawn Previous row
> "%M%\ViceHook.dll" echo no .asi plugins in the ViceHook folder OLD
> "%M%\ViceHook (1).dll" echo no .asi plugins in the ViceHook folder OLD COPY
> "%M%\Other.dll" echo an unrelated dll
> "%M%\VexMenu\settings.ini" echo user=1
> "%M%\VexMenu\banner.png" echo old banner
call :run "%ROOT%\zip-vd" victory /y
call :rc 0 "V2 update with second copies: succeeds"
call :same "%ROOT%\zip-vd\mods\VexMenu.asi" "%M%\VexMenu.asi" "V2 VexMenu.asi replaced"
call :same "%ROOT%\zip-vd\mods\ViceHook.dll" "%M%\ViceHook.dll" "V2 ViceHook.dll replaced"
call :same "%ROOT%\zip-vd\mods\VexMenu\banner.png" "%M%\VexMenu\banner.png" "V2 data file replaced"
call :missing "%M%\VexMenu - Copy.asi" "V2 renamed VexMenu copy moved out"
call :missing "%M%\ViceVI.asi" "V2 Vice VI copy moved out"
call :missing "%M%\ViceHook (1).dll" "V2 ViceHook copy moved out"
call :missing "%M%\mods" "V2 mods\mods moved out"
call :exists "%M%\OtherMod.asi" "V2 another mod's .asi kept"
call :exists "%M%\Other.dll" "V2 an unrelated .dll kept"
call :has "%M%\VexMenu\settings.ini" "user=1" "V2 settings kept"
call :backup_has "%LOCAL%\victory" "VexMenu.asi" "V2 old VexMenu.asi saved"
call :backup_has "%LOCAL%\victory" "VexMenu - Copy.asi" "V2 the copy saved"
call :backup_has "%LOCAL%\victory" "ViceVI.asi" "V2 ViceVI.asi saved"
call :backup_has "%LOCAL%\victory" "ViceHook (1).dll" "V2 the ViceHook copy saved"
call :backup_has "%LOCAL%\victory" "VexMenu\settings.ini" "V2 old data folder saved"
call :only_one_vexmenu "%M%" "V2 exactly one VexMenu .asi left"

call :reset
call :zip_vd "%ROOT%\zip-vd"
set "M=%LOCAL%\victory\mods"
mkdir "%M%\Kerosene"
> "%M%\Kerosene.asi" echo [Kerosene] OLD Despawn Previous
> "%M%\Kerosene\settings.ini" echo language=pt-BR
> "%M%\Kerosene\outfits.ini" echo saved=1
call :run "%ROOT%\zip-vd" victory /y
call :rc 0 "B1 migration from upstream succeeds"
call :missing "%M%\Kerosene.asi" "B1 upstream plugin disabled"
call :backup_has "%LOCAL%\victory" "Kerosene.asi" "B1 upstream plugin backed up"
call :same "%M%\Kerosene\settings.ini" "%M%\VexMenu\settings.ini" "B1 settings copied"
call :same "%M%\Kerosene\outfits.ini" "%M%\VexMenu\outfits.ini" "B1 outfits copied"
call :same "%ROOT%\zip-vd\mods\VexMenu\banner.png" "%M%\VexMenu\banner.png" "B1 new branding installed"

call :reset
call :zip_vd "%ROOT%\zip-vd"
mkdir "%LOCAL%\victory" "%LOCAL%\darner"
call :run "%ROOT%\zip-vd" /y
call :rc 0 "V3 both found, /y: succeeds"
call :same "%ROOT%\zip-vd\mods\VexMenu.asi" "%LOCAL%\victory\mods\VexMenu.asi" "V3 VIctory installed"
call :same "%ROOT%\zip-vd\mods\VexMenu.asi" "%LOCAL%\darner\mods\VexMenu.asi" "V3 darner installed"

call :reset
call :zip_vd "%ROOT%\zip-vd"
call :run "%ROOT%\zip-vd" /y
call :rc 1 "V4 nothing found, /y: stops"
call :missing "%LOCAL%\victory" "V4 no VIctory folder made"
call :missing "%LOCAL%\darner" "V4 no darner folder made"

call :reset
call :zip_vd "%ROOT%\zip-vd"
mkdir "%LOCAL%\victory" "%LOCAL%\darner"
call :run "%ROOT%\zip-vd" darner /y
call :rc 0 "V5 darner only: succeeds"
call :exists "%LOCAL%\darner\mods\VexMenu.asi" "V5 darner installed"
call :missing "%LOCAL%\victory\mods" "V5 VIctory left alone"

call :reset
call :zip_vd "%ROOT%\zip-vd"
call :run "%ROOT%\zip-vd" larp /y
call :rc 1 "V6 unknown option: stops"

call :reset
mkdir "%ROOT%\zip-empty"
copy /y "%INSTALLER%" "%ROOT%\zip-empty\install.bat" >nul
call :run "%ROOT%\zip-empty" /y
call :rc 1 "V7 run without the zip's files: stops"

call :reset
call :zip_vd "%ROOT%\zip-vd"
mkdir "%LOCAL%\victory\VexMenu-backup\2020-01-01_000001" "%LOCAL%\victory\VexMenu-backup\2020-01-02_000001" "%LOCAL%\victory\VexMenu-backup\2020-01-03_000001" "%LOCAL%\victory\VexMenu-backup\2020-01-04_000001" "%LOCAL%\victory\VexMenu-backup\2020-01-05_000001" "%LOCAL%\victory\VexMenu-backup\keep-me"
mkdir "%LOCAL%\victory\mods\VexMenu"
> "%LOCAL%\victory\mods\VexMenu\settings.ini" echo user=1
call :run "%ROOT%\zip-vd" victory /y
call :rc 0 "V8 with old backups: succeeds"
call :count_dirs "%LOCAL%\victory\VexMenu-backup\20??-??-??_*" 3 "V8 only the newest 3 dated backups kept"
call :exists "%LOCAL%\victory\VexMenu-backup\keep-me" "V8 folders it didn't make are left alone"
call :missing "%LOCAL%\victory\VexMenu-backup\2020-01-01_000001" "V8 the oldest backup removed"

call :reset
mkdir "%LOCAL%\victory\mods"
call :zip_vd "%LOCAL%\victory\mods\VexMenu-test-victory-darner"
call :run "%LOCAL%\victory\mods\VexMenu-test-victory-darner" /y
call :rc 0 "V9 zip extracted inside the mods folder: succeeds"
call :exists "%LOCAL%\victory\mods\VexMenu.asi" "V9 installed into mods"
call :exists "%LOCAL%\victory\mods\VexMenu-test-victory-darner\install.bat" "V9 the extracted zip it ran from is left alone"

call :reset
call :zip_vd "%ROOT%\zip-vd"
call :run "%ROOT%\zip-vd" victory /y
call :rc 0 "V10 VIctory named but no folder yet: makes it and succeeds"
call :exists "%LOCAL%\victory\mods\VexMenu.asi" "V10 installed"
call :run "%ROOT%\zip-vd" victory /y
call :rc 0 "V10 run again: succeeds"
call :only_one_vexmenu "%LOCAL%\victory\mods" "V10 still one VexMenu .asi"

rem ===================================== larp zip =====================================

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_larp "%HOME%\Games\larp"
call :run "%ROOT%\zip-larp" "%HOME%\Games\larp" /y
call :rc 0 "L1 larp folder named: succeeds"
call :same "%ROOT%\zip-larp\bin\xinput1_4.dll" "%HOME%\Games\larp\bin\xinput1_4.dll" "L1 loader installed in bin"
call :same "%ROOT%\zip-larp\mods\VexMenu.asi" "%HOME%\Games\larp\mods\VexMenu.asi" "L1 VexMenu.asi in larp\mods"
call :same "%ROOT%\zip-larp\mods\ViceHook.dll" "%HOME%\Games\larp\mods\ViceHook.dll" "L1 ViceHook.dll in larp\mods"
call :exists "%HOME%\Games\larp\bin\larp.exe" "L1 larp.exe untouched"
call :has "%LOCAL%\VexMenu\installer-larp-folder.txt" "Games" "L1 larp folder remembered"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_larp "%HOME%\Desktop\GTA stuff\larp-2026.12.05"
set "VEXMENU_LARP_SEARCH=%HOME%\Desktop;%HOME%\Downloads"
call :run "%ROOT%\zip-larp" /y
call :rc 0 "L2 larp found by searching: succeeds"
call :exists "%HOME%\Desktop\GTA stuff\larp-2026.12.05\mods\VexMenu.asi" "L2 installed where it was found"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_larp "%HOME%\Desktop\larp"
call :fake_larp "%HOME%\Downloads\larp-amd"
set "VEXMENU_LARP_SEARCH=%HOME%\Desktop;%HOME%\Downloads"
call :run "%ROOT%\zip-larp" /y
call :rc 1 "L3 two larp folders found, /y: stops and asks for one"
call :missing "%HOME%\Desktop\larp\mods" "L3 nothing installed in the first"
call :missing "%HOME%\Downloads\larp-amd\mods" "L3 nothing installed in the second"

call :reset
call :fake_larp "%HOME%\larp"
call :zip_larp "%HOME%\larp"
set "VEXMENU_LARP_SEARCH=%ROOT%\nowhere"
call :run "%HOME%\larp" /y
call :rc 0 "L4 zip extracted straight into larp's folder: succeeds"
call :exists "%HOME%\larp\mods\VexMenu.asi" "L4 files in place"
call :exists "%HOME%\larp\bin\larp.exe" "L4 larp.exe untouched"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_larp "%HOME%\larp"
> "%HOME%\larp\bin\xinput1_4.dll" echo another mod's xinput
call :run "%ROOT%\zip-larp" "%HOME%\larp" /y
call :rc 0 "L5 another mod's xinput1_4.dll, /y: succeeds"
call :same "%ROOT%\zip-larp\bin\xinput1_4.dll" "%HOME%\larp\bin\xinput1_4.dll" "L5 loader in place"
call :backup_has "%HOME%\larp" "xinput1_4.dll" "L5 the other xinput1_4.dll saved"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_larp "%HOME%\larp"
call :old_vexmenu "%HOME%\larp\bin\VexMenu.asi"
> "%HOME%\larp\ViceHook.dll" echo no .asi plugins in the ViceHook folder OLD
mkdir "%HOME%\larp\mods"
call :old_vexmenu "%HOME%\larp\mods\VexMenu (2).asi"
call :run "%ROOT%\zip-larp" "%HOME%\larp\bin" /y
call :rc 0 "L6 bin folder named, files in wrong places: succeeds"
call :missing "%HOME%\larp\bin\VexMenu.asi" "L6 VexMenu.asi moved out of bin"
call :missing "%HOME%\larp\ViceHook.dll" "L6 ViceHook.dll moved out of larp's folder"
call :missing "%HOME%\larp\mods\VexMenu (2).asi" "L6 second copy moved out of mods"
call :exists "%HOME%\larp\mods\VexMenu.asi" "L6 installed in larp\mods"
call :only_one_vexmenu "%HOME%\larp\mods" "L6 exactly one VexMenu .asi left"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_larp "%HOME%\Games (x86)\larp & co!"
call :run "%ROOT%\zip-larp" "%HOME%\Games (x86)\larp & co!" /y
call :rc 0 "L7 path with spaces, brackets, an ampersand and a bang: succeeds"
call :exists "%HOME%\Games (x86)\larp & co!\mods\VexMenu.asi" "L7 installed"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_larp "%HOME%\somewhere\deep\down\larp"
call :run "%ROOT%\zip-larp" "%HOME%\somewhere\deep\down\larp" /y
set "VEXMENU_LARP_SEARCH=%ROOT%\nowhere"
call :old_vexmenu "%HOME%\somewhere\deep\down\larp\mods\VexMenu.asi"
call :run "%ROOT%\zip-larp" /y
call :rc 0 "L8 second run with no folder named: uses the remembered folder"
call :same "%ROOT%\zip-larp\mods\VexMenu.asi" "%HOME%\somewhere\deep\down\larp\mods\VexMenu.asi" "L8 updated there"

call :reset
call :zip_larp "%ROOT%\zip-larp"
mkdir "%HOME%\notlarp"
call :run "%ROOT%\zip-larp" "%HOME%\notlarp" /y
call :rc 1 "L9 a folder that isn't larp: stops"
call :missing "%HOME%\notlarp\mods" "L9 nothing installed there"

call :reset
call :zip_larp "%ROOT%\zip-larp"
set "VEXMENU_LARP_SEARCH=%ROOT%\nowhere"
call :run "%ROOT%\zip-larp" /y
call :rc 1 "L10 no larp anywhere, /y: stops"

rem ===================================== Nerr (larp zip) =====================================
rem Nerr-Windows-x64\runtime is laid out like larp's folder (bin\larp.exe, mods\ beside it); Nerr Launcher.exe is
rem one folder up. VexMenu goes into runtime, whichever of the two folders is named or found.

call :reset
call :zip_larp "%ROOT%\zip-larp"
set "NR=%HOME%\Desktop\launchers\Nerr-Windows-x64"
call :fake_nerr "%NR%"
call :run "%ROOT%\zip-larp" "%NR%" /y
call :rc 0 "N1 Nerr's folder named: succeeds"
call :same "%ROOT%\zip-larp\bin\xinput1_4.dll" "%NR%\runtime\bin\xinput1_4.dll" "N1 loader in runtime\bin"
call :same "%ROOT%\zip-larp\mods\VexMenu.asi" "%NR%\runtime\mods\VexMenu.asi" "N1 VexMenu.asi in runtime\mods"
call :same "%ROOT%\zip-larp\mods\ViceHook.dll" "%NR%\runtime\mods\ViceHook.dll" "N1 ViceHook.dll in runtime\mods"
call :exists "%NR%\runtime\mods\VexMenu\banner.png" "N1 data folder in runtime\mods"
call :missing "%NR%\mods" "N1 nothing in Nerr's own folder"
call :missing "%NR%\bin" "N1 no bin in Nerr's own folder"
call :exists "%NR%\runtime\mods\Menyoo\dxgi.dll" "N1 Menyoo's parked dxgi.dll untouched"
call :exists "%NR%\runtime\bin\larp.exe" "N1 larp.exe untouched"
call :has "%LOCAL%\VexMenu\installer-larp-folder.txt" "runtime" "N1 runtime folder remembered"

call :reset
call :zip_larp "%ROOT%\zip-larp"
set "NR=%HOME%\Desktop\launchers\Nerr-Windows-x64"
call :fake_nerr "%NR%"
call :run "%ROOT%\zip-larp" "%NR%\runtime" /y
call :rc 0 "N2 Nerr's runtime folder named: succeeds"
call :exists "%NR%\runtime\mods\VexMenu.asi" "N2 installed in runtime\mods"
call :missing "%NR%\runtime\runtime" "N2 no runtime\runtime"

call :reset
call :zip_larp "%ROOT%\zip-larp"
set "NR=%HOME%\Desktop\launchers\Nerr-Windows-x64"
call :fake_nerr "%NR%"
call :run "%ROOT%\zip-larp" "%NR%\runtime\bin" /y
call :rc 0 "N3 Nerr's runtime\bin named: succeeds"
call :exists "%NR%\runtime\mods\VexMenu.asi" "N3 installed in runtime\mods"

call :reset
call :zip_larp "%ROOT%\zip-larp"
set "NR=%HOME%\Desktop\launchers\Nerr-Windows-x64"
call :fake_nerr "%NR%"
set "VEXMENU_LARP_SEARCH=%HOME%\Desktop;%HOME%\Downloads"
call :run "%ROOT%\zip-larp" /y
call :rc 0 "N4 Nerr found by searching: succeeds"
call :exists "%NR%\runtime\mods\VexMenu.asi" "N4 installed in runtime\mods"
call :missing "%NR%\mods" "N4 nothing in Nerr's own folder"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_nerr "%HOME%\Desktop\launchers\Nerr-Windows-x64"
call :fake_larp "%HOME%\Desktop\launchers\larp"
set "VEXMENU_LARP_SEARCH=%HOME%\Desktop"
call :run "%ROOT%\zip-larp" /y
call :rc 1 "N5 Nerr and larp both found, /y: stops and asks for one"
call :missing "%HOME%\Desktop\launchers\Nerr-Windows-x64\runtime\mods\VexMenu.asi" "N5 nothing installed in Nerr"
call :missing "%HOME%\Desktop\launchers\larp\mods" "N5 nothing installed in larp"

call :reset
set "NR=%HOME%\Nerr-Windows-x64"
call :fake_nerr "%NR%"
call :zip_larp "%NR%"
call :run "%NR%" /y
call :rc 0 "N6 zip extracted into Nerr's own folder: succeeds"
call :same "%NR%\mods\VexMenu.asi" "%NR%\runtime\mods\VexMenu.asi" "N6 VexMenu.asi in runtime\mods"
call :same "%NR%\bin\xinput1_4.dll" "%NR%\runtime\bin\xinput1_4.dll" "N6 loader in runtime\bin"
call :exists "%NR%\mods\VexMenu.asi" "N6 the zip's own files left where they are"

call :reset
call :zip_larp "%ROOT%\zip-larp"
set "NR=%HOME%\Nerr-Windows-x64"
call :fake_nerr "%NR%"
mkdir "%NR%\mods\VexMenu" "%NR%\bin"
call :old_vexmenu "%NR%\mods\VexMenu.asi"
> "%NR%\mods\ViceHook.dll" echo no .asi plugins in the ViceHook folder OLD
> "%NR%\mods\VexMenu\settings.ini" echo user=1
copy /y "%ROOT%\zip-larp\bin\xinput1_4.dll" "%NR%\bin\xinput1_4.dll" >nul
call :run "%ROOT%\zip-larp" "%NR%" /y
call :rc 0 "N7 copies in Nerr's own folder: succeeds"
call :exists "%NR%\runtime\mods\VexMenu.asi" "N7 installed in runtime\mods"
call :missing "%NR%\mods\VexMenu.asi" "N7 VexMenu.asi moved out of Nerr's own folder"
call :missing "%NR%\mods\ViceHook.dll" "N7 ViceHook.dll moved out of Nerr's own folder"
call :missing "%NR%\mods\VexMenu" "N7 data folder moved out of Nerr's own folder"
call :missing "%NR%\bin\xinput1_4.dll" "N7 loader moved out of Nerr's own folder"
call :backup_has "%NR%\runtime" "VexMenu.asi" "N7 the moved VexMenu.asi saved"
call :exists "%NR%\runtime\mods\Menyoo\dxgi.dll" "N7 Menyoo untouched"

call :reset
call :zip_larp "%ROOT%\zip-larp"
set "NR=%HOME%\Nerr-Windows-x64"
call :fake_nerr "%NR%"
> "%NR%\runtime\bin\xinput1_4.dll" echo another mod's xinput
call :run "%ROOT%\zip-larp" "%NR%" /y
call :rc 0 "N8 Nerr with another mod's xinput1_4.dll, /y: succeeds"
call :same "%ROOT%\zip-larp\bin\xinput1_4.dll" "%NR%\runtime\bin\xinput1_4.dll" "N8 loader in place"
call :backup_has "%NR%\runtime" "xinput1_4.dll" "N8 the other xinput1_4.dll saved"

call :reset
call :zip_larp "%ROOT%\zip-larp"
set "NR=%HOME%\Nerr-Windows-x64"
mkdir "%NR%\runtime"
> "%NR%\Nerr Launcher.exe" echo fake
call :run "%ROOT%\zip-larp" "%NR%" /y
call :rc 1 "N9 Nerr folder without runtime\bin\larp.exe: stops"
call :missing "%NR%\runtime\mods" "N9 nothing installed"

rem ===================================== Vodka (larp zip) =====================================
rem Vodka (skuza's fork of larp) has no bin folder: the larp zip's bin\xinput1_4.dll goes beside vodka.exe, mods\
rem next to it. Vodka's own files (vodka.exe, vodka-launcher.exe, licenses\, CHANGELOG.md) are never touched.

call :reset
call :zip_larp "%ROOT%\zip-larp"
set "VK=%HOME%\Desktop\launchers\vodka"
call :fake_vodka "%VK%"
call :run "%ROOT%\zip-larp" "%VK%" /y
call :rc 0 "K1 Vodka folder named: succeeds"
call :same "%ROOT%\zip-larp\bin\xinput1_4.dll" "%VK%\xinput1_4.dll" "K1 loader beside vodka.exe"
call :same "%ROOT%\zip-larp\mods\VexMenu.asi" "%VK%\mods\VexMenu.asi" "K1 VexMenu.asi in vodka\mods"
call :same "%ROOT%\zip-larp\mods\ViceHook.dll" "%VK%\mods\ViceHook.dll" "K1 ViceHook.dll in vodka\mods"
call :exists "%VK%\mods\VexMenu\banner.png" "K1 data folder in vodka\mods"
call :missing "%VK%\bin" "K1 no bin folder made in Vodka"
call :has "%VK%\vodka.exe" "fake vodka" "K1 vodka.exe untouched"
call :has "%VK%\CHANGELOG.md" "vodka changelog" "K1 Vodka's CHANGELOG.md untouched"
call :has "%VK%\licenses\vodka-license.txt" "vodka licence" "K1 Vodka's licenses untouched"
call :missing "%VK%\licenses\VexMenu-LICENSE.txt" "K1 nothing added to Vodka's licenses"
call :missing "%VK%\VexMenu-backup" "K1 no backup when there was nothing to replace"
call :has "%LOCAL%\VexMenu\installer-vodka-folder.txt" "vodka" "K1 Vodka folder remembered"
call :missing "%LOCAL%\VexMenu\installer-larp-folder.txt" "K1 not remembered as a larp folder"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_vodka "%HOME%\Desktop\launchers\vodka"
set "VEXMENU_LARP_SEARCH=%HOME%\Desktop;%HOME%\Downloads"
call :run "%ROOT%\zip-larp" /y
call :rc 0 "K2 Vodka found by searching: succeeds"
call :exists "%HOME%\Desktop\launchers\vodka\mods\VexMenu.asi" "K2 installed where it was found"
call :exists "%HOME%\Desktop\launchers\vodka\xinput1_4.dll" "K2 loader beside vodka.exe"
call :missing "%HOME%\Desktop\launchers\vodka\bin" "K2 no bin folder made in Vodka"

call :reset
call :fake_vodka "%HOME%\vodka"
call :zip_larp "%HOME%\vodka"
call :run "%HOME%\vodka" /y
call :rc 0 "K3 zip extracted straight into Vodka's folder: succeeds"
call :same "%HOME%\vodka\bin\xinput1_4.dll" "%HOME%\vodka\xinput1_4.dll" "K3 loader copied beside vodka.exe"
call :exists "%HOME%\vodka\mods\VexMenu.asi" "K3 files in place"
call :has "%HOME%\vodka\vodka.exe" "fake vodka" "K3 vodka.exe untouched"

call :reset
call :fake_vodka "%HOME%\vodka"
call :zip_larp "%HOME%\vodka\VexMenu-test-larp"
call :run "%HOME%\vodka\VexMenu-test-larp" /y
call :rc 0 "K4 zip extracted into a folder inside Vodka's: succeeds"
call :same "%HOME%\vodka\VexMenu-test-larp\bin\xinput1_4.dll" "%HOME%\vodka\xinput1_4.dll" "K4 loader beside vodka.exe"
call :exists "%HOME%\vodka\mods\VexMenu.asi" "K4 installed in vodka\mods"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_vodka "%HOME%\vodka"
> "%HOME%\vodka\xinput1_4.dll" echo another mod's xinput
call :run "%ROOT%\zip-larp" "%HOME%\vodka" /y
call :rc 0 "K5 another mod's xinput1_4.dll, /y: succeeds"
call :same "%ROOT%\zip-larp\bin\xinput1_4.dll" "%HOME%\vodka\xinput1_4.dll" "K5 loader in place"
call :backup_has "%HOME%\vodka" "xinput1_4.dll" "K5 the other xinput1_4.dll saved"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_vodka "%HOME%\vodka"
call :run "%ROOT%\zip-larp" "%HOME%\vodka\vodka.exe" /y
call :rc 0 "K6 vodka.exe itself named (dragged): succeeds"
call :exists "%HOME%\vodka\mods\VexMenu.asi" "K6 installed beside vodka.exe"
call :exists "%HOME%\vodka\xinput1_4.dll" "K6 loader beside vodka.exe"

call :reset
call :zip_larp "%ROOT%\zip-larp"
mkdir "%HOME%\Games\GTA6\bin"
> "%HOME%\Games\GTA6\bin\vodka.exe" echo fake vodka
call :run "%ROOT%\zip-larp" "%HOME%\Games\GTA6" /y
call :rc 0 "K7 folder with bin\vodka.exe named: succeeds"
call :exists "%HOME%\Games\GTA6\bin\xinput1_4.dll" "K7 loader beside bin\vodka.exe"
call :exists "%HOME%\Games\GTA6\bin\mods\VexMenu.asi" "K7 installed in bin\mods"
call :missing "%HOME%\Games\GTA6\mods" "K7 nothing in the folder above"

call :reset
call :zip_larp "%ROOT%\zip-larp"
mkdir "%HOME%\vodka-old"
> "%HOME%\vodka-old\larp.exe" echo fake older vodka
> "%HOME%\vodka-old\vodka-launcher.exe" echo fake launcher
call :run "%ROOT%\zip-larp" "%HOME%\vodka-old" /y
call :rc 0 "K8 older Vodka (larp.exe beside vodka-launcher.exe): succeeds"
call :exists "%HOME%\vodka-old\xinput1_4.dll" "K8 loader beside larp.exe"
call :exists "%HOME%\vodka-old\mods\VexMenu.asi" "K8 installed in its mods"
call :missing "%HOME%\vodka-old\bin" "K8 no bin folder made"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_vodka "%HOME%\Desktop\launchers\vodka"
call :fake_larp "%HOME%\Desktop\launchers\larp"
set "VEXMENU_LARP_SEARCH=%HOME%\Desktop"
call :run "%ROOT%\zip-larp" /y
call :rc 1 "K9 Vodka and larp both found, /y: stops and asks for one"
call :missing "%HOME%\Desktop\launchers\vodka\mods" "K9 nothing installed in Vodka"
call :missing "%HOME%\Desktop\launchers\vodka\xinput1_4.dll" "K9 no loader in Vodka"
call :missing "%HOME%\Desktop\launchers\larp\mods" "K9 nothing installed in larp"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_vodka "%HOME%\Desktop\launchers\vodka"
call :fake_larp "%HOME%\Desktop\launchers\larp"
call :run "%ROOT%\zip-larp" "%HOME%\Desktop\launchers\larp" /y
call :rc 0 "K10 larp named with Vodka beside it: succeeds"
call :exists "%HOME%\Desktop\launchers\larp\mods\VexMenu.asi" "K10 installed in larp"
call :exists "%HOME%\Desktop\launchers\larp\bin\xinput1_4.dll" "K10 larp's loader in bin"
call :missing "%HOME%\Desktop\launchers\vodka\mods" "K10 Vodka untouched"
call :missing "%HOME%\Desktop\launchers\vodka\xinput1_4.dll" "K10 no loader in Vodka"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_vodka "%HOME%\Desktop\launchers\vodka"
call :fake_nerr "%HOME%\Desktop\launchers\Nerr-Windows-x64"
set "VEXMENU_LARP_SEARCH=%HOME%\Desktop"
call :run "%ROOT%\zip-larp" /y
call :rc 1 "K11 Vodka and Nerr both found, /y: stops and asks for one"
call :missing "%HOME%\Desktop\launchers\vodka\mods" "K11 nothing installed in Vodka"
call :missing "%HOME%\Desktop\launchers\Nerr-Windows-x64\runtime\mods\VexMenu.asi" "K11 nothing installed in Nerr"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_vodka "%HOME%\somewhere\deep\vodka"
call :run "%ROOT%\zip-larp" "%HOME%\somewhere\deep\vodka" /y
call :old_vexmenu "%HOME%\somewhere\deep\vodka\mods\VexMenu.asi"
call :run "%ROOT%\zip-larp" /y
call :rc 0 "K12 second run with no folder named: uses the remembered Vodka folder"
call :same "%ROOT%\zip-larp\mods\VexMenu.asi" "%HOME%\somewhere\deep\vodka\mods\VexMenu.asi" "K12 updated there"
call :only_one_vexmenu "%HOME%\somewhere\deep\vodka\mods" "K12 still one VexMenu .asi"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_vodka "%HOME%\Games (x86)\vodka & co!"
call :run "%ROOT%\zip-larp" "%HOME%\Games (x86)\vodka & co!" /y
call :rc 0 "K13 path with spaces, brackets, an ampersand and a bang: succeeds"
call :exists "%HOME%\Games (x86)\vodka & co!\mods\VexMenu.asi" "K13 installed"
call :exists "%HOME%\Games (x86)\vodka & co!\xinput1_4.dll" "K13 loader installed"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_vodka "%HOME%\mods-user\vodka"
mkdir "%HOME%\mods-user\mods"
> "%HOME%\mods-user\mods\ViceHook.dll" echo no .asi plugins in the ViceHook folder SOMEONE ELSE'S
call :run "%ROOT%\zip-larp" "%HOME%\mods-user\vodka" /y
call :rc 0 "K14 a mods\ViceHook.dll one folder up: succeeds"
call :exists "%HOME%\mods-user\vodka\mods\VexMenu.asi" "K14 installed in vodka\mods"
call :exists "%HOME%\mods-user\mods\ViceHook.dll" "K14 the one above is left alone"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_vodka "%HOME%\vodka"
mkdir "%HOME%\vodka\mods\VexMenu"
call :old_vexmenu "%HOME%\vodka\mods\VexMenu.asi"
call :old_vexmenu "%HOME%\vodka\mods\VexMenu - Copy.asi"
> "%HOME%\vodka\mods\VexMenu\settings.ini" echo user=1
copy /y "%ROOT%\zip-larp\bin\xinput1_4.dll" "%HOME%\vodka\xinput1_4.dll" >nul
call :run "%ROOT%\zip-larp" "%HOME%\vodka" /y
call :rc 0 "K15 update over an older install: succeeds"
call :same "%ROOT%\zip-larp\mods\VexMenu.asi" "%HOME%\vodka\mods\VexMenu.asi" "K15 VexMenu.asi replaced"
call :missing "%HOME%\vodka\mods\VexMenu - Copy.asi" "K15 second copy moved out"
call :has "%HOME%\vodka\mods\VexMenu\settings.ini" "user=1" "K15 settings kept"
call :backup_has "%HOME%\vodka" "VexMenu.asi" "K15 old VexMenu.asi saved"
call :only_one_vexmenu "%HOME%\vodka\mods" "K15 exactly one VexMenu .asi left"

call :reset
call :zip_vd "%ROOT%\zip-vd"
call :fake_vodka "%HOME%\vodka"
call :run "%ROOT%\zip-vd" vodka /y
call :rc 1 "K16 VIctory/darner zip asked for Vodka: stops"
call :missing "%HOME%\vodka\mods" "K16 nothing installed in Vodka"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_larp "%HOME%\larpcity"
>> "%HOME%\larpcity\bin\larp.exe" echo host pads: PlayStation pad connected
set "VEXMENU_TEST_OTHER_PADS=0"
call :run "%ROOT%\zip-larp" "%HOME%\larpcity" /y
call :rc 0 "S7 LarpCity (its own PlayStation reader), no other pad: succeeds"
call :missing "%HOME%\larpcity\bin\SDL3.dll" "S7 no SDL3.dll put in"
call :missing "%HOME%\larpcity\VexMenu-backup" "S7 nothing replaced, no backup"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_larp "%HOME%\larpcity"
>> "%HOME%\larpcity\bin\larp.exe" echo host pads: PlayStation pad connected
copy /y "%ROOT%\zip-larp\sdl3\SDL3.dll" "%HOME%\larpcity\bin\SDL3.dll" >nul
set "VEXMENU_TEST_OTHER_PADS=0"
call :run "%ROOT%\zip-larp" "%HOME%\larpcity" /y
call :rc 0 "S8 LarpCity with VexMenu's SDL3.dll from an earlier install: succeeds"
call :missing "%HOME%\larpcity\bin\SDL3.dll" "S8 VexMenu's SDL3.dll taken out of bin"
call :backup_has "%HOME%\larpcity" "SDL3.dll" "S8 and kept in the backup"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_larp "%HOME%\larpcity"
>> "%HOME%\larpcity\bin\larp.exe" echo host pads: PlayStation pad connected
copy /y "%ROOT%\zip-larp\sdl3\SDL3.dll" "%HOME%\larpcity\bin\SDL3.dll" >nul
set "VEXMENU_TEST_OTHER_PADS=1"
call :run "%ROOT%\zip-larp" "%HOME%\larpcity" /y
call :rc 0 "S9 LarpCity, VexMenu's SDL3.dll and a pad only SDL reads: succeeds"
call :same "%ROOT%\zip-larp\sdl3\SDL3.dll" "%HOME%\larpcity\bin\SDL3.dll" "S9 SDL3.dll kept for that pad"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_larp "%HOME%\larpcity"
>> "%HOME%\larpcity\bin\larp.exe" echo host pads: PlayStation pad connected
set "VEXMENU_TEST_OTHER_PADS=1"
call :run "%ROOT%\zip-larp" "%HOME%\larpcity" /y
call :rc 0 "S10 LarpCity without SDL3.dll and a pad only SDL reads: succeeds"
call :same "%ROOT%\zip-larp\sdl3\SDL3.dll" "%HOME%\larpcity\bin\SDL3.dll" "S10 SDL3.dll put in for that pad"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_larp "%HOME%\larpcity"
>> "%HOME%\larpcity\bin\larp.exe" echo host pads: PlayStation pad connected
> "%HOME%\larpcity\bin\SDL3.dll" echo the layer's own SDL3
set "VEXMENU_TEST_OTHER_PADS=0"
call :run "%ROOT%\zip-larp" "%HOME%\larpcity" /y
call :rc 0 "S11 LarpCity with an SDL3.dll of its own (not VexMenu's): succeeds"
call :has "%HOME%\larpcity\bin\SDL3.dll" "the layer's own SDL3" "S11 the layer's own SDL3.dll never touched"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_larp "%HOME%\larpcity"
>> "%HOME%\larpcity\bin\larp.exe" echo host pads: PlayStation pad connected
copy /y "%ROOT%\zip-larp\sdl3\SDL3.dll" "%HOME%\larpcity\bin\SDL3.dll" >nul
> "%HOME%\larpcity\bin\SDL3.keep" echo.
set "VEXMENU_TEST_OTHER_PADS=0"
call :run "%ROOT%\zip-larp" "%HOME%\larpcity" /y
call :rc 0 "S12 LarpCity, VexMenu's SDL3.dll and SDL3.keep: succeeds"
call :same "%ROOT%\zip-larp\sdl3\SDL3.dll" "%HOME%\larpcity\bin\SDL3.dll" "S12 SDL3.keep keeps it"

call :reset
call :zip_larp "%ROOT%\zip-larp"
call :fake_vodka "%HOME%\vodka"
>> "%HOME%\vodka\vodka.exe" echo host pads: PlayStation pad connected
copy /y "%ROOT%\zip-larp\sdl3\SDL3.dll" "%HOME%\vodka\SDL3.dll" >nul
set "VEXMENU_TEST_OTHER_PADS=0"
call :run "%ROOT%\zip-larp" "%HOME%\vodka" /y
call :rc 0 "S13 Vodka (its own PlayStation reader) with VexMenu's SDL3.dll: succeeds"
call :missing "%HOME%\vodka\SDL3.dll" "S13 VexMenu's SDL3.dll taken out beside vodka.exe"
set "VEXMENU_TEST_OTHER_PADS="

rem ====================================== done =======================================
set "VEXMENU_LARP_SEARCH="
echo.
echo %PASS% passed, %FAIL% failed.
>> "%RESULTS%" echo %PASS% passed, %FAIL% failed.
if %FAIL%==0 (rd /s /q "%ROOT%" 2>nul) else (echo The test folders are left in "%ROOT%". The installer's output is in "%LOG%".)
if "%~1"=="" pause
if %FAIL%==0 exit /b 0
exit /b 1


rem ===================================== helpers =====================================
:reset
set "VEXMENU_LARP_SEARCH=%ROOT%\nowhere"
set "VEXMENU_TEST_OTHER_PADS="
if exist "%ROOT%" rd /s /q "%ROOT%"
mkdir "%ROOT%\local" "%ROOT%\home\Desktop" "%ROOT%\home\Downloads" "%ROOT%\home\Documents"
set "LOCAL=%ROOT%\local"
set "HOME=%ROOT%\home"
exit /b 0

:zip_vd
mkdir "%~1\mods\VexMenu\themes" "%~1\licenses" 2>nul
copy /y "%INSTALLER%" "%~1\install.bat" >nul
> "%~1\mods\VexMenu.asi" echo [VexMenu] NEW Despawn Previous VexMenu-SingleInstance/1
> "%~1\mods\ViceHook.dll" echo no .asi plugins in the ViceHook folder NEW
> "%~1\mods\VexMenu\banner.png" echo new banner
> "%~1\mods\VexMenu\vehicles.txt" echo new vehicles
> "%~1\mods\VexMenu\themes\README.txt" echo themes
> "%~1\INSTALL.txt" echo install guide
exit /b 0

:zip_larp
call :zip_vd "%~1"
mkdir "%~1\bin" "%~1\sdl3" 2>nul
> "%~1\sdl3\SDL3.dll" echo VexMenu SDL3
> "%~1\bin\xinput1_4.dll" echo ViceHook loader NEW
exit /b 0

:fake_vodka
mkdir "%~1\licenses" "%~1\scripts" 2>nul
> "%~1\vodka.exe" echo fake vodka
> "%~1\vodka-launcher.exe" echo fake vodka launcher
> "%~1\CHANGELOG.md" echo vodka changelog
> "%~1\licenses\vodka-license.txt" echo vodka licence
exit /b 0

:fake_larp
mkdir "%~1\bin" 2>nul
> "%~1\bin\larp.exe" echo fake larp
> "%~1\series-x.cmd" echo fake
exit /b 0

:fake_nerr
mkdir "%~1\runtime\bin" "%~1\runtime\data\7952987A" "%~1\runtime\mods\Menyoo" 2>nul
> "%~1\Nerr Launcher.exe" echo fake Nerr launcher
> "%~1\runtime\bin\larp.exe" echo fake larp
> "%~1\runtime\options.ini" echo menyoo = off
> "%~1\runtime\mods\Menyoo\dxgi.dll" echo fake Menyoo proxy
exit /b 0

:old_vexmenu
> "%~1" echo [VexMenu] OLD Despawn Previous
exit /b 0

:run
set "RUNDIR=%~1"
shift
>> "%LOG%" echo ==== "%RUNDIR%" %1 %2 %3
setlocal
set "LOCALAPPDATA=%LOCAL%"
set "USERPROFILE=%HOME%"
set "OneDrive="
rem In its own cmd, so a mistake in install.bat fails that test instead of stopping the whole run.
cmd /d /c call "%RUNDIR%\install.bat" %1 %2 %3 /nopause >> "%LOG%" 2>&1
set "GOT=%ERRORLEVEL%"
endlocal & set "GOT=%GOT%"
exit /b 0

:rc
if "%GOT%"=="%~1" (call :pass "%~2") else (call :fail "%~2 [exit code %GOT%, wanted %~1]")
exit /b 0

:same
fc /b "%~1" "%~2" >nul 2>&1 && (call :pass "%~3") || (call :fail "%~3")
exit /b 0

:exists
if exist "%~1" (call :pass "%~2") else (call :fail "%~2")
exit /b 0

:missing
if not exist "%~1" (call :pass "%~2") else (call :fail "%~2")
exit /b 0

:has
findstr /l /c:"%~2" "%~1" >nul 2>&1 && (call :pass "%~3") || (call :fail "%~3")
exit /b 0

:backup_has
set "FOUND="
for /d %%B in ("%~1\VexMenu-backup\*") do if exist "%%~B\%~2" set "FOUND=1"
if defined FOUND (call :pass "%~3") else (call :fail "%~3")
exit /b 0

:count_dirs
set /a N=0
for /d %%B in ("%~1") do set /a N+=1
if %N% LEQ %~2 (call :pass "%~3") else (call :fail "%~3 [%N%]")
exit /b 0

:only_one_vexmenu
set /a N=0
for %%F in ("%~1\*.asi") do findstr /m /l /c:"[VexMenu] " "%%~F" >nul 2>&1 && set /a N+=1
if %N%==1 (call :pass "%~2") else (call :fail "%~2 [%N%]")
exit /b 0

:pass
set /a PASS+=1
echo   ok    %~1
>> "%RESULTS%" echo   ok    %~1
exit /b 0

:fail
set /a FAIL+=1
echo   FAIL  %~1
>> "%RESULTS%" echo   FAIL  %~1
exit /b 0

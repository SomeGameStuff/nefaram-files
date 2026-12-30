# Prepare local add-ons

These patches use files from your own installed copy of NEFARAM. The helper checks input and output hashes and writes archives to `ready`. It leaves your installed mods, profiles and saves alone.

```powershell
.\Prepare-LocalAddons.ps1 -Mo2Root '<portable MO2 root>'
```

The default command makes **Starting Conditions**, **Quiet SL Survival** and **Direct XP**. If a dependency has a different version, make only the matching modules with `-Module Start`, `-Module QuietNotifications`, or `-Module AdventuringXp`. Starting Conditions provides zero starting gold and the jail option. Quiet SL Survival suppresses the source mod’s automatic withdrawal text. Direct XP removes repeatable positive awards from Sex Grants Experience.

For **Practice**, use an ORD profile with the matching Static SunHelm and Skyrim Uncapper setup. Extract `interface/levelupmenu.swf` from your installed `SkyUI_SE.bsa` using a BSA browser. Pass the extracted file to the helper. It checks the exact movie before packaging it.

```powershell
.\Prepare-LocalAddons.ps1 -Mo2Root '<portable MO2 root>' -Module Practice -LevelUpMoviePath '<local SkyUI level-up movie>'
```

Install the resulting archives in MO2 above their source mods in priority. Keep a copied save for rollback. Use the rebuilt files with your installed dependencies.

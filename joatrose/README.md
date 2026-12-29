# NEFARAM: SomeGameStuff vs JoatRose

Public, static comparison of mod names and enabled states. Attribution: JoatRose for the requester-supplied `Nef_Rose_List.txt`; SomeGameStuff for the selected profile and original comparison code.

Default: custom `[NoDelete]` entries on both sides. Full view: every non-separator entry in SomeGameStuff's selected profile. Similarity suggestions never count as confirmed matches. Original names and disabled copies remain visible. No mod assets, archives, private paths, or credentials are distributed.

Open `index.html` directly or serve this directory. No remote dependencies, analytics, or build step. JSON contains both scopes and input hashes; CSV contains both scopes. `data.js` embeds the same JSON for file-based browsing.

Rebuild from the source repository:

```powershell
python tools/ModListCompare/compare_joatrose.py --rose '<path-to-Nef_Rose_List.txt>' --mo2 '<MO2-root>' --profile NEF-ORD-Asha-Test
```

The generator is original project code. Mod titles identify packages and do not grant redistribution rights to the packages. A name match does not establish compatibility, equal versions, identical optional files, or plugin load order.

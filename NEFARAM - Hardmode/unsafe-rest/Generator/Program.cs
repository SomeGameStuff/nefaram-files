using Mutagen.Bethesda;
using Mutagen.Bethesda.Plugins;
using Mutagen.Bethesda.Plugins.Records;
using Mutagen.Bethesda.Skyrim;

if (args.Length == 2 && args[0] == "integrations")
{
    Integrations.Build(args[1]);
    return;
}
if (args.Length == 2 && args[0] == "scene-xp")
{
    PlayerQuest.Build(args[1], "AHM_SceneXP", "SexGrantsExperience.esp", "SexLab.esm");
    return;
}
if (args.Length == 2 && args[0] == "interface")
{
    PlayerQuest.BuildWithController(args[1], "AHM_Interface", "AHM_InterfacePlayer",
        "TrueHUD.esl", "SkyUI_SE.esp", "MCMHelper.esp");
    return;
}
if (args.Length == 2 && args[0] == "public-decency")
{
    PublicDecency.Build(args[1]);
    return;
}
if (args.Length == 2 && args[0] == "condition-cues")
{
    PlayerQuest.Build(args[1], "AHM_ConditionCues");
    return;
}
if (args.Length == 2 && args[0] == "followers")
{
    FollowerTerms.Build(args[1]);
    return;
}
if (args.Length == 2)
{
    var archive = Mutagen.Bethesda.Archives.Archive.CreateReader(GameRelease.SkyrimSE, args[0]);
    var movie = archive.Files.Single(f => f.Path.ToString().Replace('/', '\\')
        .Equals(@"interface\levelupmenu.swf", StringComparison.OrdinalIgnoreCase));
    File.WriteAllBytes(args[1], movie.GetBytes());
    return;
}
if (args.Length == 3)
{
    Dragonsreach.Build(args[0], args[1], args[2]);
    return;
}
var output = Path.GetFullPath(args.Single());
Directory.CreateDirectory(output);
var file = Path.Combine(output, "AHM_UnsafeRest.esp");
var mod = new SkyrimMod(ModKey.FromNameAndExtension("AHM_UnsafeRest.esp"), SkyrimRelease.SkyrimSE);
mod.ModHeader.Flags |= SkyrimModHeader.HeaderFlag.Small;
mod.ModHeader.MasterReferences.Add(new MasterReference { Master = ModKey.FromNameAndExtension("Skyrim.esm") });
mod.ModHeader.MasterReferences.Add(new MasterReference { Master = ModKey.FromNameAndExtension("Audio Overhaul Skyrim.esp") });
var key = new FormKey(mod.ModKey, 0x800);
var vm = new QuestAdapter { Version = 5, ObjectFormat = 2, FileName = "AHM_RestController" };
var controller = new ScriptEntry { Name = "AHM_RestController" };
vm.Scripts.Add(controller);
var hook = new QuestFragmentAlias { Version = 5, ObjectFormat = 2 };
hook.Property.Alias = 0;
hook.Property.Object.SetTo(key);
hook.Scripts.Add(new ScriptEntry { Name = "AHM_RestPlayer", Flags = ScriptEntry.Flag.Local });
vm.Aliases.Add(hook);
var quest = new Quest(key, SkyrimRelease.SkyrimSE) {
    EditorID = "AHM_UnsafeRestQuest", Name = "Actually Hard Mode Unsafe Rest", Flags = Quest.Flag.StartGameEnabled,
    NextAliasID = 1, QuestFormVersion = 65, VirtualMachineAdapter = vm
};
var player = new QuestAlias { ID = 0, Name = "Player", Type = QuestAlias.TypeEnum.Reference, Flags = QuestAlias.Flag.AllowReserved };
player.ForcedReference.SetTo(FormKey.Factory("000014:Skyrim.esm"));
quest.Aliases.Add(player);
mod.Quests.Add(quest);
var effectAdapter = new VirtualMachineAdapter { Version = 5, ObjectFormat = 2 };
var effectScript = new ScriptEntry { Name = "AHM_WatchEffect", Flags = ScriptEntry.Flag.Local };
effectScript.Properties.Add(new ScriptObjectProperty { Name = "ControllerQuest", Object = new FormLink<ISkyrimMajorRecordGetter>(key), Alias = -1 });
effectAdapter.Scripts.Add(effectScript);
var effect = new MagicEffect(new FormKey(mod.ModKey, 0x801), SkyrimRelease.SkyrimSE) {
    EditorID = "AHM_WatchEffect", Name = "Assign Watch", Description = "Ask your paid companion to keep watch when you rest nearby.",
    CastType = CastType.FireAndForget, TargetType = TargetType.TargetActor, MagicSkill = ActorValue.None,
    Archetype = new MagicEffectArchetype { Type = MagicEffectArchetype.TypeEnum.Script },
    Flags = MagicEffect.Flag.NoArea | MagicEffect.Flag.NoDuration | MagicEffect.Flag.NoMagnitude,
    VirtualMachineAdapter = effectAdapter
};
mod.MagicEffects.Add(effect);
var power = new Spell(new FormKey(mod.ModKey, 0x802), SkyrimRelease.SkyrimSE) {
    EditorID = "AHM_WatchPower", Name = "Assign Watch", Type = SpellType.LesserPower,
    CastType = CastType.FireAndForget, TargetType = TargetType.TargetActor, ChargeTime = 0.0f, BaseCost = 0,
    Effects = { new Effect { BaseEffect = new FormLinkNullable<IMagicEffectGetter>(effect.FormKey), Data = new EffectData { Magnitude = 0, Area = 0, Duration = 0 } } }
};
mod.Spells.Add(power);
controller.Properties.Add(new ScriptObjectProperty { Name = "WatchPower", Object = new FormLink<ISkyrimMajorRecordGetter>(power.FormKey), Alias = -1 });
var warning = new SoundMarker(new FormKey(mod.ModKey, 0x803), SkyrimRelease.SkyrimSE) {
    EditorID = "AHM_BranchCrack",
    SoundDescriptor = new FormLinkNullable<ISoundDescriptorGetter>(FormKey.Factory("0458C2:Audio Overhaul Skyrim.esp"))
};
mod.SoundMarkers.Add(warning);
controller.Properties.Add(new ScriptObjectProperty { Name = "WarningSound", Object = new FormLink<ISkyrimMajorRecordGetter>(warning.FormKey), Alias = -1 });

var purseAdapter = new VirtualMachineAdapter { Version = 5, ObjectFormat = 2 };
var purseScript = new ScriptEntry { Name = "AHM_StolenPurse", Flags = ScriptEntry.Flag.Local };
purseScript.Properties.Add(new ScriptObjectProperty { Name = "ControllerQuest", Object = new FormLink<ISkyrimMajorRecordGetter>(key), Alias = -1 });
purseAdapter.Scripts.Add(purseScript);
var purse = new Mutagen.Bethesda.Skyrim.Activator(new FormKey(mod.ModKey, 0x804), SkyrimRelease.SkyrimSE) {
    EditorID = "AHM_StolenPurse", Name = "Stolen purse",
    Model = new Model { File = @"Clutter\CoinBagSmall.nif" },
    VirtualMachineAdapter = purseAdapter
};
mod.Activators.Add(purse);
controller.Properties.Add(new ScriptObjectProperty { Name = "Purse", Object = new FormLink<ISkyrimMajorRecordGetter>(purse.FormKey), Alias = -1 });
mod.WriteToBinary(file);
var check = SkyrimMod.CreateFromBinary(ModPath.FromPath(file), SkyrimRelease.SkyrimSE);
var result = check.Quests.Single();
if (!check.ModHeader.Flags.HasFlag(SkyrimModHeader.HeaderFlag.Small) ||
    !result.Flags.HasFlag(Quest.Flag.StartGameEnabled) || result.FormKey != key ||
    result.Aliases.Single().ForcedReference.FormKey != FormKey.Factory("000014:Skyrim.esm") ||
    result.VirtualMachineAdapter!.Scripts.Single().Name != "AHM_RestController" ||
    result.VirtualMachineAdapter.Aliases.Single().Scripts.Single().Name != "AHM_RestPlayer" ||
    check.SoundMarkers.Single().SoundDescriptor?.FormKey != warning.SoundDescriptor!.FormKey ||
    check.Activators.Single().VirtualMachineAdapter?.Scripts.Single().Name != "AHM_StolenPurse" ||
    result.VirtualMachineAdapter.Scripts.Single().Properties.OfType<ScriptObjectProperty>().Count() != 3 ||
    check.Spells.Single().Effects.Single().BaseEffect.FormKey != effect.FormKey ||
    check.MagicEffects.Single().VirtualMachineAdapter?.Scripts.Single().Name != "AHM_WatchEffect")
    throw new InvalidDataException("Quest round-trip validation failed");
var seqDir = Path.Combine(output, "SEQ");
Directory.CreateDirectory(seqDir);
File.WriteAllBytes(Path.Combine(seqDir, "AHM_UnsafeRest.seq"), BitConverter.GetBytes(((uint)check.ModHeader.MasterReferences.Count << 24) | key.ID));
Console.WriteLine("Verified light plugin, startup quest, player alias and SEQ.");

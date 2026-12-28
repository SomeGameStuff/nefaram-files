using Mutagen.Bethesda;
using Mutagen.Bethesda.Plugins;
using Mutagen.Bethesda.Plugins.Records;
using Mutagen.Bethesda.Skyrim;

static class PlayerQuest
{
    public static void Build(string output, string scriptName, params string[] dependencies)
    {
        Write(output, scriptName, scriptName, null, dependencies);
    }

    public static void BuildWithController(string output, string controller, string playerScript, params string[] dependencies)
    {
        Write(output, controller, playerScript, controller, dependencies);
    }

    private static void Write(string output, string pluginName, string playerScript, string? controller, string[] dependencies)
    {
        var name = pluginName + ".esp";
        var mod = new SkyrimMod(ModKey.FromNameAndExtension(name), SkyrimRelease.SkyrimSE);
        mod.ModHeader.Flags |= SkyrimModHeader.HeaderFlag.Small;
        foreach (var master in new[] { "Skyrim.esm" }.Concat(dependencies))
            mod.ModHeader.MasterReferences.Add(new MasterReference { Master = ModKey.FromNameAndExtension(master) });
        var key = new FormKey(mod.ModKey, 0x800);
        var script = new ScriptEntry { Name = playerScript, Flags = ScriptEntry.Flag.Local };
        var binding = new QuestFragmentAlias { Version = 5, ObjectFormat = 2 };
        binding.Property.Object.SetTo(key);
        binding.Property.Alias = 0;
        binding.Scripts.Add(script);
        var adapter = new QuestAdapter { Version = 5, ObjectFormat = 2 };
        adapter.Aliases.Add(binding);
        if (controller is not null)
            adapter.Scripts.Add(new ScriptEntry { Name = controller, Flags = ScriptEntry.Flag.Local });
        var quest = new Quest(key, SkyrimRelease.SkyrimSE) {
            EditorID = pluginName + "Quest", Flags = Quest.Flag.StartGameEnabled,
            NextAliasID = 1, QuestFormVersion = 65, VirtualMachineAdapter = adapter
        };
        var alias = new QuestAlias { ID = 0, Name = "Player", Type = QuestAlias.TypeEnum.Reference, Flags = QuestAlias.Flag.AllowReserved };
        alias.ForcedReference.SetTo(FormKey.Factory("000014:Skyrim.esm"));
        quest.Aliases.Add(alias);
        mod.Quests.Add(quest);
        Directory.CreateDirectory(output);
        var file = Path.Combine(output, name);
        mod.WriteToBinary(file);
        var check = SkyrimMod.CreateFromBinary(ModPath.FromPath(file), SkyrimRelease.SkyrimSE);
        var result = check.Quests.Single();
        if (!result.Flags.HasFlag(Quest.Flag.StartGameEnabled) || result.FormKey != key ||
            result.Aliases.Single().ForcedReference.FormKey != alias.ForcedReference.FormKey ||
            result.VirtualMachineAdapter?.Aliases.Single().Scripts.Single().Name != script.Name ||
            result.VirtualMachineAdapter.Scripts.SingleOrDefault()?.Name != controller)
            throw new InvalidDataException("Invalid player startup quest");
        var seq = Path.Combine(output, "SEQ");
        Directory.CreateDirectory(seq);
        File.WriteAllBytes(Path.Combine(seq, pluginName + ".seq"), BitConverter.GetBytes(((uint)check.ModHeader.MasterReferences.Count << 24) | key.ID));
        Console.WriteLine($"Verified {name} startup quest, player alias and SEQ.");
    }
}

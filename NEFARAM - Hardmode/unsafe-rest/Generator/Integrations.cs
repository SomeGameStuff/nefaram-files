using Mutagen.Bethesda;
using Mutagen.Bethesda.Plugins;
using Mutagen.Bethesda.Skyrim;

static class Integrations
{
    public static void Build(string output)
    {
        PlayerQuest.Build(output, "AHM_Integrations");
        var file = Path.Combine(output, "AHM_Integrations.esp");
        var mod = SkyrimMod.CreateFromBinary(ModPath.FromPath(file), SkyrimRelease.SkyrimSE);
        var adapter = new QuestAdapter { Version = 5, ObjectFormat = 2 };
        adapter.Scripts.Add(new ScriptEntry { Name = "AHM_StartModule", Flags = ScriptEntry.Flag.Local });
        mod.Quests.Add(new Quest(new FormKey(mod.ModKey, 0x801), SkyrimRelease.SkyrimSE) {
            EditorID = "AHM_UnboundDepartureModule", VirtualMachineAdapter = adapter,
            Flags = Quest.Flag.StartGameEnabled
        });
        mod.WriteToBinary(file);
        using var check = SkyrimMod.CreateFromBinaryOverlay(ModPath.FromPath(file), SkyrimRelease.SkyrimSE);
        if (check.Quests.Count != 2 || check.Quests.Last().FormKey.ID != 0x801 ||
            check.Quests.Last().VirtualMachineAdapter?.Scripts.Single().Name != "AHM_StartModule")
            throw new InvalidDataException("Independent start module topology changed");
        // Both startup quests have a SEQ entry; master count is zero-based mod index.
        var index = (uint)check.ModHeader.MasterReferences.Count << 24;
        File.WriteAllBytes(Path.Combine(output, "SEQ", "AHM_Integrations.seq"),
            BitConverter.GetBytes(index | 0x800).Concat(BitConverter.GetBytes(index | 0x801)).ToArray());
        Console.WriteLine("Verified independent integration alias and Unbound extension quest.");
    }
}

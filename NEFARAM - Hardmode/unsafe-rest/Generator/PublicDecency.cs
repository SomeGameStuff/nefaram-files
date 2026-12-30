using Mutagen.Bethesda;
using Mutagen.Bethesda.Plugins;
using Mutagen.Bethesda.Plugins.Records;
using Mutagen.Bethesda.Skyrim;

static class PublicDecency
{
    public static void Build(string output)
    {
        PlayerQuest.Build(output, "AHM_PublicDecency");
        var file = Path.Combine(output, "AHM_PublicDecency.esp");
        var mod = SkyrimMod.CreateFromBinary(ModPath.FromPath(file), SkyrimRelease.SkyrimSE);
        var quest = mod.Quests.Single();
        quest.Priority = 70;
        Add(mod, quest.FormKey, 0x801, "Warning", "You can't walk around town naked. Cover yourself, or I'll fine you.");
        Add(mod, quest.FormKey, 0x803, "Fine", "I warned you. That's a fine for public indecency.");
        mod.WriteToBinary(file);
        using var check = SkyrimMod.CreateFromBinaryOverlay(ModPath.FromPath(file), SkyrimRelease.SkyrimSE);
        if (check.Quests.Single().FormKey.ID != 0x800 || check.Quests.Single().Aliases.Count != 1 ||
            check.DialogTopics.Count != 2 || check.DialogTopics.Sum(t => t.Responses.Count) != 2)
            throw new InvalidDataException("Public decency quest/dialogue topology changed");
        foreach (var topic in check.DialogTopics)
        {
            var info = topic.Responses.Single();
            var expected = topic.FormKey.ID == 0x801 ? "TIF_AHM_DecencyWarning" : "TIF_AHM_DecencyFine";
            if (topic.Quest?.FormKey != quest.FormKey || (info.Responses.Single().Text.String?.Length ?? 0) < 20 ||
                info.VirtualMachineAdapter?.ScriptFragments?.OnEnd?.ScriptName != expected ||
                info.VirtualMachineAdapter.ScriptFragments.OnEnd.FragmentName != "Fragment_0" ||
                !info.Flags!.Flags.HasFlag(DialogResponses.Flag.ForceSubtitle))
                throw new InvalidDataException("Public decency response fragment or forced subtitle is missing");
        }
        Console.WriteLine("Verified 2 original guard subtitle responses, end fragments and stable v1 player alias.");
    }

    static void Add(SkyrimMod mod, FormKey quest, uint id, string name, string text)
    {
        var topic = new DialogTopic(new FormKey(mod.ModKey, id), SkyrimRelease.SkyrimSE) {
            EditorID = "AHM_Decency" + name + "Topic", Category = DialogTopic.CategoryEnum.Topic,
            Subtype = DialogTopic.SubtypeEnum.Custom, SubtypeName = new RecordType("CUST"), Priority = 70
        };
        topic.Quest.SetTo(quest);
        var scriptName = "TIF_AHM_Decency" + name;
        var vm = new DialogResponsesAdapter { Version = 5, ObjectFormat = 2,
            ScriptFragments = new ScriptFragments { FileName = scriptName,
                OnEnd = new ScriptFragment { ScriptName = scriptName, FragmentName = "Fragment_0", ExtraBindDataVersion = 1 } } };
        vm.Scripts.Add(new ScriptEntry { Name = scriptName, Flags = ScriptEntry.Flag.Local });
        var info = new DialogResponses(new FormKey(mod.ModKey, id + 1), SkyrimRelease.SkyrimSE) {
            EditorID = "AHM_Decency" + name + "Info", VirtualMachineAdapter = vm,
            Flags = new DialogResponseFlags { Flags = DialogResponses.Flag.ForceSubtitle | DialogResponses.Flag.NoLipFile }
        };
        info.Responses.Add(new DialogResponse { ResponseNumber = 1, Text = text });
        topic.Responses.Add(info);
        mod.DialogTopics.Add(topic);
    }
}

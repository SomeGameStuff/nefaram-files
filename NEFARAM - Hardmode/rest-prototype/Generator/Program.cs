using Mutagen.Bethesda;
using Mutagen.Bethesda.Plugins;
using Mutagen.Bethesda.Plugins.Records;
using Mutagen.Bethesda.Skyrim;

if (args.Length != 1) throw new ArgumentException("Specify output plugin path");
var mod = new SkyrimMod(ModKey.FromNameAndExtension("AHM_RestProbe.esp"), SkyrimRelease.SkyrimSE);
mod.ModHeader.Flags |= SkyrimModHeader.HeaderFlag.Small;
mod.ModHeader.MasterReferences.Add(new MasterReference { Master = ModKey.FromNameAndExtension("Skyrim.esm") });
var quest = new Quest(mod, "AHM_RestProbeQuest") {
    Name = "Actually Hard Mode Rest Diagnostics",
    Flags = Quest.Flag.StartGameEnabled,
    QuestFormVersion = 65, NextAliasID = 1,
    VirtualMachineAdapter = new QuestAdapter { Version = 5, ObjectFormat = 2, FileName = "AHM_RestProbe" }
};
quest.VirtualMachineAdapter.Scripts.Add(new ScriptEntry { Name = "AHM_RestProbe" });
var player = new QuestAlias { ID = 0, Name = "Player", Type = QuestAlias.TypeEnum.Reference, Flags = QuestAlias.Flag.AllowReserved };
player.ForcedReference.SetTo(FormKey.Factory("000014:Skyrim.esm"));
quest.Aliases.Add(player);
var alias = new QuestFragmentAlias { Version = 5, ObjectFormat = 2 };
alias.Property.Alias = 0;
alias.Property.Object.SetTo(quest.FormKey);
alias.Scripts.Add(new ScriptEntry { Name = "AHM_RestProbePlayer", Flags = ScriptEntry.Flag.Local });
quest.VirtualMachineAdapter.Aliases.Add(alias);
mod.Quests.Add(quest);
Directory.CreateDirectory(Path.GetDirectoryName(Path.GetFullPath(args[0]))!);
mod.WriteToBinary(args[0]);
var check = ModFactory<ISkyrimModGetter>.Importer(ModPath.FromPath(args[0]), GameRelease.SkyrimSE);
var actual = check.Quests.Single();
if (!actual.Flags.HasFlag(Quest.Flag.StartGameEnabled) || actual.VirtualMachineAdapter?.Scripts.Single().Name != "AHM_RestProbe")
    throw new InvalidDataException("Rest probe quest failed round-trip verification");
var seqDirectory = Path.Combine(Path.GetDirectoryName(Path.GetFullPath(args[0]))!, "SEQ");
Directory.CreateDirectory(seqDirectory);
File.WriteAllBytes(Path.Combine(seqDirectory, "AHM_RestProbe.seq"), BitConverter.GetBytes(((uint)check.ModHeader.MasterReferences.Count << 24) | actual.FormKey.ID));
Console.WriteLine("Validated start-enabled diagnostic quest and script attachment.");

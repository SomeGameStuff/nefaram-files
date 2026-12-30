using Mutagen.Bethesda;
using Mutagen.Bethesda.Plugins;
using Mutagen.Bethesda.Plugins.Records;
using Mutagen.Bethesda.Skyrim;

static class Dragonsreach
{
    static readonly ModKey Study = ModKey.FromNameAndExtension("paradise_halls_farengars_study.esp");
    static readonly FormKey Room = FormKey.Factory("0165A3:Skyrim.esm");
    static readonly uint[] Magic = [0xD67, 0xD68, 0xD69, 0xD71];
    static readonly uint[] Plain = [0xD65, 0xD66];

    public static void Build(string source, string winner, string output)
    {
        using var study = SkyrimMod.CreateFromBinaryOverlay(ModPath.FromPath(source), SkyrimRelease.SkyrimSE);
        using var winning = SkyrimMod.CreateFromBinaryOverlay(ModPath.FromPath(winner), SkyrimRelease.SkyrimSE);
        var header = winning.Cells.SelectMany(b => b.SubBlocks).SelectMany(s => s.Cells).Single(c => c.FormKey == Room);
        if (header.EditorID != "WhiterunDragonsreach")
            throw new InvalidDataException("Wrong cell");
        var (block, sub, cell) = (from b in study.Cells
                                 from s in b.SubBlocks
                                 from c in s.Cells
                                 where c.FormKey == Room
                                 select (b, s, c)).Single();
        var placements = cell.Temporary.OfType<IPlacedObjectGetter>().Where(p => p.FormKey.ModKey == Study)
            .ToDictionary(p => p.FormKey.ID);
        foreach (var id in Magic.Concat(Plain))
        {
            var item = placements[id];
            var expected = FormKey.Factory((Magic.Contains(id) ? "BC5FC8" : "C815DA") + ":DiaryOfMine.esm");
            if (item.Base.FormKey != expected || item.EnableParent != null || item.LinkedReferences.Count != 0 ||
                item.Owner.FormKey != FormKey.Factory("000007:Skyrim.esm") || item.MajorRecordFlagsRaw != 0 ||
                item.VirtualMachineAdapter != null)
                throw new InvalidDataException($"Unexpected placement {item.FormKey}");
        }
        foreach (var strict in new[] { true, false })
        {
            var folder = Path.Combine(output, strict ? "Strict" : "FourOnly");
            Directory.CreateDirectory(folder);
            const string name = "AHM_Dragonsreach.esp";
            var patch = new SkyrimMod(ModKey.FromNameAndExtension(name), SkyrimRelease.SkyrimSE);
            patch.ModHeader.Flags |= SkyrimModHeader.HeaderFlag.Small;

            var parent = new CellBlock { BlockNumber = block.BlockNumber, GroupType = GroupTypeEnum.InteriorCellBlock };
            var child = new CellSubBlock { BlockNumber = sub.BlockNumber, GroupType = GroupTypeEnum.InteriorCellSubBlock };
            var room = header.DeepCopy();
            room.Persistent.Clear();
            room.Temporary.Clear();
            room.NavigationMeshes.Clear();
            parent.SubBlocks.Add(child);
            child.Cells.Add(room);
            patch.Cells.Add(parent);
            var ids = strict ? Magic.Concat(Plain).ToArray() : Magic;
            foreach (var id in ids)
            {
                var copy = placements[id].DeepCopy();
                copy.SkyrimMajorRecordFlags |= SkyrimMajorRecord.SkyrimMajorRecordFlag.InitiallyDisabled;
                room.Temporary.Add(copy);
            }
            var file = Path.Combine(folder, name);
            var masters = room.EnumerateFormLinks().Select(link => link.FormKey.ModKey)
                .Append(Room.ModKey).Append(Study).Where(k => !k.IsNull).Distinct().ToHashSet();
            var ordered = study.ModHeader.MasterReferences.Select(m => m.Master).Append(Study)
                .Concat(winning.ModHeader.MasterReferences.Select(m => m.Master)).Distinct();
            foreach (var master in ordered.Where(masters.Contains))
                patch.ModHeader.MasterReferences.Add(new MasterReference { Master = master });
            patch.WriteToBinary(file);
            var check = SkyrimMod.CreateFromBinary(ModPath.FromPath(file), SkyrimRelease.SkyrimSE);
            var result = check.Cells.Single().SubBlocks.Single().Cells.Single();
            if (result.FormKey != Room || result.EditorID != header.EditorID || result.Flags != header.Flags ||
                result.LightingTemplate.FormKey != header.LightingTemplate.FormKey || result.ImageSpace.FormKey != header.ImageSpace.FormKey ||
                result.Owner.FormKey != header.Owner.FormKey || result.Location.FormKey != header.Location.FormKey || result.Temporary.Count != ids.Length || result.Persistent.Count != 0 ||
                result.Temporary.OfType<PlacedObject>().Count(p => ids.Contains(p.FormKey.ID) &&
                    p.FormKey.ModKey == Study && p.Base.FormKey == placements[p.FormKey.ID].Base.FormKey &&
                    p.SkyrimMajorRecordFlags == SkyrimMajorRecord.SkyrimMajorRecordFlag.InitiallyDisabled) != ids.Length)
                throw new InvalidDataException("Invalid Dragonsreach patch");
            Console.WriteLine($"Verified {ids.Length} disabled references in {folder}");
        }
    }
}

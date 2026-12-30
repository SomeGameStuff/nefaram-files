#include "../src/RuleLogic.h"
#include <cassert>
#include <limits>
#include <vector>
#include <iostream>

int main()
{
    using namespace AHM::Rules;
    assert(ClockMenu("Sleep/Wait Menu") && ClockMenu("MapMenu"));
    assert(!ClockMenu("InventoryMenu") && !ClockMenu("BarterMenu"));
    assert(ClockField("DateText") && ClockField("CurrentTime"));
    assert(!ClockField("Duration") && !ClockField("QuestText"));
    struct Entry { unsigned id; std::optional<double> flags; };
    std::vector<Entry> entries{{10,1.0},{11,256.0},{12,258.0},{13,64.0},{14,std::nullopt}};
    std::vector<unsigned> erased;
    auto read=[&](unsigned i) { return entries.at(i).flags; };
    auto erase=[&](unsigned i) { erased.push_back(entries.at(i).id); entries.erase(entries.begin()+i); return true; };
    assert(RemoveEffects(static_cast<unsigned>(entries.size()),read,erase));
    assert((erased==std::vector<unsigned>{12,11}));
    assert(entries.size()==3 && entries[0].id==10 && entries[1].id==13 && entries[2].id==14);
    assert(!RemoveEffects(static_cast<unsigned>(entries.size()),read,erase));
    unsigned reads=0;
    assert(!RemoveEffects(8193,[&](unsigned)->std::optional<double> { ++reads;return 256; },[](unsigned){return true;}));
    assert(reads==0);
    assert(!EffectFlag(-1.0));
    assert(!EffectFlag(std::numeric_limits<double>::quiet_NaN()));
    assert(!EffectFlag(std::numeric_limits<double>::infinity()));
    assert(!EffectFlag(4294967296.0));
    assert(!EffectFlag(std::nullopt));
    assert(EffectFlag(256.0) && EffectFlag(257.0));
    std::cout<<"PASS: native menu eligibility, stable reverse filtering, retained identifiers and invalid-input bounds.\n";
}

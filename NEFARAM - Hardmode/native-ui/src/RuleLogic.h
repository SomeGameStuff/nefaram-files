#pragma once
#include <cmath>
#include <optional>
#include <string_view>

namespace AHM::Rules
{
    constexpr bool ClockMenu(std::string_view name)
    {
        return name == "Sleep/Wait Menu" || name == "MapMenu" ||
               name == "TweenMenu" || name == "Journal Menu";
    }
    constexpr bool ClockField(std::string_view name)
    {
        return name == "DateText" || name == "CurrentTime";
    }
    inline bool EffectFlag(std::optional<double> flag)
    {
        return flag && std::isfinite(*flag) && *flag >= 0 &&
               *flag <= 4294967295.0 &&
               (static_cast<unsigned>(*flag) & 256U) != 0U;
    }
    template<class Read, class Erase>
    bool RemoveEffects(unsigned count, Read&& read, Erase&& erase)
    {
        if (count > 8192) {
            return false;
        }
        bool changed = false;
        for (auto index = count; index > 0; --index) {
            if (EffectFlag(read(index - 1))) {
                changed = erase(index - 1) || changed;
            }
        }
        return changed;
    }
}

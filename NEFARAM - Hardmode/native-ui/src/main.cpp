// Original AHM integration. Uses the installed movie's objects; ships no menu movie.
#include "PCH.h"
#include "RuleLogic.h"

namespace AHM
{
    bool hideClocks = true;
    bool hideEffects = true;

    bool ClockMenu(std::string_view menu)
    {
        return Rules::ClockMenu(menu);
    }

    bool ClockField(std::string_view name)
    {
        return Rules::ClockField(name);
    }

    void HideClockFields(RE::GFxValue& object, unsigned depth, unsigned& remaining)
    {
        if (!object.IsDisplayObject() || depth > 12 || remaining == 0) {
            return;
        }
        --remaining;
        object.VisitMembers([&](const char* name, const RE::GFxValue& value) {
            if (!name || name[0] == '_' || !value.IsDisplayObject()) {
                return;
            }
            auto child = value;
            if (ClockField(name)) {
                child.SetMember("_visible", RE::GFxValue(false));
                child.SetMember("_alpha", RE::GFxValue(0.0));
            } else {
                HideClockFields(child, depth + 1, remaining);
            }
        });
    }

    bool RemoveEffectEntries(RE::GFxValue& list, const char* flagName, bool category)
    {
        RE::GFxValue entries;
        if (!list.IsObject() || !list.GetMember("entryList", &entries) || !entries.IsArray()) {
            return false;
        }
        const bool changed = Rules::RemoveEffects(entries.GetArraySize(),
            [&](unsigned index) -> std::optional<double> {
                RE::GFxValue entry, flag;
                if (entries.GetElement(index, &entry) && entry.IsObject() &&
                    entry.GetMember(flagName, &flag) && flag.IsNumber()) {
                    return flag.GetNumber();
                }
                return std::nullopt;
            },
            [&](unsigned index) { return entries.RemoveElement(index); });
        if (changed) {
            // Original engine item identifiers inside retained entries stay intact.
            // Reset presentation selection so a removed row cannot remain selected.
            list.SetMember("selectedIndex", RE::GFxValue(category ? 1.0 : -1.0));
            list.Invoke("InvalidateData");
            list.Invoke("requestUpdate");
        }
        return changed;
    }

    void FilterEffects(RE::GFxMovie* movie)
    {
        RE::GFxValue icons, marker;
        if (!movie->GetVariable(&icons, "_root.Menu_mc._categoryListIconArt") ||
            !icons.IsArray() || !icons.GetElement(9, &marker) ||
            !marker.IsString() || std::string_view(marker.GetString()) != "mag_activeeffects") {
            return;  // Never apply a Magic filter to a shared inventory/barter component.
        }
        RE::GFxValue categories, items, lists;
        if (movie->GetVariable(&categories, "_root.Menu_mc.inventoryLists.categoryList")) {
            RemoveEffectEntries(categories, "flag", true);
        }
        if (movie->GetVariable(&items, "_root.Menu_mc.inventoryLists.itemList") &&
            RemoveEffectEntries(items, "filterFlag", false) &&
            movie->GetVariable(&lists, "_root.Menu_mc.inventoryLists")) {
            lists.Invoke("InvalidateListData");
        }
    }

    class FrameHandler final : public RE::GFxFunctionHandler
    {
    public:
        explicit FrameHandler(std::string menu) : menu_(std::move(menu)) {}
        void Call(Params& params) override
        {
            if (!params.movie) {
                return;
            }
            if (hideEffects && menu_ == "MagicMenu") {
                FilterEffects(params.movie);
            }
            if (hideClocks && ClockMenu(menu_)) {
                RE::GFxValue root;
                if (params.movie->GetVariable(&root, "_root")) {
                    unsigned remaining = 512;
                    HideClockFields(root, 0, remaining);
                }
            }
        }
    private:
        std::string menu_;
    };

    void Attach(std::string menuName)
    {
        auto* ui = RE::UI::GetSingleton();
        auto menu = ui ? ui->GetMenu(menuName.c_str()) : nullptr;
        if (!menu || !menu->uiMovie) {
            return;
        }
        auto* movie = menu->uiMovie.get();
        RE::GFxValue root, existing, depth, clip;
        if (!movie->GetVariable(&root, "_root") || !root.IsDisplayObject() ||
            (root.GetMember("AHM_RuntimeRules", &existing) && existing.IsDisplayObject())) {
            return;
        }
        if (!root.Invoke("getNextHighestDepth", &depth) || !depth.IsNumber()) {
            return;
        }
        std::array<RE::GFxValue, 2> args{ RE::GFxValue("AHM_RuntimeRules"), depth };
        if (!root.Invoke("createEmptyMovieClip", &clip, args) || !clip.IsDisplayObject()) {
            return;
        }
        auto* handler = new FrameHandler(menuName);
        RE::GFxValue function;
        movie->CreateFunction(&function, handler);
        handler->Release();
        clip.SetMember("onEnterFrame", function);
        SKSE::log::info("Attached runtime menu rules to {}", menuName);
    }

    class MenuSink final : public RE::BSTEventSink<RE::MenuOpenCloseEvent>
    {
    public:
        RE::BSEventNotifyControl ProcessEvent(const RE::MenuOpenCloseEvent* event,
            RE::BSTEventSource<RE::MenuOpenCloseEvent>*) override
        {
            if (event && event->opening) {
                std::string name(event->menuName.c_str());
                if (ClockMenu(name) || name == "MagicMenu") {
                    // One task per opening. Repeated work belongs to the movie's own
                    // frame callback; never enqueue a task recursively into its drain.
                    SKSE::GetTaskInterface()->AddUITask([name = std::move(name)] { Attach(name); });
                }
            }
            return RE::BSEventNotifyControl::kContinue;
        }
    };
    MenuSink sink;
}

SKSEPluginInfo(
    .Version = REL::Version{ 0, 3, 0, 0 },
    .Name = "AHM_RuntimeUI",
    .Author = "SomeGameStuff",
    .RuntimeCompatibility = { REL::Version{ 1, 6, 1170, 0 } }
)

SKSEPluginLoad(const SKSE::LoadInterface* skse)
{
    if (skse->IsEditor() || skse->RuntimeVersion() != REL::Version{ 1, 6, 1170, 0 }) {
        return false;
    }
    SKSE::Init(skse);
    if (auto path = SKSE::log::log_directory()) {
        *path /= "AHM_RuntimeUI.log";
        auto log = std::make_shared<spdlog::logger>("AHM_RuntimeUI",
            std::make_shared<spdlog::sinks::basic_file_sink_mt>(path->string(), true));
        spdlog::set_default_logger(std::move(log));
        spdlog::flush_on(spdlog::level::info);
    }
    AHM::hideClocks = GetPrivateProfileIntW(L"MenuRules", L"HideClocks", 1, L"Data\\SKSE\\Plugins\\AHM_RuntimeUI.ini") != 0;
    AHM::hideEffects = GetPrivateProfileIntW(L"MenuRules", L"HideActiveEffects", 1, L"Data\\SKSE\\Plugins\\AHM_RuntimeUI.ini") != 0;
    SKSE::GetMessagingInterface()->RegisterListener([](SKSE::MessagingInterface::Message* message) {
        if (message && message->type == SKSE::MessagingInterface::kDataLoaded) {
            if (auto* ui = RE::UI::GetSingleton()) {
                ui->AddEventSink<RE::MenuOpenCloseEvent>(&AHM::sink);
                SKSE::log::info("AHM_RuntimeUI initialized; runtime API integration, no replacement movies.");
            }
        }
    });
    return true;
}

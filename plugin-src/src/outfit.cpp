// Read-only outfit snapshots for the uniform shop. Resolve item categories in
// short slices on the game tick. Luau owns the collections and all edits.
#include "scarlett.hpp"
#include <charconv>
#include <cstdio>
#include <mutex>
#include <string>
#include <utility>

namespace {
vise::Host api;
vise_handle_t tick{}, subscription{};
struct Request {
    std::uint32_t id = 0, collection = 0;
    ln::CatalogCursor cursor{};
    std::vector<ln::OutfitItem> items;
};
std::mutex lock;
Request pending, active;

void VISE_CALL request(void*, vise_str_view_t, vise_str_view_t json)
{
    if (!json.data || json.len < 5 || json.len > 32 || json.data[0] != '"' || json.data[json.len-1] != '"') return;
    const char* end = json.data + json.len - 1;
    Request r;
    auto id = std::from_chars(json.data + 1, end, r.id);
    if (!r.id || id.ec != std::errc{} || id.ptr == end || *id.ptr != ' ') return;
    std::int32_t coll{};
    auto parsed = std::from_chars(id.ptr + 1, end, coll);
    if (parsed.ec != std::errc{} || parsed.ptr != end) return;
    r.collection = static_cast<std::uint32_t>(coll);
    std::lock_guard<std::mutex> guard(lock);
    pending = std::move(r);
}

void VISE_CALL update(void*, double)
{
    try {
        {
            std::lock_guard<std::mutex> guard(lock);
            if (pending.id) active = std::exchange(pending, Request{});
        }
        if (!active.id) return;
        auto& items = active.items;
        if (items.empty() && !ln::read_outfit(active.collection, items, false)) items.clear();
        if (!items.empty() && !ln::resolve_outfit(items, active.cursor)) return;

        std::string reply = "\"" + std::to_string(active.id);
        bool valid = !items.empty();
        for (const auto& it : items) {
            if (!it.slot) { valid = false; break; }
            const char* name = "";
            if (ln::item_kind(it, &name) != ln::Kind::Clothing) continue;
            char buf[40];
            std::snprintf(buf, sizeof(buf), " %08X:%08X:%08X", it.item, it.variant, it.slot);
            reply += buf;
        }
        if (!valid) reply = "\"" + std::to_string(active.id) + " error";
        active = {};
        api.emit_event("lp.outfit.items", reply + "\"", VISE_EVENT_EMIT_DEFERRED);
    } catch (...) {
        active = {};
        api.log(VISE_LOG_WARN, "leonida_outfit: could not read outfit");
    }
}
} // namespace

VISE_PLUGIN_ENTRY(const vise_host_api_v1* host, vise_plugin_info_v1* info)
{
    const vise::Host next(host);
    if (const auto rc = next.check(); rc != VISE_OK) return rc;
    if (api) return VISE_ERR_ALREADY_REGISTERED;
    if (const auto rc = vise::fill_info(info, "leonida_outfit", "1.0.0", "Leonida Patrol"); rc != VISE_OK) return rc;
    if (const auto rc = next.subscribe_event("lp.outfit.read", request, nullptr, &subscription); rc != VISE_OK) return rc;
    if (const auto rc = next.register_tick(update, nullptr, &tick); rc != VISE_OK) {
        next.unsubscribe_event(subscription);
        return rc;
    }
    api = next;
    api.log(VISE_LOG_INFO, "leonida_outfit: ready");
    return VISE_OK;
}

VISE_PLUGIN_SHUTDOWN(const vise_host_api_v1* host)
{
    if (api.get() != host) return;
    api.unsubscribe_event(subscription);
    api.unregister_tick(tick);
    std::lock_guard<std::mutex> guard(lock);
    pending = active = {};
    api = {};
}

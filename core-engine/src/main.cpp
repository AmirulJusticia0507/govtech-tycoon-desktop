#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <random>
#include <string>
#include <string_view>
#include <vector>

struct Agency {
  const char* id;
  const char* name;
  const char* short_name;
  int x, y, demand, servers;
  bool integrated;
  int staff = 0;
};

struct CitizenTicket {
  int id;
  const char* agency_id;
  const char* title;
  int age;
};

struct ActiveIncident {
  int id;
  const char* agency_id;
  std::string title;
  const char* severity;
};

struct GameState {
  int day = 1;
  long long budget = 2'500'000'000LL;
  double satisfaction = 78;
  long long quarterly_base = 500'000'000LL;
  bool cloud_research = false;
  std::vector<Agency> agencies{
      {"dukcapil", "Dukcapil", "DUK", 25, 32, 74, 2, true},
      {"dinsos", "Dinas Sosial", "SOS", 52, 24, 48, 1, false},
      {"perizinan", "Perizinan", "IZN", 73, 40, 82, 1, false},
      {"dishub", "Dishub", "HUB", 37, 67, 38, 1, true},
  };
  std::vector<CitizenTicket> tickets{
      {1, "perizinan", "Permohonan izin belum diproses", 1},
      {2, "dinsos", "Data penerima bantuan tidak sinkron", 1},
      {3, "dukcapil", "Antrean layanan kependudukan meningkat", 1},
  };
  std::vector<ActiveIncident> incidents;
};

static GameState game;
static std::string snapshot;
static std::mt19937 rng{42};

static double number_field(std::string_view source, std::string_view key, double fallback) {
  const std::string needle = "\"" + std::string(key) + "\":";
  const size_t start = source.find(needle);
  if (start == std::string_view::npos) return fallback;
  const char* value = source.data() + start + needle.size();
  char* end = nullptr;
  const double parsed = std::strtod(value, &end);
  return end == value ? fallback : parsed;
}

static std::string string_field(std::string_view source, std::string_view key) {
  const std::string needle = "\"" + std::string(key) + "\":\"";
  const size_t start = source.find(needle);
  if (start == std::string_view::npos) return {};
  const size_t value_start = start + needle.size();
  const size_t end = source.find('"', value_start);
  return end == std::string_view::npos ? std::string{} : std::string(source.substr(value_start, end - value_start));
}

static int capacity(const Agency& agency) { return agency.servers * 75 + agency.staff * 10; }

extern "C" {
void init_game() { game = GameState{}; rng.seed(42); }
void set_seed(unsigned int seed) { rng.seed(seed); }

void load_state(const char* json) {
  if (!json || *json != '{') return;
  const std::string_view source(json);
  game.day = std::max(1, static_cast<int>(number_field(source, "day", game.day)));
  game.budget = static_cast<long long>(number_field(source, "budget", game.budget));
  game.satisfaction = std::clamp(number_field(source, "satisfaction", game.satisfaction), 0.0, 100.0);
  game.cloud_research = source.find("\"cloudResearch\":true") != std::string_view::npos;
  for (auto& agency : game.agencies) {
    const std::string id = "\"id\":\"" + std::string(agency.id) + "\"";
    const size_t start = source.find(id);
    if (start == std::string_view::npos) continue;
    const size_t end = source.find('}', start);
    const auto object = source.substr(start, end == std::string_view::npos ? source.size() - start : end - start);
    agency.demand = std::max(0, static_cast<int>(number_field(object, "demand", agency.demand)));
    agency.servers = std::max(1, static_cast<int>(number_field(object, "servers", agency.servers)));
    agency.staff = std::max(0, static_cast<int>(number_field(object, "staff", agency.staff)));
    const size_t integrated = object.find("\"integrated\":");
    if (integrated != std::string_view::npos)
      agency.integrated = object.substr(integrated + 13, 4) == "true";
  }
  game.tickets.erase(std::remove_if(game.tickets.begin(), game.tickets.end(), [&](const auto& ticket) {
    const std::string marker = "\"id\":" + std::to_string(ticket.id) + ",\"agencyId\"";
    return source.find(marker) == std::string_view::npos;
  }), game.tickets.end());
  for (auto& ticket : game.tickets) {
    const size_t start = source.find("\"id\":" + std::to_string(ticket.id) + ",\"agencyId\"");
    if (start != std::string_view::npos) {
      const size_t end = source.find('}', start);
      const auto object = source.substr(start, end == std::string_view::npos ? source.size() - start : end - start);
      ticket.age = std::max(1, static_cast<int>(number_field(object, "age", ticket.age)));
    }
  }
  game.incidents.clear();
  const size_t incident_section = source.find("\"incidents\":[");
  if (incident_section != std::string_view::npos) {
    size_t cursor = incident_section + 13;
    while (cursor < source.size() && source[cursor] != ']') {
      const size_t end = source.find('}', cursor);
      if (end == std::string_view::npos) break;
      const auto object = source.substr(cursor, end - cursor);
      const std::string agency_id = string_field(object, "agencyId");
      const auto agency = std::find_if(game.agencies.begin(), game.agencies.end(), [&](const auto& item) { return agency_id == item.id; });
      const std::string title = string_field(object, "title");
      if (agency != game.agencies.end() && !title.empty())
        game.incidents.push_back({static_cast<int>(number_field(object, "id", game.day)), agency->id, title, "warning"});
      cursor = end + 1;
      if (cursor < source.size() && source[cursor] == ',') ++cursor;
    }
  }
}

void step_tick() {
  ++game.day;
  double pressure = 0;
  int integrated = 0;
  long long upkeep = 0;
  for (auto& agency : game.agencies) {
    agency.demand = std::max(10, agency.demand + (static_cast<int>(rng() % 13) - 6));
    pressure += std::max(0.0, static_cast<double>(agency.demand) / capacity(agency) - 0.8);
    integrated += agency.integrated;
    upkeep += agency.servers * 2'500'000LL + agency.staff * 1'200'000LL;
    if (agency.demand > capacity(agency) && rng() % 4 == 0) {
      const std::string title = std::string("Beban tinggi: ") + agency.name;
      const auto found = std::find_if(game.incidents.begin(), game.incidents.end(), [&](const auto& incident) { return incident.title == title; });
      if (found == game.incidents.end())
        game.incidents.push_back({game.day, agency.id, title, "warning"});
    }
  }
  for (auto& ticket : game.tickets) ++ticket.age;
  game.budget -= upkeep;
  if (game.cloud_research) game.budget += upkeep / 5;
  game.satisfaction = std::clamp(game.satisfaction + integrated * 0.08 - pressure * 1.5 - game.tickets.size() * 0.05, 0.0, 100.0);
  if (game.day % 90 == 0)
    game.budget += static_cast<long long>(game.quarterly_base * (0.5 + game.satisfaction / 100.0));
}

void dispatch_command(const char* command) {
  if (!command) return;
  if (std::strncmp(command, "integrate:", 10) == 0 && game.budget >= 150'000'000LL) {
    for (auto& agency : game.agencies) if (agency.id == std::string(command + 10) && !agency.integrated) {
      agency.integrated = true;
      game.budget -= 150'000'000LL;
    }
  } else if (std::strncmp(command, "server:", 7) == 0 && game.budget >= 250'000'000LL) {
    for (auto& agency : game.agencies) if (agency.id == std::string(command + 7)) {
      ++agency.servers;
      game.budget -= 250'000'000LL;
    }
  } else if (std::strncmp(command, "staff:", 6) == 0 && game.budget >= 60'000'000LL) {
    for (auto& agency : game.agencies) if (agency.id == std::string(command + 6)) {
      ++agency.staff;
      game.budget -= 60'000'000LL;
    }
  } else if (std::strcmp(command, "research:cloud") == 0 && !game.cloud_research && game.budget >= 500'000'000LL) {
    game.cloud_research = true;
    game.budget -= 500'000'000LL;
  } else if (std::strncmp(command, "resolve:", 8) == 0) {
    const std::string target(command + 8);
    game.incidents.erase(std::remove_if(game.incidents.begin(), game.incidents.end(), [&](const auto& incident) { return incident.title == target; }), game.incidents.end());
  } else if (std::strncmp(command, "ticket:", 7) == 0) {
    const int id = std::atoi(command + 7);
    game.tickets.erase(std::remove_if(game.tickets.begin(), game.tickets.end(), [id](const auto& ticket) { return ticket.id == id; }), game.tickets.end());
  }
}

const char* get_state_json() {
  snapshot = "{\"day\":" + std::to_string(game.day) + ",\"budget\":" + std::to_string(game.budget) +
    ",\"satisfaction\":" + std::to_string(game.satisfaction) + ",\"cloudResearch\":" +
    (game.cloud_research ? "true" : "false") + ",\"agencies\":[";
  for (size_t i = 0; i < game.agencies.size(); ++i) {
    const auto& a = game.agencies[i];
    if (i) snapshot += ',';
    snapshot += "{\"id\":\"" + std::string(a.id) + "\",\"name\":\"" + a.name +
      "\",\"short\":\"" + a.short_name + "\",\"x\":" + std::to_string(a.x) +
      ",\"y\":" + std::to_string(a.y) + ",\"demand\":" + std::to_string(a.demand) +
      ",\"capacity\":" + std::to_string(capacity(a)) + ",\"staff\":" + std::to_string(a.staff) + ",\"integrated\":" +
      (a.integrated ? "true" : "false") + ",\"servers\":" + std::to_string(a.servers) + '}';
  }
  snapshot += "],\"tickets\":[";
  for (size_t i = 0; i < game.tickets.size(); ++i) {
    const auto& ticket = game.tickets[i];
    if (i) snapshot += ',';
    snapshot += "{\"id\":" + std::to_string(ticket.id) + ",\"agencyId\":\"" + ticket.agency_id +
      "\",\"title\":\"" + ticket.title + "\",\"age\":" + std::to_string(ticket.age) + '}';
  }
  snapshot += "],\"incidents\":[";
  for (size_t i = 0; i < game.incidents.size(); ++i) {
    if (i) snapshot += ',';
    const auto& incident = game.incidents[i];
    snapshot += "{\"id\":" + std::to_string(incident.id) + ",\"agencyId\":\"" + incident.agency_id +
      "\",\"title\":\"" + incident.title + "\",\"severity\":\"" + incident.severity + "\"}";
  }
  snapshot += "]}";
  return snapshot.c_str();
}
}

#ifndef GOVTECH_NO_MAIN
int main() { init_game(); return 0; }
#endif

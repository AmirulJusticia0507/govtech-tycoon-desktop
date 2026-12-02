#define GOVTECH_NO_MAIN
#include "../src/main.cpp"

#include <cassert>
#include <cstdio>

int main() {
  init_game();
  set_seed(20261202);

  // Baseline one-year policy: clear the opening backlog, connect agencies,
  // remove the initial capacity bottleneck, then fund a cloud efficiency upgrade.
  dispatch_command("ticket:1");
  dispatch_command("ticket:2");
  dispatch_command("ticket:3");
  dispatch_command("integrate:dinsos");
  dispatch_command("integrate:perizinan");
  dispatch_command("server:perizinan");
  dispatch_command("research:cloud");

  const long long invested_budget = game.budget;
  double lowest_satisfaction = game.satisfaction;
  long long quarter_end_budget = game.budget;
  for (int day = 0; day < 360; ++day) {
    step_tick();
    const auto incidents = game.incidents;
    for (const auto& incident : incidents)
      dispatch_command(("resolve:" + incident.title).c_str());
    lowest_satisfaction = std::min(lowest_satisfaction, game.satisfaction);
    assert(game.satisfaction >= 0 && game.satisfaction <= 100);
    assert(game.budget >= 0);
    if (game.day % 90 == 0) {
      quarter_end_budget = game.budget;
      std::printf("quarter=%d day=%d budget=%lld ikm=%.1f tickets=%zu incidents=%zu\n",
                  game.day / 90, game.day, game.budget, game.satisfaction,
                  game.tickets.size(), game.incidents.size());
    }
  }
  assert(game.day == 361);
  assert(game.satisfaction >= 70);
  assert(quarter_end_budget > invested_budget);
  std::printf("campaign=360 days starting_after_investment=%lld ending_budget=%lld lowest_ikm=%.1f\n",
              invested_budget, game.budget, lowest_satisfaction);
  return 0;
}

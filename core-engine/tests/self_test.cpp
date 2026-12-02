#define GOVTECH_NO_MAIN
#include "../src/main.cpp"

#include <cassert>

int main() {
  init_game();
  const long long opening_budget = game.budget;
  dispatch_command("integrate:dinsos");
  assert(game.budget == opening_budget - 150'000'000LL);
  assert(game.agencies[1].integrated);

  const int servers = game.agencies[2].servers;
  game.budget = 10;
  dispatch_command("server:perizinan");
  assert(game.agencies[2].servers == servers);
  assert(game.budget == 10);

  init_game();
  set_seed(2026);
  const long long before_tick = game.budget;
  step_tick();
  assert(game.day == 2);
  assert(game.budget < before_tick);
  assert(game.satisfaction >= 0 && game.satisfaction <= 100);

  init_game();
  set_seed(2026);
  step_tick();
  const std::string first = get_state_json();
  init_game();
  set_seed(2026);
  step_tick();
  assert(first == get_state_json());

  for (int day = 0; day < 360; ++day) {
    step_tick();
    assert(game.satisfaction >= 0 && game.satisfaction <= 100);
  }
  return 0;
}

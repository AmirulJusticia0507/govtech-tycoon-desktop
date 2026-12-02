# Game design concept

## Player role

The player leads a city's digital transformation, balancing service quality, public trust, infrastructure, staff, and the public budget.

## Core loop

1. Review citizen tickets, service health, and the city map.
2. Expand servers and network capacity or improve agency systems.
3. Connect agencies to a shared data hub to reduce isolated workflows.
4. Respond to outages, demand surges, and security incidents.
5. Review public satisfaction and budget outcomes each quarter.

## Systems to prototype

- **Service satisfaction:** a bounded score affected by service errors, unresolved tickets, and successful integration. Exact weights need playtesting.
- **Quarterly funding:** a base allocation adjusted by recent performance, with clear limits and recovery paths.
- **Technology progression:** foundational service portals and helpdesk; shared data and resilient networks; then cloud scaling, traffic analytics, and stronger security.
- **Incidents:** outages, demand spikes, network failures, and cyberattacks that create trade-offs and time-sensitive priorities.

Numerical formulas in the original concept were not sufficiently specified for a finished game economy. Treat balance values as prototypes, define score bounds, and test for exploitability before making them production rules.

## Interface concept

- Full-window city map with pan and zoom.
- Top status bar for budget, daily cash flow, IKM, simulation date, and pause/speed controls.
- Side panel for citizen tickets, active incidents, and infrastructure status.
- Bottom navigation for infrastructure, data connections, staffing, research, and budget reports.

Keep overlays readable while allowing map drag and zoom wherever no interactive panel control is under the pointer.

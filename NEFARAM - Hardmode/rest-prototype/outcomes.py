"""Deterministic unsafe-rest outcome policy; game integration supplies evidence."""

TABLES = {
    'settlement': (('warning', 70), ('theft', 30)),
    'wilderness': (('warning', 25), ('theft', 20), ('predator', 35), ('bandit', 20)),
    'bandit': (('warning', 15), ('theft', 20), ('ambush', 50), ('kidnap', 15)),
    'den': (('warning', 20), ('predator', 80)),
    'ruin': (('warning', 30), ('patrol', 70)),
}


def select(area, roll, *, waiting=False, watching=False, protected=False,
           available=frozenset()):
    """Map a uniform integer in [0,100) to one eligible outcome.

    Unimplemented or otherwise unavailable effects become warnings. Warning is
    always available; the caller must independently verify rest eligibility.
    """
    if not isinstance(roll, int) or not 0 <= roll < 100:
        raise ValueError('roll must be an integer in [0,100)')
    for outcome, weight in TABLES[area]:
        if roll < weight:
            if outcome == 'kidnap' and (waiting or watching or protected):
                return 'warning'
            return outcome if outcome == 'warning' or outcome in available else 'warning'
        roll -= weight
    raise AssertionError('invalid outcome table')


def rest_eligible(*, menu_started, elapsed_hours, same_location, interrupted,
                  controls_available, excluded_scene, defeat_active):
    """Conservative decision for a rest whose evidence is already verified."""
    return bool(menu_started and elapsed_hours > 0 and same_location
                and not interrupted and controls_available
                and not excluded_scene and not defeat_active)

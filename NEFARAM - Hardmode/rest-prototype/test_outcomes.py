import unittest
from collections import Counter
from outcomes import TABLES, select, rest_eligible


class OutcomeTests(unittest.TestCase):
    def test_distributions(self):
        available = {'theft', 'predator', 'bandit', 'ambush', 'kidnap', 'patrol'}
        for area, table in TABLES.items():
            self.assertEqual(Counter(select(area, n, available=available) for n in range(100)),
                             Counter(dict(table)))

    def test_fallback_and_kidnapping_guards(self):
        self.assertEqual(select('bandit', 99), 'warning')
        for guard in ('waiting', 'watching', 'protected'):
            self.assertEqual(select('bandit', 99, available={'kidnap'}, **{guard: True}), 'warning')
        self.assertEqual(select('bandit', 99, available={'kidnap'}), 'kidnap')

    def test_rest_exclusions(self):
        state = dict(menu_started=True, elapsed_hours=1, same_location=True,
                     interrupted=False, controls_available=True,
                     excluded_scene=False, defeat_active=False)
        self.assertTrue(rest_eligible(**state))
        for name, value in (('menu_started', False), ('elapsed_hours', 0),
                            ('same_location', False), ('interrupted', True),
                            ('controls_available', False), ('excluded_scene', True),
                            ('defeat_active', True)):
            self.assertFalse(rest_eligible(**(state | {name: value})), name)

    def test_invalid_roll(self):
        for value in (-1, 100, 0.5):
            with self.assertRaises(ValueError):
                select('ruin', value)


if __name__ == '__main__':
    unittest.main()

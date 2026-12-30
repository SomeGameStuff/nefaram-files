import math
import unittest
from exposure import Exposure, RATES


class ExposureTests(unittest.TestCase):
    def test_split_wait_matches_single_wait(self):
        whole, split = Exposure(.5), Exposure(.5)
        whole.interval(0, 8, 'wilderness', waiting=True)
        for hour in range(8):
            split.interval(hour, hour + 1, 'wilderness', waiting=True)
        self.assertAlmostEqual(whole.accumulated, split.accumulated)
        self.assertEqual(whole.accumulated >= -math.log(.5),
                         split.accumulated >= -math.log(.5))

    def test_rates_and_watch(self):
        for area, rate in RATES.items():
            for waiting in (False, True):
                for watching in (False, True):
                    e = Exposure(.001)
                    e.interval(0, 8, area, waiting=waiting, watching=watching)
                    hourly = rate * (0.5 if waiting else 1) * (0.5 if watching else 1)
                    self.assertAlmostEqual(1 - math.exp(-e.accumulated),
                                           1 - (1 - hourly) ** 8)

    def test_protection_expires_during_rest(self):
        e = Exposure(.9, protected_until=4)
        e.interval(0, 8, 'wilderness')
        self.assertAlmostEqual(e.accumulated, -4 * math.log1p(-.04))

    def test_ineligible_and_zero_length(self):
        e = Exposure(.9)
        self.assertFalse(e.interval(0, 10, 'hostile', eligible=False))
        self.assertFalse(e.interval(5, 5, 'hostile'))
        self.assertEqual(e.accumulated, 0)

    def test_consumption_and_defeat_protection(self):
        e = Exposure(.99)
        self.assertTrue(e.interval(0, 8, 'hostile'))
        e.consume(8, .5)
        self.assertEqual(e.accumulated, 0)
        self.assertEqual(e.protected_until, 14)
        e.defeat(9, 40)
        self.assertEqual(e.protected_until, 40)
        e.defeat(10)
        self.assertEqual(e.protected_until, 40)

    def test_invalid_inputs(self):
        for threshold in (0, 1, -1, float('nan')):
            with self.assertRaises(ValueError):
                Exposure(threshold)
        with self.assertRaises(ValueError):
            Exposure(.5).interval(2, 1, 'camp')


if __name__ == '__main__':
    unittest.main()

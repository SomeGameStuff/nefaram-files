"""Offline reference model for the proposed unsafe-rest mechanic.

Times are game hours. This is not connected to Skyrim and cannot detect rest.
"""
from dataclasses import dataclass
import math

RATES = {"shelter": 0.0, "settlement": 0.005, "camp": 0.015,
         "wilderness": 0.04, "hostile": 0.08}


@dataclass
class Exposure:
    # A random uniform variate, generated once and persisted across safe rests.
    threshold: float
    accumulated: float = 0.0
    protected_until: float = 0.0

    def __post_init__(self):
        if not 0.0 < self.threshold < 1.0:
            raise ValueError("threshold must be strictly between zero and one")
        if not math.isfinite(self.accumulated) or self.accumulated < 0:
            raise ValueError("invalid accumulated exposure")

    def interval(self, start, end, area, *, waiting=False, watching=False,
                 eligible=True):
        """Accumulate one classified interval, returning whether a threshold crossed.

        Caller must split at every classification, eligibility, or watch change.
        Once crossed, caller owns the event and must reset after consuming it.
        """
        if not math.isfinite(start) or not math.isfinite(end) or end < start:
            raise ValueError("invalid interval")
        rate = RATES[area]
        if not eligible:
            return False
        hours = max(0.0, end - max(start, self.protected_until))
        rate *= 0.5 if waiting else 1.0
        rate *= 0.5 if watching else 1.0
        self.accumulated += -hours * math.log1p(-rate)
        return self.accumulated >= -math.log(self.threshold)

    def consume(self, now, new_threshold):
        """Consume one event and grant six hours of protection."""
        if not 0.0 < new_threshold < 1.0:
            raise ValueError("threshold must be strictly between zero and one")
        self.threshold = new_threshold
        self.accumulated = 0.0
        self.protected_until = max(self.protected_until, now + 6.0)

    def defeat(self, now, forced_recovery_until=0.0):
        self.protected_until = max(self.protected_until, now + 24.0,
                                   forced_recovery_until)

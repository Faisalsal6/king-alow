#!/usr/bin/env python3
"""Regression checks for job checkpoint anti-instant-completion guard."""
import unittest
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "gamemodes" / "republik.pwn"


class JobCheckpointTimingTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        source = SOURCE.read_text(encoding="utf-8")
        start = source.index("stock PerformPlayerWork(playerid)")
        end = source.index("stock CompletePlayerWork(playerid)", start)
        cls.start_work = source[start:end]
        callback_start = source.index("public OnPlayerEnterCheckpoint(playerid)")
        callback_end = source.index("public OnPlayerUpdate(playerid)", callback_start)
        cls.callback = source[callback_start:callback_end]
        cancel_start = source.index("stock CancelPlayerWorkMission(playerid)")
        cancel_end = source.index("stock PerformPlayerWork(playerid)", cancel_start)
        cls.cancel = source[cancel_start:cancel_end]

    def test_mission_start_records_server_tick(self):
        self.assertIn("gWorkMissionStartedAt[playerid] = GetTickCount();", self.start_work)

    def test_checkpoint_requires_minimum_ten_seconds(self):
        self.assertIn("GetTickCount() - gWorkMissionStartedAt[playerid] < 10000", self.callback)

    def test_timing_guard_runs_before_mission_is_cancelled_or_paid(self):
        guard = self.callback.index("GetTickCount() - gWorkMissionStartedAt[playerid] < 10000")
        cancel = self.callback.index("CancelPlayerWorkMission(playerid);")
        payout = self.callback.index("CompletePlayerWork(playerid);")
        self.assertLess(guard, cancel)
        self.assertLess(guard, payout)

    def test_cancel_resets_mission_timestamp(self):
        self.assertIn("gWorkMissionStartedAt[playerid] = 0;", self.cancel)


if __name__ == "__main__":
    unittest.main(verbosity=2)

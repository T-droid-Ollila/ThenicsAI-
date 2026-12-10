import unittest
from thenics_core.engine import AngleCycleCounter, FramingChecker, MovementEngine, joint_angle


def sample_pose():
    arr = [{"x": 0.5, "y": 0.5, "visibility": 0.98, "presence": 0.98} for _ in range(33)]
    for ix, x, y in [(11,.25,.25),(13,.45,.35),(15,.65,.45),(23,.4,.5),(25,.5,.7),(27,.65,.9)]:
        arr[ix] = {"x": x, "y": y, "visibility": .99, "presence": .99}
    return arr


class TestEngine(unittest.TestCase):
    def test_angle_90_degrees(self):
        a, b, c = {"x":.2,"y":.5}, {"x":.5,"y":.5}, {"x":.5,"y":.8}
        self.assertAlmostEqual(joint_angle(a,b,c, 800, 400), 90)

    def test_visible_side_is_ready(self):
        check = FramingChecker("push_up")
        self.assertEqual(check.evaluate(sample_pose()).status, "READY")

    def test_out_of_frame(self):
        pose = sample_pose()
        pose[15]["x"] = 1.1
        self.assertEqual(FramingChecker("push_up").evaluate(pose, "left").status, "REPOSITION")

    def test_missing_detection(self):
        self.assertEqual(FramingChecker("squat").evaluate([]).status, "NO_POSE")

    def test_full_rep_counts_once(self):
        counter = AngleCycleCounter("push_up")
        # Multiple samples allow the EMA to settle; enough time for a complete rep.
        stream = [(i * 100, 175) for i in range(5)] + [(i * 100, 70) for i in range(5,14)] + [(i * 100, 175) for i in range(14,26)]
        events = [counter.update(a,t) for t,a in stream]
        self.assertEqual(counter.count, 1)
        self.assertEqual(events.count("REP_COMPLETED"), 1)

    def test_partial_movement_does_not_count(self):
        counter = AngleCycleCounter("push_up")
        stream = [(i * 100, 175) for i in range(5)] + [(i * 100, 135) for i in range(5,15)] + [(i * 100, 175) for i in range(15,25)]
        for t, a in stream:
            counter.update(a,t)
        self.assertEqual(counter.count, 0)

    def test_gap_resets_unfinished_cycle(self):
        counter = AngleCycleCounter("push_up")
        stream = [(i * 100, 175) for i in range(5)] + [(i * 100, 70) for i in range(5,14)]
        for t,a in stream:
            counter.update(a,t)
        self.assertEqual(counter.state, "BOTTOM")
        for t in (2200,2300,2400,2500,2600,2700,2800,2900):
            counter.update(175,t)
        self.assertEqual(counter.count, 0)

    def test_movement_engine_no_pose(self):
        response = MovementEngine("squat").process({"timestamp_ms": 100, "width": 1280, "height": 720, "landmarks": []})
        self.assertEqual(response["status"], "NO_POSE")
        self.assertEqual(response["reps"], 0)

    def test_timestamps_must_increase(self):
        counter = AngleCycleCounter("squat")
        counter.update(160,100)
        with self.assertRaises(ValueError):
            counter.update(160, 99)

if __name__ == "__main__":
    unittest.main()

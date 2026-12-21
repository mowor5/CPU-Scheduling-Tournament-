import unittest
from scheduler import fcfs, sjf, rr, avg_wait

CASES = [([5], 4, (0, 0, 0)), ([5]*4, 4, (7.5, 7.5, 13.5)),
         ([6,8,7,3], 4, (10.25, 7, 13.25)), ([6,8,7,3], 20, (10.25, 7, 10.25)),
         ([6,8,7,3], 1, (10.25, 7, 13.5)), ([2,9,4,7,3], 3, (10, 6.4, 11.6))]

class Documented(unittest.TestCase):
    def test_average_waiting(self):
        for b, q, want in CASES:
            with self.subTest(bursts=b, quantum=q):
                got = tuple(avg_wait(b, s) for s in (fcfs(b), sjf(b), rr(b, q)))
                self.assertEqual(got, want)

if __name__ == "__main__":
    unittest.main()

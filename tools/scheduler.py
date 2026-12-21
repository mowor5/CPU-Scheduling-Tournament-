"""Python reference of main.asm, used to check the documented results."""
from collections import deque

def fcfs(b, order=None):
    t, slices = 0, []
    for i in order or range(len(b)):
        t += b[i]; slices.append((i, t))
    return slices

def sjf(b):
    return fcfs(b, sorted(range(len(b)), key=lambda i: b[i]))

def rr(b, q):
    left, queue, t, slices = list(b), deque(range(len(b))), 0, []
    while queue:
        i = queue.popleft(); run = min(q, left[i])
        t += run; left[i] -= run; slices.append((i, t))
        if left[i]: queue.append(i)
    return slices

def avg_wait(b, slices):
    done = {i: t for i, t in slices}
    n = len(b)
    return ((sum(done.values()) - sum(b)) * 100 + n // 2) // n / 100

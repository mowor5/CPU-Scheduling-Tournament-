"""Regenerates the themed charts in assets/."""
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
from pathlib import Path
from scheduler import *

OUT = Path(__file__).resolve().parent.parent / "assets"
INK, BRASS = "#14213d", "#b08d57"
ALG = ["#4a6fa5", "#2a7f6f", "#7d4e7e"]
NAMES = ["FCFS", "SJF", "Round Robin"]
B = [6, 8, 7, 3]
RUNS = [fcfs(B), sjf(B), rr(B, 4)]
done = [{i: t for i, t in s} for s in RUNS]
plt.rcParams.update({"font.family": "serif", "text.color": INK, "axes.labelcolor": INK,
    "xtick.color": INK, "ytick.color": INK, "axes.spines.top": False, "axes.spines.right": False})

def save(name):
    plt.tight_layout(); plt.savefig(OUT / f"{name}.png", dpi=200); plt.close()

fig, ax = plt.subplots(figsize=(9, 4.6))
for row, (slices, c) in enumerate(zip(RUNS, ALG)):
    start = 0
    for i, end in slices:
        ax.barh(row, end - start, left=start, color=c, edgecolor="white", linewidth=2)
        ax.text((start + end) / 2, row, f"P{i+1}", color="white", ha="center", va="center")
        start = end
ax.set_yticks(range(3), NAMES); ax.invert_yaxis(); ax.set_xlabel("Time units"); save("gantt")

fig, ax = plt.subplots(figsize=(9, 4.75))
for k in range(3):
    ax.bar([i + (k-1)*.27 for i in range(4)], [done[k][i] - B[i] for i in range(4)], .25, color=ALG[k], label=NAMES[k])
ax.set_xticks(range(4), ["P1", "P2", "P3", "P4"]); ax.set_ylabel("Waiting time"); ax.legend(frameon=False); save("wait")

fig, ax = plt.subplots(figsize=(9, 4.75))
for k, (lab, vals) in enumerate((("Waiting", [avg_wait(B, s) for s in RUNS]),
        ("Turnaround", [sum(d.values()) / 4 for d in done]))):
    bars = ax.bar([i + (k-.5)*.38 for i in range(3)], vals, .36, color=(INK, BRASS)[k], label=lab)
    ax.bar_label(bars, fmt="%.2f", padding=3)
ax.set_xticks(range(3), NAMES); ax.set_ylabel("Average time"); ax.legend(frameon=False); save("avg")

fig, ax = plt.subplots(figsize=(9, 4.75))
qs = range(1, 13)
ax.plot(qs, [avg_wait(B, rr(B, q)) for q in qs], color=ALG[2], marker="o", label="Round Robin")
for k in (0, 1):
    ax.axhline(avg_wait(B, RUNS[k]), color=ALG[k], linestyle="--", label=NAMES[k])
ax.set_xlabel("Time quantum"); ax.set_ylabel("Average waiting time"); ax.set_xticks(qs)
ax.legend(frameon=False); save("quantum")

fig, ax = plt.subplots(figsize=(9, 3.9)); ax.axis("off"); ax.set_xlim(0, 10); ax.set_ylim(0, 6)
def box(x, y, text, c):
    ax.text(x, y, text, ha="center", va="center", color="white",
            bbox=dict(boxstyle="round,pad=.8", fc=c, ec="none"))
def arrow(a, b):
    ax.annotate("", b, a, arrowprops=dict(arrowstyle="->", color=BRASS, lw=1.5))
box(1, 3, "1  Input", INK)
for y, t, c in zip((5, 3, 1), ("2  FCFS", "3  SJF", "4  Round Robin"), ALG):
    box(4, y, t, c); arrow((1.7, 3), (3.1, y)); arrow((4.9, y), (6.1, 3))
box(7, 3, "5  Compare", INK); box(9.1, 3, "6  Output", INK); arrow((7.8, 3), (8.4, 3))
save("flow")

"""Matplotlib port of the course animation style (animation-sources/style.py):
dark canvas, Okabe-Ito hues, STIX Two typefaces, 1920x1080 at 30 fps."""

import os

os.environ.setdefault("MPLBACKEND", "Agg")
import matplotlib as mpl
import matplotlib.pyplot as plt
from matplotlib.animation import FFMpegWriter
from matplotlib.colors import LinearSegmentedColormap

BG = "#111418"
INK = "#E4E6E9"
MUTED = "#BAC2CC"
FAINT = "#8F9AA8"
GRID = "#536175"
BLUE = "#56B4E9"
VERMILION = "#E69F00"
GREEN = "#009E73"
ORANGE = "#F0E442"
PURPLE = "#CC79A7"

DENSITY = LinearSegmentedColormap.from_list("density", [
    "#000004", "#160B39", "#420A68", "#6A176E", "#932667", "#BC3754",
    "#DD513A", "#F37819", "#FCA50A", "#F6D746", "#FCFFA4"])

FPS = 30
W, H, DPI = 16.0, 9.0, 120

mpl.rcParams.update({
    "font.family": "STIX Two Text",
    "mathtext.fontset": "stix",
    "font.size": 22,
    "axes.facecolor": BG,
    "figure.facecolor": BG,
    "savefig.facecolor": BG,
    "axes.edgecolor": INK,
    "axes.labelcolor": INK,
    "xtick.color": INK,
    "ytick.color": INK,
    "text.color": INK,
    "axes.linewidth": 1.2,
    "axes.spines.top": False,
    "axes.spines.right": False,
})


def figure():
    return plt.figure(figsize=(W, H), dpi=DPI)


def writer():
    return FFMpegWriter(fps=FPS, codec="libx264",
                        extra_args=["-pix_fmt", "yuv420p", "-crf", "18"])


def save(anim, fig, stem, poster_frame=-1, nframes=None):
    """Write <stem>.mp4 and the poster <stem>.png (default: last frame)."""
    here = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", ".cache", "board-animations")
    os.makedirs(here, exist_ok=True)
    anim.save(os.path.join(here, stem + ".mp4"), writer=writer(), dpi=DPI)
    if nframes is not None:
        anim._func(poster_frame % nframes)
    fig.savefig(os.path.join(here, stem + ".png"), dpi=DPI)

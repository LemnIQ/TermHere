"""Finder layout for dmgbuild. Match the coordinate system in background.swift."""
import os

stage = defines["stage"]
app = os.path.join(stage, "TermHere.app")
files = [app]
symlinks = {"Applications": "/Applications"}
icon = os.path.join(app, "Contents", "Resources", "TermHere.icns")
background = os.path.join(stage, "terminal.png")
window_rect = ((220, 180), (640, 440))
icon_locations = {"TermHere.app": (160, 158), "Applications": (480, 158)}
icon_size = 128
text_size = 14
format = "UDZO"

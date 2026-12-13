#!/usr/bin/env python3
"""Buat assets/mock/quiz.json (15 soal) dari dataset planets_updated.csv.

Jalankan dari root repo: python tools/generate_quiz.py
Script hanya memakai standard library, tidak butuh pandas.
"""

from __future__ import annotations

import csv
import json
import random
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CSV_PATH = ROOT / "api/database/seeders/data/planets_updated.csv"
OUT_PATH = ROOT / "assets/mock/quiz.json"

META = {
    "Mercury": {"id": "mercury", "name": "Merkurius"},
    "Venus": {"id": "venus", "name": "Venus"},
    "Earth": {"id": "earth", "name": "Bumi"},
    "Mars": {"id": "mars", "name": "Mars"},
    "Jupiter": {"id": "jupiter", "name": "Jupiter"},
    "Saturn": {"id": "saturn", "name": "Saturnus"},
    "Uranus": {"id": "uranus", "name": "Uranus"},
    "Neptune": {"id": "neptune", "name": "Neptunus"},
}

ORDER = ["mercury", "venus", "earth", "mars", "jupiter", "saturn", "uranus", "neptune"]


def value(row: dict[str, str], prefix: str) -> str:
    for key, val in row.items():
        if key and key.strip().lower().startswith(prefix.lower()):
            return (val or "").strip()
    return ""


def number(row: dict[str, str], prefix: str) -> float:
    raw = value(row, prefix).replace(",", "").replace(" ", "")
    try:
        return float(raw)
    except ValueError:
        return 0.0


def fmt_int(number_value: float) -> str:
    return f"{int(round(number_value)):,}".replace(",", ".")


def load_planets() -> list[dict[str, object]]:
    if not CSV_PATH.is_file():
        raise SystemExit(f"Dataset tidak ditemukan: {CSV_PATH}")

    planets: list[dict[str, object]] = []
    with CSV_PATH.open(newline="", encoding="utf-8-sig") as handle:
        for row in csv.DictReader(handle):
            english = value(row, "Planet")
            meta = META.get(english)
            if meta is None:
                continue
            planets.append(
                {
                    "id": meta["id"],
                    "name": meta["name"],
                    "english": english,
                    "diameter": number(row, "Diameter"),
                    "gravity": number(row, "Surface Gravity"),
                    "distance": number(row, "Distance from Sun"),
                    "moons": int(round(number(row, "Number of Moons"))),
                    "temp": number(row, "Mean Temperature"),
                }
            )
    return planets


def make_question(
    prompt: str,
    correct: str,
    distractors: list[str],
    seed: int,
) -> dict[str, object]:
    choices: list[str] = []
    for option in [correct, *distractors]:
        if option not in choices:
            choices.append(option)

    if len(choices) < 4:
        raise SystemExit(f"Soal tidak punya 4 pilihan unik: {prompt}")

    random.Random(seed).shuffle(choices)
    return {"q": prompt, "choices": choices, "answer": choices.index(correct)}


def main() -> None:
    planets = load_planets()
    quiz: dict[str, list[dict[str, object]]] = {pid: [] for pid in ORDER}
    sequence = 0

    def add(planet_id: str, prompt: str, correct: str, distractors: list[str]) -> None:
        nonlocal sequence
        sequence += 1
        quiz[planet_id].append(make_question(prompt, correct, distractors, sequence))

    largest_diameter = max(planets, key=lambda p: p["diameter"])
    largest_gravity = max(planets, key=lambda p: p["gravity"])
    most_moons = max(planets, key=lambda p: p["moons"])
    hottest = max(planets, key=lambda p: p["temp"])
    closest = min(planets, key=lambda p: p["distance"])
    farthest = max(planets, key=lambda p: p["distance"])
    smallest = min(planets, key=lambda p: p["diameter"])

    add(
        str(largest_diameter["id"]),
        "Planet dengan diameter terbesar adalah?",
        str(largest_diameter["name"]),
        ["Saturnus", "Uranus", "Neptunus"],
    )
    add(
        str(largest_gravity["id"]),
        "Planet dengan gravitasi permukaan terbesar adalah?",
        str(largest_gravity["name"]),
        ["Neptunus", "Saturnus", "Bumi"],
    )

    moons_desc = sorted(planets, key=lambda p: p["moons"], reverse=True)
    add(
        str(most_moons["id"]),
        "Planet dengan jumlah bulan terbanyak menurut dataset adalah?",
        f"{most_moons['name']} ({most_moons['moons']} bulan)",
        [f"{p['name']} ({p['moons']} bulan)" for p in moons_desc[1:4]],
    )

    temp_desc = sorted(planets, key=lambda p: p["temp"], reverse=True)
    add(
        str(hottest["id"]),
        "Planet dengan suhu rata-rata tertinggi adalah?",
        f"{hottest['name']} ({fmt_int(hottest['temp'])} C)",
        [f"{p['name']} ({fmt_int(p['temp'])} C)" for p in temp_desc[1:4]],
    )

    add(
        str(closest["id"]),
        "Planet yang paling dekat dengan Matahari adalah?",
        str(closest["name"]),
        ["Venus", "Bumi", "Mars"],
    )
    add(
        str(farthest["id"]),
        "Planet yang paling jauh dari Matahari adalah?",
        str(farthest["name"]),
        ["Uranus", "Saturnus", "Jupiter"],
    )

    diameter_asc = sorted(planets, key=lambda p: p["diameter"])
    add(
        str(smallest["id"]),
        "Planet dengan diameter terkecil adalah?",
        f"{smallest['name']} ({fmt_int(smallest['diameter'])} km)",
        [f"{p['name']} ({fmt_int(p['diameter'])} km)" for p in diameter_asc[1:4]],
    )

    for planet in planets:
        correct = f"{fmt_int(planet['diameter'])} km"
        distractors = [
            f"{fmt_int(other['diameter'])} km"
            for other in planets
            if other["id"] != planet["id"]
        ][:3]
        add(
            str(planet["id"]),
            f"Berapa diameter {planet['name']}?",
            correct,
            distractors,
        )

    OUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    OUT_PATH.write_text(
        json.dumps(quiz, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    total = sum(len(items) for items in quiz.values())
    print(f"Menulis {total} soal ke {OUT_PATH}")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Build normalized Wordle Drawer assets from the documented MIT sources."""

from __future__ import annotations

import argparse
import csv
import io
import re
import urllib.request
from pathlib import Path


ACCEPTED_URL = "https://raw.githubusercontent.com/tabatkins/wordle-list/main/words"
COMMON_URL = (
    "https://raw.githubusercontent.com/filiph/english_words/master/"
    "data/word-freq-top5000.csv"
)
WORD_PATTERN = re.compile(r"^[a-z]{5}$")

# A conservative, manually reviewed filter for profanity and identity slurs
# present in broad word-game dictionaries. This is intentionally not presented
# as an exhaustive content-moderation list.
EXCLUDED_WORDS = {
    "bitch",
    "boobs",
    "busty",
    "chink",
    "cocks",
    "cunts",
    "dicks",
    "dildo",
    "faggy",
    "fucks",
    "gooks",
    "horny",
    "kikes",
    "milfs",
    "nigga",
    "nigger",
    "penis",
    "porno",
    "pussy",
    "sluts",
    "spics",
    "whore",
}


def read_text(path: Path | None, url: str) -> str:
    if path is not None:
        return path.read_text(encoding="utf-8")
    with urllib.request.urlopen(url, timeout=30) as response:
        return response.read().decode("utf-8")


def normalized_words(source: str) -> list[str]:
    result: list[str] = []
    seen: set[str] = set()
    for raw_line in source.splitlines():
        word = raw_line.strip().lower()
        if (
            WORD_PATTERN.fullmatch(word)
            and word not in EXCLUDED_WORDS
            and word not in seen
        ):
            seen.add(word)
            result.append(word)
    return result


def ranked_common_words(source: str, accepted: set[str]) -> list[str]:
    result: list[str] = []
    seen: set[str] = set()
    for row in csv.DictReader(io.StringIO(source)):
        word = row["Word"].strip().lower()
        if word in accepted and word not in EXCLUDED_WORDS and word not in seen:
            seen.add(word)
            result.append(word)
    return result


def write_words(path: Path, words: list[str]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(words) + "\n", encoding="ascii")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--accepted-source", type=Path)
    parser.add_argument("--common-source", type=Path)
    parser.add_argument(
        "--output-directory",
        type=Path,
        default=Path(__file__).resolve().parents[1] / "assets" / "words",
    )
    args = parser.parse_args()

    accepted = normalized_words(read_text(args.accepted_source, ACCEPTED_URL))
    accepted_set = set(accepted)
    common = ranked_common_words(
        read_text(args.common_source, COMMON_URL), accepted_set
    )

    if len(accepted) < 8_000:
        raise RuntimeError(f"Accepted list is unexpectedly small: {len(accepted)}")
    if len(common) < 100:
        raise RuntimeError(f"Common list is unexpectedly small: {len(common)}")

    write_words(args.output_directory / "accepted_guesses.txt", accepted)
    write_words(args.output_directory / "common_words.txt", common)
    print(f"Wrote {len(accepted)} accepted and {len(common)} ranked common words.")


if __name__ == "__main__":
    main()

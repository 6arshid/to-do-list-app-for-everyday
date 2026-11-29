"""Adds or updates strings in the three ARB files at once.

The ARB files in lib/core/l10n/arb/ stay the source of truth; this only saves
typing each key three times and keeps the files in the same order.

    python tool/l10n_merge.py batch.json
    flutter gen-l10n

The batch is a JSON object: one entry per key with the description for
translators ("d"), the three texts, and optionally placeholder types ("p"):

    {
      "tasksDeleted": {
        "d": "Snackbar after deleting several tasks.",
        "p": {"count": "int"},
        "en": "{count} tasks deleted.",
        "fa": "{count} کار حذف شد.",
        "da": "{count} opgaver slettet."
      }
    }
"""

import io
import json
import sys
from collections import OrderedDict

ARB_DIR = "lib/core/l10n/arb"
LOCALES = ("en", "fa", "da")


def load(locale):
    with io.open("%s/app_%s.arb" % (ARB_DIR, locale), encoding="utf-8") as f:
        return json.load(f, object_pairs_hook=OrderedDict)


def save(locale, data):
    with io.open("%s/app_%s.arb" % (ARB_DIR, locale), "w", encoding="utf-8", newline="\n") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        f.write("\n")


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    with io.open(sys.argv[1], encoding="utf-8") as f:
        batch = json.load(f, object_pairs_hook=OrderedDict)

    arbs = {locale: load(locale) for locale in LOCALES}
    added = updated = 0
    for key, entry in batch.items():
        missing = [k for k in ("d",) + LOCALES if k not in entry]
        if missing:
            sys.exit("%s is missing %s" % (key, ", ".join(missing)))
        if key in arbs["en"]:
            updated += 1
        else:
            added += 1
        for locale in LOCALES:
            arbs[locale][key] = entry[locale]
        meta = OrderedDict(description=entry["d"])
        if entry.get("p"):
            meta["placeholders"] = OrderedDict(
                (name, OrderedDict(type=kind)) for name, kind in entry["p"].items()
            )
        arbs["en"]["@" + key] = meta
        # Keep each metadata entry right after its message.
        arbs["en"].move_to_end(key)
        arbs["en"].move_to_end("@" + key)
        for locale in ("fa", "da"):
            arbs[locale].move_to_end(key)

    for locale in LOCALES:
        save(locale, arbs[locale])
    print("%d added, %d updated" % (added, updated))


if __name__ == "__main__":
    main()

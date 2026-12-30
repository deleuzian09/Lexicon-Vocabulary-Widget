#!/usr/bin/env python3
"""Asks Claude for new words, adds them to Words.json without repeats, and reinstalls the widget.

    python3 add-words.py 200            add 200 words and reinstall
    python3 add-words.py 200 --no-install

Needs Claude Code (the `claude` command), signed in. It counts against your Claude usage.
"""
import json, os, re, shutil, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
WORDS = os.path.join(HERE, "Words.json")
BATCH = 60


def find_claude():
    path = shutil.which("claude") or os.path.expanduser("~/.local/bin/claude")
    if not os.path.exists(path):
        sys.exit("Claude Code is not installed. Run this once, then type `claude` and sign in:\n"
                 "  curl -fsSL https://claude.ai/install.sh | bash")
    return path


def same_root(word, known):
    """True for a repeat, or a near-repeat such as Obdurate / Obduracy."""
    if word in known:
        return True
    for other in known:
        n = len(os.path.commonprefix([word, other]))
        if n >= 6 and n >= min(len(word), len(other)) - 3:
            return True
    return False


def check(item, known):
    """Returns a clean entry, or None if the item is unusable."""
    try:
        word, part, definition, example, say = (item[k].strip() for k in
                                                ("word", "part", "definition", "example", "say"))
        synonyms = [s.strip() for s in item.get("synonyms", []) if isinstance(s, str)]
    except (KeyError, TypeError, AttributeError):
        return None
    if not re.fullmatch(r"[A-Za-z][A-Za-z' -]{2,19}", word) or part not in ("adjective", "noun", "verb"):
        return None
    if not (10 <= len(definition) <= 90 and 5 <= len(example) <= 90 and 2 <= len(say) <= 40):
        return None
    if word.lower()[:6] in definition.lower() or same_root(word.lower(), known):
        return None
    return {"word": word[0].upper() + word[1:], "part": part, "family": "-", "theme": "-",
            "avoid": synonyms, "definition": definition, "example": example, "say": say}


def ask(claude, count, words):
    prompt = f"""Give me {count} more words for a vocabulary game: sophisticated academic and literary English,
the diction of a 19th-century philosophical treatise. Only real words you are certain of, found in
major dictionaries. A mix of adjectives, nouns and verbs. No proper names.

Answer with a JSON array only. Each element:
{{"word": "Meticulous", "part": "adjective", "definition": "at most 80 characters, never using the word itself",
"example": "a short sentence using the word, at most 80 characters",
"say": "British pronunciation spelled out, stressed syllable in capitals, e.g. muh-TIK-yoo-luhs",
"synonyms": ["words from the list below that mean nearly the same"]}}

Use British spelling. Do not repeat any of these, or another form of one:
{", ".join(w["word"] for w in words)}"""
    with tempfile.TemporaryDirectory() as empty:
        # Claude only has to write text, so it gets no tools: it cannot run commands or touch files.
        result = subprocess.run([claude, "-p", "--tools", "", "--strict-mcp-config"], input=prompt,
                                capture_output=True, text=True, cwd=empty, timeout=900)
    if result.returncode != 0:
        sys.exit("Claude could not answer:\n" + (result.stderr or result.stdout).strip())
    text = result.stdout
    try:
        items = json.loads(text[text.index("["):text.rindex("]") + 1])
    except ValueError:
        return []
    return items if isinstance(items, list) else []


def save(words):
    text = "[\n" + ",\n".join(json.dumps(w, ensure_ascii=False) for w in words) + "\n]\n"
    with open(WORDS + ".new", "w", encoding="utf-8") as f:
        f.write(text)
    os.replace(WORDS + ".new", WORDS)


def main():
    numbers = [a for a in sys.argv[1:] if a.isdigit()]
    wanted = int(numbers[0]) if numbers else 100
    claude = find_claude()
    with open(WORDS, encoding="utf-8") as f:
        words = json.load(f)
    shutil.copy(WORDS, WORDS + ".backup")
    known = {w["word"].lower() for w in words}
    added = empty_rounds = 0
    while added < wanted and empty_rounds < 3:
        print(f"Asking Claude… ({added} of {wanted} so far)", flush=True)
        before = added
        for item in ask(claude, min(BATCH, wanted - added + 10), words):
            entry = check(item, known)
            if entry and added < wanted:
                words.append(entry)   # always at the end: the saved game counts on it
                known.add(entry["word"].lower())
                added += 1
        save(words)
        empty_rounds = empty_rounds + 1 if added == before else 0
    print(f"Added {added} words. The Lexicon now has {len(words)}.")
    if added and "--no-install" not in sys.argv:
        subprocess.run(["bash", os.path.join(HERE, "install.sh")], check=True)


if __name__ == "__main__":
    main()

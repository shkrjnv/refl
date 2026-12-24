"""Speak the words of the lexical bank (docs/05, «Озвучка»).

    content-build words --to-speak content | python3 tools/speech/words.py \
        --model kokoro-v1.0.onnx --voices voices-v1.0.bin \
        --whisper sherpa-onnx-whisper-base.en --out content/audio

Reads `lemma<TAB>American IPA` lines. Each word is spoken from the IPA of its
card, so the button and the transcription cannot disagree. The recording is
trimmed, brought to one loudness and recognised back; a word that is not
heard as itself is spoken again at other speeds, and is left out and listed if
that does not help. Good words are added to `words.tsv`, which content-build
reads.

Python, because Kokoro ships as a Python package; this runs by hand and is not
part of any build. Needs ffmpeg and:
    pip install kokoro-onnx==0.6.1 sherpa-onnx==2.0.4 numpy
"""

import argparse
import re
import subprocess
import sys
import wave
from pathlib import Path

import numpy as np

VOICE = "af_heart"
MODEL = "kokoro-v1.0"
RATE = 24_000
SPEEDS = (0.9, 0.8, 1.0, 0.7)
# «Listen.»: the voice slurs a short word at the very start of a recording,
# so the word is spoken after a lead that is then cut off.
LEAD = "lˈɪsən. "
# The bank's IPA in the symbols the American voices were trained on.
SYMBOLS = [
    (".", ""), ("t̬", "ɾ"), ("tʃ", "ʧ"), ("dʒ", "ʤ"), ("r", "ɹ"),
    ("eɪ", "A"), ("aɪ", "I"), ("oʊ", "O"), ("aʊ", "W"), ("ɔɪ", "Y"),
    ("ɝː", "ɜɹ"), ("ɚ", "əɹ"), ("e", "ɛ"), ("ː", ""),
]
VOWELS = "AIOWYæɑɔɛəɜiɪuʊʌ"


def phonemes(ipa: str) -> str:
    """What Kokoro reads for the IPA of a card."""
    text = ipa
    for ours, theirs in SYMBOLS:
        text = text.replace(ours, theirs)
    if "ˈ" not in text and " " not in text:
        text = "ˈ" + text
    # The stress mark stands before the vowel, not before the syllable. The
    # final period makes a word on its own end like one.
    return re.sub(rf"([ˈˌ])([^{VOWELS}ˈˌ ]*)", r"\2\1", text) + "."


def after_lead(audio: np.ndarray) -> np.ndarray | None:
    """What follows the last pause of 120 ms or more; None without one."""
    frame = RATE // 100
    level = np.array(
        [np.abs(audio[i : i + frame]).max() for i in range(0, len(audio) - frame, frame)]
    )
    quiet = level < 0.02 * level.max()
    end = len(quiet) - 1
    while end > 0 and quiet[end]:
        end -= 1
    run = 0
    for i in range(end, 0, -1):
        run = run + 1 if quiet[i] else 0
        if run >= 12:
            return trim(audio[(i + run - 6) * frame :])
    return None


def trim(audio: np.ndarray) -> np.ndarray:
    """Cuts the silence, leaving 60 ms before and 120 ms after the word."""
    loud = np.flatnonzero(np.abs(audio) > 0.01 * np.abs(audio).max())
    start = max(0, loud[0] - RATE * 60 // 1000)
    end = min(len(audio), loud[-1] + RATE * 120 // 1000)
    return audio[start:end]


def heard(recognizer, audio: np.ndarray) -> str:
    pad = np.zeros(RATE // 2, dtype=np.float32)
    audio = np.concatenate([pad, audio, pad])
    at_16k = np.arange(0, len(audio), RATE / 16_000)
    audio = np.interp(at_16k, np.arange(len(audio)), audio).astype(np.float32)
    stream = recognizer.create_stream()
    stream.accept_waveform(16_000, audio)
    recognizer.decode_stream(stream)
    return re.sub(r"[^a-z' -]", "", stream.result.text.lower()).strip()


def write_mp3(audio: np.ndarray, path: Path) -> None:
    """MP3, not Opus: older iPhones do not play Opus files."""
    wav = path.with_suffix(".wav")
    # The integrated loudness of a one-second word is not defined well, so
    # the level is set by the loudest 50 ms.
    window = RATE // 20
    power = np.convolve(audio**2, np.ones(window) / window, mode="valid").max()
    audio = np.clip(audio * (0.16 / np.sqrt(power)), -0.98, 0.98)
    with wave.open(str(wav), "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes((audio * 32767).astype("<i2").tobytes())
    subprocess.run(
        ["ffmpeg", "-v", "error", "-y", "-i", wav, "-map_metadata", "-1",
         "-fflags", "+bitexact", "-flags:a", "+bitexact", "-b:a", "48k", path],
        check=True,
    )
    wav.unlink()


def main() -> int:
    parser = argparse.ArgumentParser()
    for name in ("model", "voices", "whisper", "out"):
        parser.add_argument(f"--{name}", type=Path, required=True)
    args = parser.parse_args()

    import sherpa_onnx
    from kokoro_onnx import Kokoro

    kokoro = Kokoro(str(args.model), str(args.voices))
    name = args.whisper.name.removeprefix("sherpa-onnx-whisper-")
    recognizer = sherpa_onnx.OfflineRecognizer.from_whisper(
        encoder=str(args.whisper / f"{name}-encoder.int8.onnx"),
        decoder=str(args.whisper / f"{name}-decoder.int8.onnx"),
        tokens=str(args.whisper / f"{name}-tokens.txt"),
        language="en",
    )

    manifest = args.out / "words.tsv"
    rows = {}
    if manifest.exists():
        for line in manifest.read_text().splitlines()[1:]:
            lemma, ipa, key = line.split("\t")
            rows[lemma, ipa] = key
    (args.out / "words").mkdir(parents=True, exist_ok=True)

    def sounds_like(text: str, lemma: str) -> bool:
        """`write` may be heard as `right`, and `see` as the letter C."""
        speak = kokoro.tokenizer.phonemize
        return text == lemma or speak(text, "en-us") == speak(lemma, "en-us")

    failed = []
    for line in sys.stdin.read().splitlines():
        lemma, ipa = line.split("\t")
        slug = re.sub(r"[^a-z0-9]+", "-", lemma.lower()).strip("-")
        # `live` and `read` sound by meaning: a second IPA is a second file.
        key, n = f"words/{slug}", 2
        while key in rows.values() and rows.get((lemma, ipa)) != key:
            key, n = f"words/{slug}-{n}", n + 1
        said = []
        # With the lead first; the few words it spoils are tried without.
        for lead, speed in [(lead, speed) for lead in (LEAD, "") for speed in SPEEDS]:
            audio, _ = kokoro.create(
                lead + phonemes(ipa),
                voice=VOICE,
                speed=speed,
                lang="en-us",
                is_phonemes=True,
            )
            audio = np.asarray(audio, dtype=np.float32)
            audio = after_lead(audio) if lead else trim(audio)
            if audio is None:
                said.append("no pause after the lead")
                continue
            said.append(heard(recognizer, audio))
            if said[-1] and sounds_like(said[-1], lemma.lower()):
                write_mp3(audio, args.out / f"{key}.mp3")
                rows[lemma, ipa] = key
                break
        else:
            failed.append(f"{lemma} /{ipa}/: heard {said}")

    body = "".join(f"{l}\t{i}\t{k}\n" for (l, i), k in sorted(rows.items()))
    manifest.write_text("lemma\tipa_us\tfile\n" + body)
    print(f"{len(rows)} words in {manifest}; voice {VOICE}, model {MODEL}")
    for line in failed:
        print("not added:", line)
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())

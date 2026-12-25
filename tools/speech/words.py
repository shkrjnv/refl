"""Speak the words of the lexical bank and the catalogue (docs/05, «Озвучка»).

    content-build words --to-speak content | python3 tools/speech/words.py \
        --model kokoro-v1.0.onnx --voices voices-v1.0.bin \
        --whisper sherpa-onnx-whisper-base.en \
        --second sherpa-onnx-whisper-small.en --out content/audio

Reads `lemma<TAB>American IPA` lines, or the list of `word-import sounds`,
which also names the file, the parts of speech and whether the reading is a
guess; the list of recordings then has the same columns. Each word is spoken from the IPA of its
card, so the button and the transcription cannot disagree. The recording is
trimmed, brought to one loudness and recognised back; a word that is not
heard as itself is spoken again at other speeds for the second, larger
recogniser, and is left out and listed if that does not help. Good words are added to `words.tsv`, which content-build
reads.

Python, because Kokoro ships as a Python package; this runs by hand and is not
part of any build. Needs ffmpeg and:
    pip install kokoro-onnx==0.6.1 sherpa-onnx==2.0.4 onnx numpy
"""

import argparse
import re
import subprocess
import sys
import tempfile
import wave
from collections.abc import Iterator
from pathlib import Path
from typing import NamedTuple

import numpy as np

VOICE = "af_heart"
MODEL = "kokoro-v1.0"
COLUMNS = ("lemma", "ipa_us", "file", "pos", "guess")
RATE = 24_000
SPEEDS = (0.9, 0.8, 1.0)
# «Listen.»: the voice slurs a short word at the very start of a recording,
# so the word is spoken after a lead that is then cut off.
LEAD = "lˈɪsən."
# Frames per symbol, inside the model.
FRAMES = "/encoder/Clip_output_0"
# Words in one reading.
BATCH = 20
# The model takes 510 symbols at once; twenty phrases can be longer.
SYMBOLS_AT_ONCE = 400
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


# Sounds that Americans do not tell apart, or that espeak writes in two ways.
SAME = [
    ("[ˈˌː .,]", ""), ("ʤ", "dʒ"), ("ʧ", "tʃ"), ("A", "eɪ"), ("I", "aɪ"), ("O", "oʊ"),
    ("W", "aʊ"), ("Y", "ɔɪ"), ("ɾ", "d"), ("ɚ", "əɹ"), ("ɜɹ?", "əɹ"), ("ᵻ", "ɪ"), ("ɐ", "ə"),
    ("ɹ+", "ɹ"), ("ʊɹ", "ɔɹ"), ("æɹ", "ɛɹ"), ("ɔ(?![ɹɪ])", "ɑ"),
]


def ear(sounds: str) -> str:
    """How the sounds of a word are compared: `marry` and `Mary` are one."""
    for written, same in SAME:
        sounds = re.sub(written, same, sounds)
    return sounds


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
    return re.sub(r"[^a-z0-9' -]", "", stream.result.text.lower()).strip(" -")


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


def distance(a: str, b: str) -> int:
    row = list(range(len(b) + 1))
    for i, x in enumerate(a, 1):
        last, row[0] = row[0], i
        for j, y in enumerate(b, 1):
            last, row[j] = row[j], min(row[j] + 1, row[j - 1] + 1, last + (x != y))
    return row[-1]


def recognizer(folder: Path, threads: int):  # noqa: ANN201
    import sherpa_onnx

    name = folder.name.removeprefix("sherpa-onnx-whisper-")
    return sherpa_onnx.OfflineRecognizer.from_whisper(
        encoder=str(folder / f"{name}-encoder.int8.onnx"),
        decoder=str(folder / f"{name}-decoder.int8.onnx"),
        tokens=str(folder / f"{name}-tokens.txt"),
        language="en",
        num_threads=threads,
    )


class Word(NamedTuple):
    lemma: str
    ipa: str
    key: str = ""
    pos: str = ""
    guess: str = ""


class Studio:
    def __init__(self, args: argparse.Namespace) -> None:
        import onnx
        import onnxruntime
        from kokoro_onnx import Kokoro

        # The model knows how long every symbol lasts but does not say so:
        # its duration tensor becomes a second output, and words are cut out
        # of a reading exactly, without looking for pauses.
        model = onnx.load(str(args.model))
        frames = onnx.helper.make_tensor_value_info(FRAMES, onnx.TensorProto.FLOAT, None)
        model.graph.output.append(frames)
        options = onnxruntime.SessionOptions()
        options.intra_op_num_threads = args.threads
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "model.onnx"
            onnx.save(model, path)
            self.session = onnxruntime.InferenceSession(str(path), options)
            self.kokoro = Kokoro.from_session(self.session, str(args.voices))
        self.style = self.kokoro.get_voice_style(VOICE)
        self.quick, self.careful = (
            recognizer(folder, args.threads) for folder in (args.whisper, args.second)
        )

    def spelled(self, text: str) -> str:
        return ear(self.kokoro.tokenizer.phonemize(text, "en-us"))

    def script(self, word: Word) -> str:
        """The symbols to read. A word without a transcription is read from
        its spelling."""
        if word.ipa:
            return phonemes(word.ipa)
        return self.kokoro.tokenizer.phonemize(word.lemma, "en-us").rstrip(" .") + "."

    def sounds_like(self, text: str, word: Word) -> bool:
        """`write` may be heard as `right`, and `see` as the letter C. In a
        longer word a sound in five may differ: the recogniser guesses the
        spelling. A Latin name it has never met is only heard roughly."""
        if not text:
            return False
        if text == word.lemma.lower():
            return True
        ours = {self.spelled(word.lemma)} | ({ear(phonemes(word.ipa))} if word.ipa else set())
        theirs = self.spelled(text)
        part = 3 if word.guess else 5
        return any(distance(o, theirs) <= len(o) // part for o in ours)

    def batches(self, words: list[Word]) -> Iterator[list[Word]]:
        batch, size = [], 0
        for word in words:
            length = len(self.script(word)) + 1
            if batch and (len(batch) == BATCH or size + length > SYMBOLS_AT_ONCE):
                yield batch
                batch, size = [], 0
            batch.append(word)
            size += length
        if batch:
            yield batch

    def speak(self, scripts: list[str], speed: float) -> list[np.ndarray]:
        """The scripts in one reading, cut apart."""
        ids = [self.kokoro.tokenizer.tokenize(script + " ") for script in scripts]
        tokens = [0, *(i for part in ids for i in part), 0]
        audio, frames = self.session.run(
            None,
            {
                "tokens": np.array([tokens], dtype=np.int64),
                "style": np.asarray(self.style[len(tokens) - 3], dtype=np.float32),
                "speed": np.array([speed], dtype=np.float32),
            },
        )
        audio = np.asarray(audio, dtype=np.float32).reshape(-1)
        edges = np.concatenate([[0], np.cumsum(frames.reshape(-1))])
        edges = (edges * len(audio) / edges[-1]).astype(int)
        # A word is cut from the middle of the pause before it to the middle of
        # the pause after it: the consonants at its ends start early and end
        # late. A script ends with a period and a space, the pause.
        pauses, at = [0], 1
        for part in ids:
            at += len(part)
            pauses.append((edges[at - 2] + edges[at]) // 2)
        return [trim(audio[a:b]) for a, b in zip(pauses, pauses[1:], strict=False)]

    def together(self, words: list[Word]) -> list[np.ndarray | None]:
        """Several words in one reading, much faster than one by one."""
        parts = self.speak([LEAD, *(self.script(word) for word in words)], SPEEDS[0])
        return [
            part if self.sounds_like(heard(self.quick, part), word) else None
            for part, word in zip(parts[1:], words, strict=True)
        ]

    def alone(self, word: Word) -> tuple[np.ndarray | None, list[str]]:
        said = []
        # With the lead first; the few words it spoils are tried without.
        for lead, speed in [(lead, speed) for lead in ([LEAD], []) for speed in SPEEDS]:
            audio = self.speak([*lead, self.script(word)], speed)[-1]
            said.append(heard(self.careful, audio))
            if self.sounds_like(said[-1], word):
                return audio, said
        return None, said


def main() -> int:
    parser = argparse.ArgumentParser()
    for name in ("model", "voices", "whisper", "second", "out"):
        parser.add_argument(f"--{name}", type=Path, required=True)
    parser.add_argument("--threads", type=int, default=2)
    args = parser.parse_args()
    studio = Studio(args)

    lines = [line for line in sys.stdin.read().splitlines() if not line.startswith("lemma\t")]
    # `'s` and `'re` are endings, not words.
    asked = [Word(*line.split("\t")) for line in lines if not line.startswith("'")]
    named = any(word.key for word in asked)
    columns = COLUMNS if named else COLUMNS[:3]

    manifest = args.out / "words.tsv"
    rows = {}
    if manifest.exists():
        for line in manifest.read_text().splitlines()[1:]:
            word = Word(*line.split("\t"))
            rows[word.lemma, word.ipa] = word
    taken = {word.key for word in rows.values()}

    def keep(word: Word, audio: np.ndarray) -> None:
        slug = re.sub(r"[^a-z0-9]+", "-", word.lemma.lower()).strip("-")
        # `live` and `record` sound by meaning: a second IPA is a second file.
        key, n = word.key or f"words/{slug}", 2
        while key in taken:
            key, n = f"words/{slug}-{n}", n + 1
        file = args.out / f"{key}.mp3"
        file.parent.mkdir(parents=True, exist_ok=True)
        write_mp3(audio, file)
        taken.add(key)
        rows[word.lemma, word.ipa] = word._replace(key=key)

    todo = [word for word in asked if (word.lemma, word.ipa) not in rows]
    failed, done = [], 0
    for batch in studio.batches(todo):
        for word, audio in zip(batch, studio.together(batch), strict=True):
            if audio is None:
                audio, said = studio.alone(word)
            if audio is None:
                failed.append(f"{word.lemma}\t{word.ipa}\theard {said}")
            else:
                keep(word, audio)
        done += len(batch)
        # After every batch, so that an interrupted run goes on from here.
        body = ["\t".join(word[: len(columns)]) for _, word in sorted(rows.items())]
        manifest.write_text("\n".join(["\t".join(columns), *body]) + "\n")
        print(f"{done}/{len(todo)}, {len(failed)} failed", flush=True)

    print(f"{len(rows)} words in {manifest}; voice {VOICE}, model {MODEL}")
    # Not an error: the word is shown without a button.
    (args.out / "failed.tsv").write_text("".join(f"{line}\n" for line in failed))
    return 0


if __name__ == "__main__":
    sys.exit(main())

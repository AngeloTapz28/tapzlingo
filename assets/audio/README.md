# Audio

| Folder | Holds |
|---|---|
| `effects/` | Answer and finish sounds, made by `tool/make_sound_effects.dart` |
| `recordings/` | Recordings of Japanese speakers, listed in `recordings.json` |

## What is recorded

| Files | What | Speaker | License |
|---|---|---|---|
| `word-*.mp3` | 120 words | Tofugu and WaniKani | CC BY-SA 4.0 |
| `sound-*.wav` | All single characters, ちゃ, and 39 words and greetings | Fukujinzuke and others, on Wikimedia Commons | CC BY 4.0, two CC0 |

The silence around the `sound` files was cut off, and all recordings were made about equally
loud. Hiragana and katakana with the same sound share a file.

Other combined sounds such as きゃ, many words, and all sentences and stories have no recording. For
those the app uses the device's own Japanese voice and says so on screen.

## Adding a recording

Only add audio you have the right to use. Put the file in `recordings/` and describe it:

```json
{
  "recordings": [
    {
      "text": "ねこ",
      "file": "neko.mp3",
      "speaker": "Name of the speaker",
      "source": "Where it came from, such as a web address",
      "license": "Such as CC BY 4.0"
    }
  ]
}
```

`text` is exactly what the app says: the character for kana, the reading without spaces for a
word, or the full Japanese sentence for an example. All five fields are required. Credits appear
in the app under Settings, Licenses. The tests fail if a file is missing or `text` matches
nothing in the lessons, or if a file is not used.

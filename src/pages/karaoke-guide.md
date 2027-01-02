---
layout: ../layouts/MDLayout.astro
tableOfContentsTitle: "Workflow"
---

# How to Make a Karaoke Song

<!--
  Authoring convention for this guide:
  - Set `tableOfContentsTitle: "Workflow"` in frontmatter so MDLayout renders a table of
    contents from every `##` heading automatically (right margin on wide
    screens, below the title otherwise).
  - Wrap extra detail blocks in:
      <details>
      <summary>Descriptive title</summary>

      ...markdown content...

      </details>
  - Keep <details> and <summary> on adjacent lines, and always leave a blank
    line RIGHT AFTER </summary> and RIGHT BEFORE </details> so Markdown parses
    inside the block.
-->

_Originally written by Takeshi200 (11.2023). Revised in 2026 for the club's new UltraStar Creator workflow by P1ker1._

Making a karaoke song comes down to preparing clean audio/video, tapping rough syllable timings, refining them in an editor, pitching the notes, and adding a medley. Your first song will probably take a few hours while you get used to the tools, but once it clicks, a TV-size track gets much faster. First songs don't need to be 100% perfect.

Open any collapsible section along the way for shortcuts, tips, and troubleshooting.

---

## Required Software

| Tool                          | Purpose                                                                                                                                                               | Download                                                                                          |
| :---------------------------- | :-------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------ |
| **TaKAi's UltraStar Creator** | Media download, stem separation, lyrics splitting, and base `.txt`.                                                                                                   | [HNTA-Club/UltraStar-Creator](https://github.com/HNTA-Club/UltraStar-Creator)                     |
| **Yass Reloaded**             | Fine-tuning note timing, line breaks, and optional pitch tweaks.                                                                                                      | [DoubleDee73/Yass-Reloaded](https://github.com/DoubleDee73/Yass-Reloaded/releases)                |
| **UltraStar Pitch**           | Automatic pitch detection from the song audio. <br><br> **Note:** This guide covers only the pre-v2 use for the final pitch adjustment. v2.x is capable to much more! | [paradigmn/ultrastar_pitch](https://github.com/paradigmn/ultrastar_pitch/releases#release-v1.0.0) |

**Optional tools:** **Vocaluxe** ([vocaluxe.org](https://www.vocaluxe.org/)) to test-play your song _(native Linux support is still in progress)_, and a text editor such as **VS Code** ([code.visualstudio.com](https://code.visualstudio.com/)) or **Notepad++** ([notepad-plus-plus.org](https://notepad-plus-plus.org/)) for adding medley tags or occasional manual `.txt` edits.

<details>
<summary>Setup notes (folders, portable tools &amp; macOS)</summary>

### Setup Notes

- Keep your karaoke tools and songs in one dedicated folder (for example `C:\Karaoke\Tools` and `C:\Karaoke\Songs`) so you aren't hunting for files across Downloads.
- **TaKAi's UltraStar Creator** saves portable preferences to `usc.ini` beside the executable (falling back to your OS config folder if read-only) and downloads portable `FFmpeg` / `yt-dlp` binaries into `./bin/` when you click the built-in button during Step 1.
- **macOS:** `yt-dlp` downloads automatically inside USC, but `FFmpeg` needs to be installed via Homebrew (`brew install ffmpeg`).

</details>

---

## Step 1: Media, Lyrics & Base File (TaKAi's UltraStar Creator)

The club's fork of **UltraStar Creator** handles downloading, file preparation / stem separation (_video file/link with audio --> normal audio, muted video, vocals-only track, instrumental-only track_), Japanese/English lyrics splitting, header tags, and rough beat tapping in one place. This guide was written with [v2.1.0-takai.3](https://github.com/HNTA-Club/UltraStar-Creator/releases/tag/v2.1.0-takai.3) in mind but the newer versions should vary only slightly.

1. **First-time setup:** Launch UltraStar Creator. In the **Welcome to UltraStar Creator** popup, enter your **Creator Name** (auto-fills `#CREATOR`) and pick your **Songs Folder**, then click **Save & Continue**.
2. **Prepare media & stems:** Click **Prepare Media…** in the left **Song Header** pane (or drag & drop a video/audio file into the window).
   - If FFmpeg or yt-dlp shows **Missing**, click **Check / Download Tools (FFmpeg + yt-dlp)** once.
   - Choose **New Local File** or **Media URL ([`yt-dlp`](https://github.com/yt-dlp/yt-dlp/blob/master/supportedsites.md))** for new songs, or **Existing Working Directory** in case you are e.g. returning to tapping after completing the stem separation earlier.
   - Fill in **Artist \*** and **Title \*** (for TV-size songs, include `(TV)` in the title!), optionally drop artwork into **Cover** / **Background**, and click **Start Processing**. _(The first stem-separation run also downloads the HTDemucs ONNX model automatically.)_
3. **Prepare lyrics (while processing runs):** In the center **Song Lyrics** pane:
   - Click **Paste** (or `Ctrl+V`) to paste raw lyrics.
   - Check the language dropdown next to **Split Syllables** (**Auto-detect**, **Japanese / Romaji**, **English**, etc.) and click **Split Syllables**.
   - Keep in mind you will likely need to adjust the syllables before tapping! Listen through the song at least once and make adjustments as needed.
4. Check the **BPM**! UltraStar Creator runs a light check on it but it is often wrong. You'll do better by checking it online e.g. from sites like [Songbpm](https://songbpm.com/) or testing it yourself using e.g. [TapTempo](https://taptempo.io). At this point I recommend you to double it till it's in 200-500 range.
5. **Check Song Header & BPM:** When processing finishes, **Song Header** reopens automatically with your files linked. Verify **Artist**, **Title**, **Language**, **Year**, **Creator**, and **BPM** (use **`÷2`** or **`×2`** if BPM is half/double), and add **Cover** (`[CO].jpg`) artwork if you skipped it earlier. **Genre** can be specified optionally, and **Background** (`[BG].jpg`) is displayed only for songs with no video.
6. **Tap the beat:** In the right **Tapping & UltraStar File** pane, optionally switch **Monitor** to **Vocals** and adjust **Speed** (`50%`–`150%`). Click **Play (`Ctrl+P`)**, then **hold `Space` or `V`** (or the big **Tap** button) for each syllable. Use **`X`** (**Undo Tap**) or **`Z`** (**Undo Row**) to rewind and redo mistakes.
7. **Save for Yass Reloaded:** Click **Save .txt (`Ctrl+S`)** inside the song's `<Artist> - <Title>` folder.

<details>
<summary>Tools, BPM, Romaji &amp; UltraStar Creator shortcuts</summary>

### UltraStar Creator Shortcuts

| Shortcut             | Action                                                      |
| :------------------- | :---------------------------------------------------------- |
| `Ctrl+P`             | Play / Pause tapping                                        |
| `Space` / `V` (hold) | Tap current syllable                                        |
| `X`                  | **Undo Tap** (rewinds 1 second before the undone syllable)  |
| `Z`                  | **Undo Row** (resets current line & rewinds 2 seconds)      |
| `S`                  | **Stop** tapping                                            |
| `Ctrl+R`             | **Reset** all tapped notes                                  |
| `Ctrl+O` / `Ctrl+S`  | **Open Audio…** / **Save .txt**                             |
| `F5`                 | **Refresh Media** (re-scans folder after manual file edits) |
| `Ctrl+Q`             | Quit (prompts to save if a song, job, or lyrics are loaded) |

### Tools, Inputs & Advanced Settings

- **Advanced Settings:** Uncheck **Split Vocals & Instrumental (HTDemucs)** if you only want the master `.mp3` and muted `.mp4` (faster). Under **Device**, **Auto (Best available)** is default. Switch to **CPU** if DirectML/CoreML misbehaves.
- **Supported inputs:** Any URL [supported by `yt-dlp`](https://github.com/yt-dlp/yt-dlp/blob/master/supportedsites.md) (YouTube, animethemes, etc.; `www.` links without `https://` are normalized automatically), local video (`.mp4`, `.mkv`, `.webm`, `.mov`, `.avi`), lossless/audio (`.flac`, `.wav`, `.opus`, plus `.mp3`, `.ogg`, `.m4a` via **Browse…**), or an **Existing Working Directory** / `.txt` (re-opens headers, `#BPM`, and reverse-parses lyrics and duet tags).
- **Portable binaries & stem separation:** **Check / Download Tools (FFmpeg + yt-dlp)** (or **Re-check / Download Tools** under **Advanced Settings**) fetches static `FFmpeg` + `yt-dlp` into `./bin/` on Windows (`gyan.dev` + `yt-dlp.exe`) and Linux (`johnvansickle.com` + `yt-dlp`); on macOS it downloads `yt-dlp_macos` only—install `FFmpeg` with `brew install ffmpeg`. HTDemucs downloads automatically on first run (no Python/Conda needed) and runs in an isolated worker subprocess that exits when done so RAM is freed immediately and **Stop / Cancel** is instant.

### BPM, Lyrics & Tapping Gotchas

- **BPM detection:** When stems are split, BASS analyzes the isolated **drums stem** first (falling back to the full mix if inconclusive) and normalizes it to roughly 200–400 BPM. Reopening a folder with an existing `.txt` keeps the `.txt`'s `#BPM`.
- **Japanese / Romaji & mixed lyrics:** For **Japanese / Romaji** (or auto-detected Japanese), kanji/kana convert via the embedded Lindera IPADIC dictionary and romanized Japanese splits into morae, while common English words/lines are protected and hyphenated via `English.txt`. Input macrons/circumflexes (`ā ē ī ō ū`, `â ê î ô û`) follow your **Long vowels** setting while keeping capitalization.
- **Tuning Romaji output:** Open **Options → Japanese / Romaji** to toggle **Split char** (`•` vs `+`), **Long vowels** (`ASCII (tou)` / `Double (too)` / `Macron (tō)`), **Hatsuon (ん)** (`Attach` / `Standalone`), **Merge diphthongs**, and **Strict mora (split ー)** with a live preview.
- **Other languages:** Uses dictionary files (`English.txt`, `French.txt`, `German.txt`, `Italian.txt`, `Polish.txt`, `Portuguese.txt`, `Spanish.txt`, `Swedish.txt`). For unknown words or slang, insert `•` (or `+`) manually wherever you want a break.
- **Finish lyrics before tapping:** Editing text in **Song Lyrics** invalidates the active tapping session (since syllable counts/indices change), so clean up lyrics first.
- **Artwork & Monitor gotchas:** Dropping an image directly onto the **Cover** or **Background** box always assigns it to that slot; dropping anywhere else auto-saves near-square images as **Cover** (`[CO].jpg`) and prompts for wide images. Switching **Monitor** to **Vocals** or **Inst** only changes what you hear while tapping. `#MP3` always stays on the full mix.

### Files & Headers Written Automatically

Inside `<Songs Folder>/<Artist> - <Title>/`, USC outputs:

- `<Artist> - <Title>.mp3` (`#MP3`, VBR `-q:a 0`)
- `<Artist> - <Title> [Vocals].mp3` (`#VOCALS`, when stems are split)
- `<Artist> - <Title> [Instrumental].mp3` (`#INSTRUMENTAL`, when stems are split)
- `<Artist> - <Title>_muted.mp4` (`#VIDEO`, H.264 720p CRF 24 by default)
- `<Artist> - <Title> [CO].jpg` / `[BG].jpg` (`#COVER` / `#BACKGROUND`, when artwork is added)
- `<Artist> - <Title>.txt` (UTF-8) with `#TITLE`, `#ARTIST`, `#BPM`, `#MP3`, plus `#LANGUAGE`, `#GENRE`, `#YEAR`, `#CREATOR`, `#INSTRUMENTAL`, `#VOCALS`, `#COVER`, `#BACKGROUND`, `#VIDEO`, `#GAP` (from first tapped note, rounded to 10 ms), and duet tags when present.

</details>

---

## Step 2: Refine Timing (Yass Reloaded)

Yass is used to fine-tune your initial tappings. You can also adjust the pitch of notes there, though we recommend you to set the initial pitch using Ultrastar_pitch on Step 3 after which you can fine-tune it again using Yass.

1. Open **Yass Reloaded**, go to **File → Set Library**, and select your songs folder.
2. Refresh if needed, select your song, and click **Edit Song** _(operating full-screen makes life easier)_.
3. **Audio & waveform:** Yass Reloaded automatically finds and displays the isolated vocal track (`[Vocals].mp3`) by default. Enabling the waveform helps you with lining up notes. Yuo can do it on `Extras` > `Preferences` > `Advanced` > `Debug` > Checkbox for `Show waveform`
4. Line each note up to the vocals using `Ctrl` / `Alt` / `Shift` + Arrow keys (or the mouse) and `Space` / `P` / `B` / `N` to listen. When working with quadrupled BPM, *_start each syllable only when you first clearly hear the vowel_.
5. **Save frequently**. Yass Reloaded also saves a `.txt.bak` file periodically which can be used to salvage your work in case of a crash.

<details>
<summary>Yass Reloaded shortcuts, timing rules &amp; error panel</summary>

### Essential Shortcuts

| Key Combination                    | Action                                                                    |
| :--------------------------------- | :------------------------------------------------------------------------ |
| `Ctrl` + `Left` / `Right`          | Move note **start beat**.                                                 |
| `Alt` + `Left` / `Right`           | Adjust note **end beat / length**.                                        |
| `Shift` + `Left` / `Right`         | Move entire note without changing length.                                 |
| `Ctrl` + `A`                       | Select all notes in the row                                               |
| `Space`                            | Play audio over selected note(s) (or from cursor if no note selected).    |
| `P`                                | Play audio for the current line.                                          |
| `B`                                | Play audio right **before** the selection                                 |
| `N`                                | Play audio right **after** the selection                                  |
| `F4`                               | Toggle inline lyric editing mode (top-right lyrics panel).                |
| `Ctrl` (+ `Shift`) + `Up` / `Down` | Move the selected notes **up or down** (for an octave) in the pitch lane. |

### Two Schools of Mapping

There is no single "correct" way to map songs. In TaKAi, though, there are two schools: Some people stick strictly to the vocal melody while others stick more strictly to the tempo e.g. by aiming to start notes on the beat. In the table below you can see an opinionated comparison of the two:

| Feature                                             | Vocal-first mapping                                                                     | Tempo-first mapping                                             |
| :-------------------------------------------------- | :-------------------------------------------------------------------------------------- | :-------------------------------------------------------------- |
| Follows the singer's performance                    | More closely                                                                            | Less closely                                                    |
| Visually clarity                                    | Less visually clean (more variance between the length of bars)                          | More visually clean                                             |
| Conversion to other formats, e.g. MusicXML / sheets | A nightmare                                                                             | Somewhat doable                                                 |
| Ease of mapping                                     | Easier with a high BPM when using the waveform of the Vocals track as the ground truth. | Harder, though also more forgiving, especially with a lower BPM |

### Timing Rules of Thumb

- **Start on the vowel:** Especially at quadruple BPM, start the note when you first clearly hear the **vowel**—consonants (like the `k` in `ko`) usually lack pitch, so starting on the vowel gives better scoring and easier singing.
- **Gaps between notes:** Leave at least **1 beat** between syllables inside the same word, and aim for **2–4 beats** between separate words (even on fast songs, try for at least 2 beats so singers can separate words and breathe).
- **Don't chase perfection:** At quadruple BPM, 1 beat is tiny—**80–90% accuracy is already very singable**. When in doubt, make the note a bit easier/shorter.

### Handy Editing Tricks & Error Panel

- **Split/join & `~`:** Use split/join to fix missed syllables, or add `~` when a syllable slides across notes (like `yo-o`).
- **Errors panel (bottom-left):** If you moved the very first note, fix the `non-0 first beat` error here so Yass updates `#GAP`. In general, auto-fix solves most problems e.g. with line breaks, though sometimes the song just _has_ short line breaks.

</details>

---

## Step 3: Pitching (UltraStar Pitch)

1. Run **UltraStar Pitch** on your timed `.txt` file. It produces a separate pitched `.txt` file. For simplicity's sake, we recommend using v1.
2. Open the newly generated pitched `.txt`, press **`Ctrl+A`**, **`Ctrl+C`**, then open your active `.txt`, press **`Ctrl+A`**, **`Ctrl+V`**, and save.
3. Tab back into **Yass Reloaded** and press **`F5`** to refresh.

<details>
<summary>Piano check &amp; audio source tips</summary>

### Tips & Manual Checking

- **Listen back with piano playback:** If you have any musical ear, definitely check the pitches in Yass Reloaded using **`Shift+Space` / `Shift+P`** (or `Ctrl+Space` / `Ctrl+P`) to play piano / piano + lyrics—the auto-pitcher still makes mistakes on tricky passages.
- **Audio source note:** UltraStar Pitch analyzes the song's audio on its own, and the original full-mix file can sometimes work better than pre-separated stems since there is less compression/separation loss.
- **Test mapped melody with the instrumental track on Yass:** One way to "hear" the own mapping is to play it with `Ctrl+Space` while the instrumental track is active.

</details>

---

## Step 4: Medley & Finishing Touches

1. **Add medley tags:** Open your `.txt` in a text editor (e.g. VS Code) and add `#MEDLEYSTARTBEAT` and `#MEDLEYENDBEAT` _(Yass Reloaded should be able to do this too, though editing the `.txt` directly is still the simplest method for now)_.
2. **Leave a small margin:** Don't start or end right on the exact edge of a beat—leave a little breathing room before the first medley note and after the last one so edge notes don't accidentally get cut off.
3. **Most other tags & encoding are done:** TaKAi's UltraStar Creator already saves as **UTF-8** and writes the main headers, so you shouldn't need to wrestle with encoding or file paths unless you're adjusting something manually (like `#VOCALS` / `#INSTRUMENTAL`).

<details>
<summary>TaKAi's medley rules, special notes &amp; header check</summary>

### TaKAi's Medley Rules & Optional Polish

- **Short-song mode (2 min 30 s):** At TaKAi's Friday karaoke nights, anything over **2 min 30 s** counts as a "long" song (1 per evening). For long songs, consider setting the medley to a sub-2.5-minute playable cut instead of just one chorus.
- **Special note types (in Yass Reloaded or `.txt`):**
  - `*` — **Star / Golden note** (extra bonus points, e.g. climaxes or standout held notes)
  - `R` — **Rap note** (pitch ignored, rhythm/length still scored)
  - `F` — **Freestyle / Silent note** (lyrics visible, unscored—useful for overlapping backing vocals)
- **Quick header sanity check:** Confirm `#TITLE` has `(TV)` for TV-size songs and `#YEAR` matches when the song/anime released (not the current year).

</details>

---

## Step 5: Testing & Submission

1. **Test in Vocaluxe _(optional but recommended)_:** Copy your song folder into Vocaluxe's `songs` directory, launch Vocaluxe, and verify audio sync, line wrapping, and crash-free playback. _(Native Linux support for Vocaluxe is still in progress.)_ <br>_If you're a techie_, you can clone and build [our custom version, Megaluxe from our GitHub](https://github.com/HNTA-Club/Megaluxe). Currently there's no CI/CD workflow for it, though, and the testing experience won't differ between it and the vanilla version.
2. **Pack as a `.zip`:** Compress the entire song folder into a `.zip` archive.
3. **Submit your song:**
   - **If you have board Drive access:** Upload the `.zip` to `Ajattomat > Karaokebiisit UltraStar/Vocaluxe` and fill out the form in `Ylläpidettävät > karaoke`.
   - **If you don't have board Drive access:** Upload the `.zip` to your own private Drive and send the link to **`herhis`** on Discord.

Congratulations—go sing your song at the next karaoke night!!

<details>
<summary>Troubleshooting Vocaluxe crashes</summary>

### If Vocaluxe Crashes When Loading Your Song

The two most common causes are:

- A typo in a media filename in the `.txt` header (cover image, video, or audio path).
- A note whose start beat is earlier than the previous note's start beat.

</details>

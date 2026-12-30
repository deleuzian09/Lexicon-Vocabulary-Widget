# The Lexicon: a vocabulary widget for macOS

1,756 words, each with a British pronunciation, in a red circuit-board theme.
Needs macOS 14 (Sonoma) or later and Xcode (free from the App Store).



<img width="365" alt="The Lexicon widget on a Mac desktop" src="images/lexicon-widget.png" />


Used to expand your vocabulary with not very common words / words used in literature/philosophy scriptures. 



## Install

1. Install Xcode and open it once so it can finish setting up.
2. Download this project (on GitHub: **Code → Download ZIP**) and unzip it in Downloads.
3. Open Terminal, type `cd` and a space, drag the unzipped folder onto the window and press Return. Then run:

   ```bash
   bash install.sh
   ```

4. Right-click the desktop → **Edit Widgets** → search **Lexicon** → drag it out.
   If the old widget is already there, remove it and add it again.

## Colours

If your widgets and Dock icons are tinted, macOS recolours the Lexicon in your tint too.
For the widget's own black and neon red: **System Settings → Appearance → Icon & widget style → Default**
(this also un-tints your icons).

## Hearing a word

Answer, then tap the word with the speaker beside it. It works without the internet.
The recordings use the "cori" British English voice for Piper (trained on public-domain LibriVox readings).
Words you add yourself use your Mac's British voice.

## More words

Once, install Claude Code, then run `claude` and sign in:

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

Then, whenever you want more, go to the project folder in Terminal as in step 3 and run this
(change 200 to any number):

```bash
python3 add-words.py 200
```

It asks Claude for new words, skips any you already have, and reinstalls the widget. Your score
is kept and the new words are mixed into those you have not met. It counts against your Claude usage.
AI-written definitions are not checked against a dictionary. `Words.json.backup` is the list as it
was before the last run.

## Backups

```bash
bash backup.sh
```

This saves a dated copy of the whole folder in **Documents → Lexicon Backups**. Run it before you
change anything or add words. To go back, unzip a copy and run `install.sh` in it.
Your score is not part of the copy.

### ANOTHER WAY TO DOWNLOAD IT

On mac, you must update to the latest version for this : Download Xcode from Appstore 
Open it, then click import and upload the zip file (If you can not find it, message or comment)
Right click on desktop and click "Edit Widgets" 
Search up lexicon widget and add it.





## If something goes wrong

- **The widget is not listed:** open `Lexicon.xcodeproj`, select each of the two targets,
  go to *Signing & Capabilities*, choose your own Apple ID as the Team, and press ⌘R.
  Then look in Edit Widgets again. Running `install.sh` again afterwards undoes that
  signing, so keep using ⌘R.
- **The speaker button is silent, or opens a window:** open an issue and say which of the two happens.
- **The build fails:** copy the red error text into an issue, with your username removed from any file paths.

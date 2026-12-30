# Security

## What the app can do
- Both the app and the widget run in Apple's App Sandbox, with no extra permissions.
- It has no internet code, no accounts and no passwords. It only remembers your score, on your Mac.

## The two things that run outside the sandbox
`install.sh`, `backup.sh` and `add-words.py` are ordinary scripts with your user's access.
Read any change to them before you run it. `add-words.py` asks Claude for text only, with its tools switched off.

## Automatic safety check
`safety_check.py` runs on GitHub after every upload and on every pull request. It fails if a secret key,
email address or username path is in the files, if the app gains permissions, internet code or a hidden
build script, or if an unexpected script appears. A red cross on GitHub means: do not accept or run that
change until you understand it. A change to the check itself needs the same care.

## Reporting a problem
Open an issue on GitHub. Do not put passwords, keys or personal details in it.

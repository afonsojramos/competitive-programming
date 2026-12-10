# Advent of Code

## Restore your puzzle inputs

Run either command from the repository root to download missing inputs for all implemented days. The Bash script saves each input under `advent-of-code/<year>/inputs/dayNN.txt` and skips files you already have.

### With curl

Sign in to Advent of Code. In your browser's developer tools, find the `session` cookie for `adventofcode.com`. Run the script and paste the cookie value at the hidden prompt.

```sh
./advent-of-code/restore-inputs.sh
```

For an unattended run, supply the cookie value through the `AOC_SESSION` environment variable.

### With Ardia

This option uses the Ardia CLI and jq. Sign in to Advent of Code in Ardia's `personal` profile before running the command.

```sh
./advent-of-code/restore-inputs.sh --ardia
```

The script downloads through a background tab and closes it when finished. The session cookie stays in the browser.

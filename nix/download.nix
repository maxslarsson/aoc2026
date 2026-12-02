{
  writeShellApplication,
  aoc-cli,
  coreutils,
}:
writeShellApplication {
  name = "download";
  runtimeInputs = [
    aoc-cli
    coreutils
  ];
  # Puzzles unlock at midnight New York time. --overwrite lets a rerun fetch part 2's text.
  text = ''
    usage() {
      echo "usage: nix run .#download -- [DAY]" >&2
      echo "DAY defaults to today in America/New_York, but only in December." >&2
      exit 1
    }
    if [ $# -eq 0 ]; then
      [ "$(TZ=America/New_York date +%m)" = 12 ] || usage
      set -- "$(TZ=America/New_York date +%d)"
    fi
    [ $# -eq 1 ] && [[ $1 =~ ^[0-9]+$ ]] || usage
    day=$((10#$1))
    mkdir -p inputs
    exec aoc download --year 2026 --day "$day" --overwrite \
      --input-file "$(printf 'inputs/day%02d.txt' "$day")" \
      --puzzle-file "$(printf 'inputs/day%02d.md' "$day")"
  '';
}

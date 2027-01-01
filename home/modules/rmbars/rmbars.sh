# rmbars — detect and remove letterbox/pillarbox bars from a video with ffmpeg
usage() {
  cat <<'EOF'
Usage: rmbars [options] <input> [output]

Detect black bars (letterbox/pillarbox) with ffmpeg cropdetect and crop them out.

Arguments:
  input           Input video file
  output          Output path (default: <input>_cropped.<ext>)

Options:
  -o, --output PATH   Output file path
  -c, --crf N         libx264 quality (default: 18; lower = better)
  -p, --preset NAME   libx264 preset (default: medium)
  -i, --in-place      Overwrite the input file (writes via a temp file)
  -n, --dry-run       Detect crop only; do not encode
  -v, --verbose       Show ffmpeg progress
  -h, --help          Show this help

Examples:
  rmbars video.mp4
  rmbars video.mp4 out.mp4
  rmbars -i video.mp4
  rmbars --dry-run video.mp4
EOF
}

die() {
  printf 'rmbars: %s\n' "$*" >&2
  exit 1
}

INPUT=""
OUTPUT=""
CRF=18
PRESET="medium"
IN_PLACE=0
DRY_RUN=0
VERBOSE=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    -h|--help)
      usage
      exit 0
      ;;
    -o|--output)
      [[ $# -ge 2 ]] || die "option $1 requires an argument"
      OUTPUT="$2"
      shift 2
      ;;
    -c|--crf)
      [[ $# -ge 2 ]] || die "option $1 requires an argument"
      CRF="$2"
      shift 2
      ;;
    -p|--preset)
      [[ $# -ge 2 ]] || die "option $1 requires an argument"
      PRESET="$2"
      shift 2
      ;;
    -i|--in-place)
      IN_PLACE=1
      shift
      ;;
    -n|--dry-run)
      DRY_RUN=1
      shift
      ;;
    -v|--verbose)
      VERBOSE=1
      shift
      ;;
    --)
      shift
      break
      ;;
    -*)
      die "unknown option: $1"
      ;;
    *)
      if [[ -z "$INPUT" ]]; then
        INPUT="$1"
      elif [[ -z "$OUTPUT" ]]; then
        OUTPUT="$1"
      else
        die "unexpected argument: $1"
      fi
      shift
      ;;
  esac
done

[[ -n "$INPUT" ]] || { usage >&2; exit 1; }
[[ -f "$INPUT" ]] || die "input file not found: $INPUT"
[[ "$IN_PLACE" -eq 1 && -n "$OUTPUT" ]] && die "use either --in-place or an output path, not both"

# Resolve absolute path for safer overwrite handling
INPUT="$(cd "$(dirname "$INPUT")" && pwd)/$(basename "$INPUT")"

if [[ -z "$OUTPUT" ]]; then
  base="${INPUT%.*}"
  ext="${INPUT##*.}"
  if [[ "$IN_PLACE" -eq 1 ]]; then
    OUTPUT="$INPUT"
  else
    OUTPUT="${base}_cropped.${ext}"
  fi
fi

if [[ "$IN_PLACE" -eq 0 && "$DRY_RUN" -eq 0 && -e "$OUTPUT" ]]; then
  die "output already exists: $OUTPUT (remove it or pass a different path)"
fi

# Probe original size
mapfile -t dims < <(ffprobe -v error -select_streams v:0 \
  -show_entries stream=width,height -of csv=p=0:s=x "$INPUT")
[[ ${#dims[@]} -ge 1 && -n "${dims[0]}" ]] || die "could not read video dimensions"
orig_w="${dims[0]%x*}"
orig_h="${dims[0]#*x}"

printf 'Input:  %s (%sx%s)\n' "$INPUT" "$orig_w" "$orig_h"

# Detect crop — most common cropdetect result wins
# cropdetect limit:16 (default-ish black threshold), round:2 for even dims (yuv420)
crop_line="$(
  ffmpeg -hide_banner -i "$INPUT" -vf "cropdetect=limit=24:round=2:reset=0" -an -f null - 2>&1 \
    | grep -oE 'crop=[0-9]+:[0-9]+:[0-9]+:[0-9]+' \
    | sort | uniq -c | sort -rn | head -1 | awk '{print $2}' || true
)"

[[ -n "$crop_line" ]] || die "cropdetect found no crop region"

# crop=w:h:x:y
crop_params="${crop_line#crop=}"
IFS=':' read -r crop_w crop_h crop_x crop_y <<<"$crop_params"

if [[ "$crop_w" -eq "$orig_w" && "$crop_h" -eq "$orig_h" && "$crop_x" -eq 0 && "$crop_y" -eq 0 ]]; then
  die "no bars detected (full frame is already ${orig_w}x${orig_h})"
fi

top="$crop_y"
left="$crop_x"
bottom=$((orig_h - crop_h - crop_y))
right=$((orig_w - crop_w - crop_x))

printf 'Crop:   %s → %sx%s (top=%s bottom=%s left=%s right=%s)\n' \
  "$crop_line" "$crop_w" "$crop_h" "$top" "$bottom" "$left" "$right"

if [[ "$DRY_RUN" -eq 1 ]]; then
  printf 'Dry run: would write %s\n' "$OUTPUT"
  exit 0
fi

loglevel="error"
[[ "$VERBOSE" -eq 1 ]] && loglevel="info"

tmp_out=""
cleanup() {
  [[ -n "$tmp_out" && -f "$tmp_out" ]] && rm -f "$tmp_out"
}
trap cleanup EXIT

if [[ "$IN_PLACE" -eq 1 ]]; then
  tmp_out="$(mktemp "${INPUT%/*}/.rmbars.XXXXXX.${INPUT##*.}")"
  encode_out="$tmp_out"
else
  encode_out="$OUTPUT"
fi

printf 'Writing %s ...\n' "$OUTPUT"

ffmpeg -hide_banner -loglevel "$loglevel" -stats -y -i "$INPUT" \
  -vf "crop=${crop_w}:${crop_h}:${crop_x}:${crop_y}" \
  -c:v libx264 -crf "$CRF" -preset "$PRESET" \
  -c:a copy \
  -movflags +faststart \
  "$encode_out"

if [[ "$IN_PLACE" -eq 1 ]]; then
  mv -f "$tmp_out" "$INPUT"
  tmp_out=""
fi

printf 'Done:   %sx%s → %s\n' "$crop_w" "$crop_h" "$OUTPUT"

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RESET='\033[0m'
GREEN_BACK='\033[0;42m'
RED_BACK='\033[0;41m'

audio_formats=("mp3" "aac" "ogg" "opus" "wma" "flac" "m4a" "wv" "wav")

root_dir="zmusic"
mkdir -p "$root_dir"

function ifDir(){
    local path="$1"

    printf "${BLUE}Found the directory: %s\n${RESET}" "$path"
    mkdir -p "$root_dir"/"$path"
    for i in "$path"/*; do
        if [[ -d "$i" ]]; then
            ifSubDir "$i"
        elif [[ -f "$i" ]]; then
            ifFile "$i"
        fi
    done
}

function ifSubDir(){
    local path="$1"

    printf "${BLUE}Found the subdirectory: %s\n${RESET}" "$path"
    mkdir -p "$root_dir"/"$path"

    for i in "$path"/*; do
        if [[ -d "$i" ]]; then
            ifSubDir "$i"
        elif [[ -f "$i" ]]; then
            ifFile "$i"
        fi
    done
}

function ifFile(){
    local name="$1"
    printf "${BLUE}Found the file: %s\n${RESET}" "$name"
    if ffmpeg -loglevel error -i "$name" -map 0:a -map_metadata -1 -c copy -fflags +bitexact "$root_dir"/"$name"; then
        printf "${GREEN_BACK}successfully converted %s\n${RESET}" "$name"
    else
        printf "${RED_BACK}failed to convert %s\n${RESET}" "$name"
    fi
}

for i in *; do
    if [[ -d "$i" ]]; then # when dir
        if [[ "$i" == "$root_dir" ]]; then # programs working directory
            continue
        else
            ifDir "$i" # path to dir
        fi

    elif [[ -f "$i" ]]; then # when file
        extension="${i##*.}" #subStringAfter
        extension="${extension,,}" #lowercase

        for k in "${audio_formats[@]}"; do
            if [[ "$extension" == "$k" ]];then
                ifFile "$i" "" # path to file
            fi
        done
    fi
done

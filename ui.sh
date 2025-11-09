#!/bin/bash
# CartenzVPN UI Toolkit (ASCII only)

RST=$'\e[0m'
FG_BORDER=$'\e[36m'   # cyan
FG_HEAD=$'\e[36m'
FG_SUB=$'\e[32m'
FG_SEL=$'\e[97m'
BG_SEL=$'\e[44m'
DIM=$'\e[2m'

ui_cols(){ tput cols 2>/dev/null || echo 80; }
ui_len(){ local s="${1-}"; printf %s "$s" | wc -m; }
ui_pad(){ local t="${1-}" w="${2-0}" l; l=$(ui_len "$t"); printf "%s%*s" "$t" $(( w>l ? w-l : 0 )) ""; }

ui_header(){
  local title="${1-}" sub="${2-}"
  local C; C=$(ui_cols); local inner=$((C-4)); ((inner<40)) && inner=40
  echo -ne "${FG_BORDER}┌"; printf '─%.0s' $(seq 1 $inner); echo -e "┐${RST}"
  echo -e  "${FG_BORDER}│${RST}  ${FG_HEAD}$(ui_pad "$title" $((inner-1)))${RST}${FG_BORDER}│${RST}"
  [[ -n "$sub" ]] && echo -e "${FG_BORDER}│${RST}  ${FG_SUB}$(ui_pad "$sub" $((inner-1)))${RST}${FG_BORDER}│${RST}"
  echo -ne "${FG_BORDER}└"; printf '─%.0s' $(seq 1 $inner); echo -e "┘${RST}"
}

menu_ultra(){
  local title="${1-}" sub="${2-}"; shift 2 || true
  local items=( "$@" ); local n=${#items[@]} sel=0 i maxw=0

  for i in "${items[@]}"; do local l; l=$(ui_len "$i"); ((l>maxw)) && maxw=$l; done
  ((maxw<44)) && maxw=44
  local C; C=$(ui_cols)
  local inner=$((maxw + 14)); ((inner > C-4)) && inner=$((C-4))

  tput civis >/dev/null 2>&1 || true
  trap 'tput cnorm >/dev/null 2>&1; stty echo 2>/dev/null; echo' EXIT

  while :; do
    clear
    ui_header "$title" "$sub"

    echo -ne "${FG_BORDER}┌"; printf '─%.0s' $(seq 1 $inner); echo -e "┐${RST}"
    for i in "${!items[@]}"; do
      local row; row="$(printf ' %d)  %s' $((i+1)) "${items[$i]}")"
      if (( i==sel )); then
        printf "${FG_BORDER}│${RST}%s${FG_BORDER}│${RST}\n" \
          "${BG_SEL}${FG_SEL}$(ui_pad "$row" $inner)${RST}"
      else
        printf "${FG_BORDER}│${RST}%s${FG_BORDER}│${RST}\n" "$(ui_pad "$row" $inner)"
      fi
      (( i<n-1 )) && { echo -ne "${FG_BORDER}├"; printf '─%.0s' $(seq 1 $inner); echo -e "┤${RST}"; }
    done
    echo -ne "${FG_BORDER}└"; printf '─%.0s' $(seq 1 $inner); echo -e "┘${RST}"

    echo; echo -e "${DIM}↑/↓ pilih   ENTER pilih   angka=lompat   Q/ESC kembali${RST}"

    IFS= read -rsn1 key || key=''
    case "$key" in
      '')  return $((sel+1));;
      $'\e')
           IFS= read -rsn1 -t 0.25 k1 || { return 255; }
           if [[ $k1 == "[" ]]; then
             IFS= read -rsn1 -t 0.25 k2 || continue
             case "$k2" in A) ((sel=(sel-1+n)%n));; B) ((sel=(sel+1)%n));; esac
           else return 255; fi ;;
      [0-9]) buf="$key"; while IFS= read -rsn1 -t 0.12 k && [[ $k =~ [0-9] ]]; do buf+="$k"; done
             j=$((10#$buf)); (( j>=1 && j<=n )) && return $j ;;
      [qQ]) return 255;;
    esac
  done
}

# ============================================================
#  AtCoder / competitive programming commands
#  loaded from ~/.bashrc:  source ~/atcoder/tools/atcoder.sh
# ============================================================

# ---------- settings (uncomment to change defaults) ----------
# export ATC_OPEN=0     # do not open the browser by default (-o to open)
# export ATC_NOACL=1    # use the no-ACL template by default (-a for ACL)
export ASAN_OPTIONS=handle_abort=1

# names that used to be aliases: an old terminal re-sourcing this file would hit a syntax error at the function of the same name
unalias r ri 2>/dev/null

ATC_DIR=~/atcoder
ATC_LETTERS=abcdefghijklmnopqrstuvwxyz
ATC_LAST=$HOME/.cache/atc_last   # the problem folder visited last (shared by all terminals)
ATC_CXXFLAGS="-include $HOME/pch/all.h -Winvalid-pch -std=c++20 -O0 -g -fno-omit-frame-pointer -Wall -Wextra -Wshadow -Wno-sign-compare -Wno-unknown-pragmas -DLOCAL -D_GLIBCXX_DEBUG -fsanitize=address,undefined -I $HOME/ac-library -I $ATC_DIR/lib"

# ============================================================
#  internal helpers
# ============================================================

# options: -n no browser / -o open browser / -x no-ACL template / -a ACL template / -w wait for the start (con)
_atc_opts() {
  ATC_DO_OPEN=${ATC_OPEN:-1}
  ATC_TPL=$ATC_DIR/template.cpp
  [ "${ATC_NOACL:-0}" = 1 ] && ATC_TPL=$ATC_DIR/template_noacl.cpp
  ATC_WAIT=0
  ATC_ARGS=()
  for a in "$@"; do
    case "$a" in
      -w) ATC_WAIT=1 ;;
      -n) ATC_DO_OPEN=0 ;;
      -o) ATC_DO_OPEN=1 ;;
      -x) ATC_TPL=$ATC_DIR/template_noacl.cpp ;;
      -a) ATC_TPL=$ATC_DIR/template.cpp ;;
      *) ATC_ARGS+=("$a") ;;
    esac
  done
}

# open a URL in the Windows browser
_atc_url() {
  (cd /mnt/c && /mnt/c/Windows/System32/cmd.exe /c start "" "$1")
}
_atc_open() {
  [ "$ATC_DO_OPEN" != 1 ] || _atc_url "$1"
}

# run a program with a 1 GB stack, like the judge (the default 8 MB dies on deep recursion)
_atc_run() { ( ulimit -s 1048576 2>/dev/null; "$@" ); }

# print the Windows clipboard
_atc_clip() {
  /mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe -NoProfile -Command Get-Clipboard < /dev/null | tr -d '\r'
}

# AtCoder login cookie (saved in ~/.atcoder_session)
_atc_cookie() {
  [ -f ~/.atcoder_session ] && echo "REVEL_SESSION=$(cat ~/.atcoder_session)"
}

# list task paths of a contest in order
_atc_tasks() {
  curl -s -b "$(_atc_cookie)" "https://atcoder.jp/contests/$1/tasks" \
    | grep -o "/contests/$1/tasks/[A-Za-z0-9_]*" | awk '!seen[$0]++'
}

# download samples of a task URL into ./test
_atc_samples() {
  curl -s -b "$(_atc_cookie)" "$1" | python3 $ATC_DIR/tools/samples.py
}

# ============================================================
#  create problems
# ============================================================

# practice: ac abc403 a [-n] [-x]
ac() {
  _atc_opts "$@"; set -- "${ATC_ARGS[@]}"
  [ -z "$1" ] && { echo "usage: ac abc403 a [-n] [-x]"; return 1; }
  local c=$1 t=${2:-a}
  local i=$(expr index "$ATC_LETTERS" "$t")
  local path=$(_atc_tasks "$c" | sed -n "${i}p")
  [ -z "$path" ] && { echo "task not found: $c $t"; return 1; }
  local url="https://atcoder.jp$path"
  local dir=$ATC_DIR/practice/$c/$t
  mkdir -p "$dir" && cd "$dir"
  echo "$path" > .task
  [ -f main.cpp ] || cp "$ATC_TPL" main.cpp
  [ -d test ] || _atc_samples "$url"
  _atc_open "$url"
  _atc_enter "$dir"
}

# contest: con abc430 [-n] [-x] [-w]
con() {
  _atc_opts "$@"; set -- "${ATC_ARGS[@]}"
  [ -z "$1" ] && { echo "usage: con abc430 [-n] [-x] [-w]"; return 1; }
  local c=$1 base=$ATC_DIR/contest/$1 i=0
  local paths=$(_atc_tasks "$c")
  # -w: run this before the start; it retries every 3 sec until the tasks appear (Ctrl+C to stop)
  if [ -z "$paths" ] && [ "$ATC_WAIT" = 1 ]; then
    echo "waiting for $c to start..."
    while [ -z "$paths" ]; do sleep 3; paths=$(_atc_tasks "$c"); done
  fi
  [ -z "$paths" ] && { echo "contest not found or not started: $c (con $c -w waits for the start)"; return 1; }
  for path in $paths; do
    local t=${ATC_LETTERS:$i:1}
    i=$((i + 1))
    mkdir -p "$base/$t"
    echo "$path" > "$base/$t/.task"
    [ -f "$base/$t/main.cpp" ] || cp "$ATC_TPL" "$base/$t/main.cpp"
    ( cd "$base/$t" && { [ -d test ] || _atc_samples "https://atcoder.jp$path"; } )
  done
  _atc_open "https://atcoder.jp/contests/$c/tasks"
  _atc_enter "$base/a"
}

# other sites (no-ACL template by default): other cf2050a [-a]
other() {
  _atc_opts -x "$@"; set -- "${ATC_ARGS[@]}"
  [ -z "$1" ] && { echo "usage: other name [-a]"; return 1; }
  local dir=$ATC_DIR/other/$1
  mkdir -p "$dir" && cd "$dir"
  [ -f main.cpp ] || cp "$ATC_TPL" main.cpp
  code main.cpp
}

# scratch: sc / sc name [-x]
sc() {
  _atc_opts "$@"; set -- "${ATC_ARGS[@]}"
  local dir=$ATC_DIR/scratch${1:+/$1}
  mkdir -p "$dir" && cd "$dir"
  [ -f main.cpp ] || cp "$ATC_TPL" main.cpp
  code main.cpp
}

# ============================================================
#  move between problems
# ============================================================

# cd into a problem folder, remember it for p, open main.cpp
_atc_enter() {
  cd "$1" || return 1
  mkdir -p "$(dirname "$ATC_LAST")" && echo "$PWD" > "$ATC_LAST"
  code main.cpp
}

# contest folder p works on: the one you are in, else the one of the problem visited last
_atc_contest_dir() {
  local cur=$(basename "$PWD")
  if [ ${#cur} -eq 1 ] && [ "$(expr index "$ATC_LETTERS" "$cur")" -ne 0 ]; then dirname "$PWD"
  elif [ -f a/main.cpp ]; then echo "$PWD"
  elif [ -s "$ATC_LAST" ]; then dirname "$(cat "$ATC_LAST")"
  fi
}

# go abc403 b / go abc403 / go scratch
go() {
  local target=""
  if [ "$1" = scratch ]; then
    target=$ATC_DIR/scratch
  else
    for base in $ATC_DIR/practice $ATC_DIR/contest $ATC_DIR/other; do
      if [ -d "$base/$1/${2:-a}" ]; then target="$base/$1/${2:-a}"; break; fi
      if [ -z "$2" ] && [ -f "$base/$1/main.cpp" ]; then target="$base/$1"; break; fi
    done
  fi
  [ -z "$target" ] && { echo "not found: $1 ${2:-a}"; return 1; }
  _atc_enter "$target"
}

# next / previous problem in the same contest
_atc_move() {
  local cur=$(basename "$PWD") parent=$(dirname "$PWD")
  local i=$(expr index "$ATC_LETTERS" "$cur")
  [ ${#cur} -ne 1 ] || [ "$i" -eq 0 ] && { echo "not in a problem folder"; return 1; }
  local j=$((i - 1 + $1))
  [ "$j" -lt 0 ] && { echo "no problem there"; return 1; }
  local t=${ATC_LETTERS:$j:1}
  [ -d "$parent/$t" ] || { echo "no problem there"; return 1; }
  _atc_enter "$parent/$t"
}
nx() { _atc_move 1; }
pv() { _atc_move -1; }

# jump to any problem of the same contest: p e  (from a to e in one line; p E works too)
# from outside a contest (e.g. a new terminal at ~/atcoder) it uses the contest visited last
p() {
  [ -z "$1" ] && { echo "usage: p e"; return 1; }
  local t=${1,,} c=$(_atc_contest_dir)
  [ -d "$c" ] || { echo "no current contest: go abc403 a first"; return 1; }
  [ -d "$c/$t" ] || { echo "no problem there: $(basename "$c") $t (have: $(cd "$c" && echo ?))"; return 1; }
  _atc_enter "$c/$t"
}

# ============================================================
#  build / run / test
# ============================================================

# compile & run main.cpp:  cr / cr < in.txt
cr()  { g++ $ATC_CXXFLAGS main.cpp -o a.out && _atc_run ./a.out "$@"; }
# compile & run naive.cpp: crn / crn < test/stress-1.in
crn() { g++ $ATC_CXXFLAGS naive.cpp -o naive.out && _atc_run ./naive.out "$@"; }
# compile with -O2 (like the judge) & run with time: crf / crf < in.txt
crf() { g++ -std=c++20 -O2 -Wall -Wextra -Wshadow -Wno-sign-compare -Wno-unknown-pragmas -I $HOME/ac-library -I $ATC_DIR/lib main.cpp -o fast.out && time _atc_run ./fast.out "$@"; }
# build & run the samples in ./test (auto float tolerance, trailing spaces ignored): t
t()  { g++ $ATC_CXXFLAGS main.cpp -o a.out && $ATC_DIR/tools/test.sh ./a.out "$@"; }
# same with -O2 and a 2 sec time limit: tf
tf() { g++ -std=c++20 -O2 -Wall -Wextra -Wshadow -Wno-sign-compare -Wno-unknown-pragmas -I $HOME/ac-library -I $ATC_DIR/lib main.cpp -o fast.out && $ATC_DIR/tools/test.sh ./fast.out --tle 2 "$@"; }
r()  { _atc_run ./a.out "$@"; }
ri() { _atc_run ./a.out < in.txt; }
# input = Windows clipboard (copy a sample in the browser, then): rc = run / crc = compile & run
rc()  { _atc_clip | _atc_run ./a.out "$@"; }
crc() { g++ $ATC_CXXFLAGS main.cpp -o a.out && rc "$@"; }

# add your own test case from the clipboard: addcase
addcase() {
  mkdir -p test
  local k=1; while [ -e test/my-$k.in ]; do k=$((k + 1)); done
  read -p "copy the INPUT, then press Enter "
  _atc_clip > test/my-$k.in
  [ -s test/my-$k.in ] || { rm -f test/my-$k.in; echo "clipboard is empty"; return 1; }
  read -p "copy the expected OUTPUT, then press Enter (s + Enter: no expected output) " a
  [ "$a" = s ] || _atc_clip > test/my-$k.out
  echo "added: test/my-$k ($(wc -l < test/my-$k.in) input lines)"
}

# open my submissions of this contest in the browser: st
st() {
  local c
  if [ -f .task ]; then c=$(cut -d/ -f3 .task); else c=$(basename "$(dirname "$PWD")"); fi
  _atc_url "https://atcoder.jp/contests/$c/submissions/me"
}

# feedback on main.cpp from Claude: fb [-n] [note]
#   solved   -> a short entry on top of feedback/index.html
#   unsolved -> a full page feedback/<task>.html, plus a one-line entry linking to it
#   feedback/ is local only (git-ignored)
ATC_FB_DIR=$ATC_DIR/feedback
_atc_claude() {
  command -v claude 2>/dev/null && return
  ls -d ~/.vscode-server/extensions/anthropic.claude-code-*/resources/native-binary/claude 2>/dev/null | sort -V | tail -1
}
fb() {
  _atc_opts "$@"; set -- "${ATC_ARGS[@]}"
  local bin=$(_atc_claude) log=$ATC_FB_DIR/index.html task= id
  [ -x "$bin" ] || { echo "fb: claude CLI not found"; return 1; }
  [ -f main.cpp ] || { echo "fb: no main.cpp here"; return 1; }
  [ -s "$log" ] || { echo "fb: $log not found"; return 1; }
  [ -f .task ] && task=https://atcoder.jp$(cat .task)
  if [ -f .task ]; then id=$(basename "$(cat .task)"); else id=$(basename "$(dirname "$PWD")")_$(basename "$PWD"); fi
  local page=$ATC_FB_DIR/$id.html
  local prompt="AtCoder の問題に取り組んだコードにフィードバックをしてください。
- コード: $PWD/main.cpp (テンプレート部分は対象外。main 以降と、自分で足した部分を見る)
- 問題: ${task:-不明 (フォルダ名: $PWD)}  サンプル: $PWD/test/
- 日付: $(date +%F)
- 本人のメモ: ${*:-なし}
- 記録ページ: $log (ローカルの HTML ファイル)
- 解説ページを作る場合のパス: $page
書き込めるのは $ATC_FB_DIR/ の中だけ。他のファイルは変更せず、作業用の一時ファイルも作らない。コンパイルや実行はできないので、読んで判断する。
手順:
1. コードを読み、解けているかを判断する。開催中のコンテストの問題なら何もせずその旨だけ答える。
   解けている = 解法が正しく制約にも間に合う。解けていない = 誤り・未完成・間に合わない、または本人のメモが解けなかったと言っている。
2. 記録ページを Read で読む。項目は <!-- ENTRIES --> コメントの直下に、既存の項目と同じ構造の <article> を1つ Edit で足す (新しい項目が上)。同じ問題の項目が既にあれば足さずにその項目を書き換える。ページの他の部分は変えない。
3A. 解けている場合: 項目は簡略に。方針・直す点・類題をそれぞれ1文。直す点が無ければ「なし」。図や装飾は足さない。
3B. 解けていない場合: その問題専用の解説ページを上のパスに Write で作る (既にあれば読んで書き換える)。1ファイルで完結する HTML (CSS は <style> に書く、外部スクリプトなし、明暗両対応、スマホ幅でも崩れない) とし、配色と書体は記録ページに合わせる。<title> と <h1> は「ABC126 F 解説」の形。
   解説ページに書くこと: 今のコードがどこまで合っていてどこで詰まるか / 解法に至る考え方を順に (なぜその発想になるかを含めて) / 小さい例での確認 (図や表が役立つなら入れる) / 計算量 / 本人のテンプレートの書き方に合わせた解答コード / 類題で使える教訓。じっくり読める分量でよい。
   記録ページの項目は、判定と、方針に1文、それに <dt>解説</dt><dd><a href=\"$id.html\">解説ページ</a></dd> だけにする。
4. 最後に端末向けの短いプレーンテキストで答える。解けている場合は項目と同じ内容、解けていない場合は詰まった点を1〜2文 (解法の中身は書かない)。"
  local before=$(stat -c %Y "$log") pbefore=$(stat -c %Y "$page" 2>/dev/null) rc
  ( cd $ATC_DIR && "$bin" -p "$prompt" --allowedTools "Read,Glob,Grep,Edit(/$ATC_FB_DIR/**)" )
  rc=$?
  [ "$rc" = 0 ] || return "$rc"
  [ "$(stat -c %Y "$log")" != "$before" ] || { echo "fb: nothing was written to $log"; return 1; }
  [ "$(stat -c %Y "$page" 2>/dev/null)" = "$pbefore" ] && page=$log
  echo "$page"
  _atc_open "$(wslpath -w "$page")"
}

# random test (main.cpp vs naive.cpp): stress [count]
alias stress="$ATC_DIR/tools/stress.sh"

# reset main.cpp to the template: tpl / tpl -x
tpl() {
  _atc_opts "$@"
  cp "$ATC_TPL" main.cpp && echo "reset: $PWD/main.cpp ($(basename "$ATC_TPL"))"
}
tpln() { tpl -x; }

# copy main.cpp to Windows Downloads (for file upload): todl / todl answer.cpp
todl() {
  local win=$(wslpath "$(cd /mnt/c && cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | iconv -f cp932 -t utf-8 | tr -d '\r')")
  local dst="$win/Downloads/${1:-main.cpp}"
  cp main.cpp "$dst" && echo "Copied to: $dst"
}

# ============================================================
#  keep solved code
# ============================================================

# save main.cpp into ~/atcoder-solutions/<contest>/<task>.cpp and commit it
# (pushes too if that repo has a remote): save
save() {
  [ -f main.cpp ] || { echo "no main.cpp here"; return 1; }
  local repo=${ATC_SOLUTIONS:-$HOME/atcoder-solutions} name
  if [ -f .task ]; then
    local path=$(cat .task)
    name="$(echo "$path" | cut -d/ -f3)/$(basename "$path").cpp"
  else
    name="$(basename "$(dirname "$PWD")")/$(basename "$PWD").cpp"
  fi
  [ -d "$repo/.git" ] || git init -q "$repo" || return 1
  mkdir -p "$(dirname "$repo/$name")" && cp main.cpp "$repo/$name" || return 1
  git -C "$repo" add "$name"
  if git -C "$repo" diff --cached --quiet; then echo "no change: $name"; return 0; fi
  git -C "$repo" commit -q -m "$name" && echo "saved: $repo/$name"
  if [ -n "$(git -C "$repo" remote)" ]; then
    git -C "$repo" push -q -u origin HEAD && echo "pushed"
  fi
}

# ============================================================
#  delete
# ============================================================

# del abc403 / del abc403 b
del() {
  [ -z "$1" ] && { echo "usage: del abc403 [b]"; return 1; }
  local found=0
  for base in $ATC_DIR/practice $ATC_DIR/contest $ATC_DIR/other; do
    local target="$base/$1${2:+/$2}"
    if [ -d "$target" ]; then
      found=1
      read -p "delete $target ? [y/N] " a
      if [ "$a" = y ]; then
        case "$PWD" in "$target"*) cd $ATC_DIR ;; esac
        rm -rf "$target" && echo "deleted: $target"
      fi
    fi
  done
  [ $found -eq 0 ] && echo "not found: $1 $2"
}

# clean practice|contest|other|scratch  (scratch keeps scratch/main.cpp)
clean() {
  case "$1" in practice|contest|other|scratch) ;; *) echo "usage: clean practice|contest|other|scratch"; return 1 ;; esac
  local dir=$ATC_DIR/$1 keep=""
  [ "$1" = scratch ] && keep="$dir/main.cpp"
  local n=$(find "$dir" -mindepth 1 -maxdepth 1 ! -path "$keep" 2>/dev/null | wc -l)
  [ "$n" -eq 0 ] && { echo "$dir is already clean"; return 0; }
  read -p "delete $n items in $dir ? [y/N] " a
  [ "$a" = y ] || { echo "canceled"; return 0; }
  case "$PWD" in "$dir"/*) cd $ATC_DIR ;; esac
  find "$dir" -mindepth 1 ! -path "$keep" -delete && echo "cleaned: $dir"
}

# ============================================================
#  Tab completion
# ============================================================
_atc_names() {
  local names=$(basename -a $ATC_DIR/practice/*/ $ATC_DIR/contest/*/ $ATC_DIR/other/*/ 2>/dev/null | sort -u)
  COMPREPLY=($(compgen -W "scratch $names" -- "${COMP_WORDS[1]}"))
}
_atc_sc_names() {
  local names=$(cd $ATC_DIR/scratch 2>/dev/null && ls -d */ 2>/dev/null | tr -d /)
  COMPREPLY=($(compgen -W "$names" -- "${COMP_WORDS[1]}"))
}
complete -F _atc_names go
complete -F _atc_names del
complete -F _atc_sc_names sc
_atc_p_names() {
  COMPREPLY=($(compgen -W "$(c=$(_atc_contest_dir); [ -d "$c" ] && cd "$c" && echo ?)" -- "${COMP_WORDS[1]}"))
}
complete -F _atc_p_names p
complete -W "practice contest other scratch" clean

# ============================================================
#  help: atc
# ============================================================
atc() {
  cat << 'EOF'
create   ac abc403 a [-n][-x]   1 problem (practice)
         con abc430 [-n][-x][-w] all problems (contest), -w waits for the start
         other name [-a]        other sites (no-ACL)
         sc [name] [-x]         scratch
move     go abc403 b / nx / pv / p e (any problem of this / the last contest)
run      cr / cr < in.txt / r / ri / crn / rc, crc (input = clipboard)
test     t (samples) / tf (-O2, TLE 2s) / stress [count] / addcase (from clipboard)
result   st (my submissions page)
feedback fb [-n] [note]        Claude reviews main.cpp into feedback/: short entry if solved, full page if not
reset    tpl [-x] / tpln
file     todl [name] / save (keep main.cpp in ~/atcoder-solutions)
delete   del abc403 [b] / clean practice|contest|other|scratch
options  -n no browser  -o open browser  -x no-ACL  -a ACL
EOF
}
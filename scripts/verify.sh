#!/usr/bin/env bash
set -euo pipefail

game_root="${1:-$HOME/Games/CS16/xash-build}"

required=(
  "xash3d"
  "libmenu.dylib"
  "filesystem_stdio.dylib"
  "cstrike/cl_dlls/client_arm64.dylib"
  "cstrike/cl_dlls/menu_arm64.dylib"
  "cstrike/dlls/cs_arm64.dylib"
)

failures=0

check_arm64() {
  local target="$1"
  if file "$target" | grep -q 'arm64'; then
    printf 'OK   arm64  %s\n' "$target"
  else
    printf 'FAIL не arm64: %s\n' "$target" >&2
    failures=1
  fi
}

for relative_path in "${required[@]}"; do
  target="$game_root/$relative_path"
  if [[ ! -f "$target" ]]; then
    printf 'FAIL отсутствует: %s\n' "$target" >&2
    failures=1
    continue
  fi
  check_arm64 "$target"
done

menu="$game_root/cstrike/cl_dlls/menu_arm64.dylib"
if [[ -f "$menu" ]]; then
  if otool -L "$menu" | grep -q '/opt/homebrew/opt/freetype/lib/libfreetype.6.dylib'; then
    if [[ -f /opt/homebrew/opt/freetype/lib/libfreetype.6.dylib ]]; then
      printf 'OK   FreeType доступна для menu_arm64.dylib\n'
    else
      printf 'FAIL menu_arm64.dylib требует FreeType. Выполните: brew install freetype\n' >&2
      failures=1
    fi
  fi

  # Не используем grep -q: при pipefail он может закрыть pipe раньше nm,
  # и оболочка примет SIGPIPE от nm за ошибку проверки.
  if nm -arch arm64 -gU "$menu" | grep ' _CreateInterface$' >/dev/null; then
    printf 'OK   CreateInterface экспортируется menu_arm64.dylib\n'
  else
    printf 'FAIL CreateInterface отсутствует в menu_arm64.dylib\n' >&2
    failures=1
  fi
fi

if [[ "$failures" -ne 0 ]]; then
  exit 1
fi

printf 'Проверка завершена успешно.\n'

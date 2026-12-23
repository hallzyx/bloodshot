#!/usr/bin/env bash
set -eu
# Cross link the official Blood IR with the LLVM and MinGW-w64 runtimes.
dir=$(pwd)
lib=${MINGW_LIB:-/usr/x86_64-w64-mingw32/lib}
gcc=${GCC_LIB:-/usr/lib/gcc/x86_64-w64-mingw32/*-posix/libgcc.a}
cd build/"$1"
mapfile -t files < <(awk '/^[0-9]+-.*\.ll /{print $1}' MANIFEST.txt)
clang -c $(sed -n 's/^cflags: //p' MANIFEST.txt) "${files[@]}"
if [[ $1 == app ]]; then
  out=Bloodshot.exe
  (cd "$dir" && x86_64-w64-mingw32-windres --preprocessor=cat -i windows/app.rc -O coff -o build/desktop.o)
  args=("$lib/crt2.o" "$dir/build/desktop.o" -ladvapi32 -lshell32 --subsystem windows "$dir/dist/onnxruntime.lib" -lmf -lmfplat -lmfreadwrite -lgdi32 -luser32)
elif [[ $1 == smoke ]]; then
  out=Smoke.exe
  args=("$lib/crt2.o" --subsystem console)
else
  out=BloodshotCamera.dll
  args=("$lib/dllcrt2.o" -shared --entry DllMainCRTStartup -Xlink=/export:DllGetClassObject -Xlink=/export:DllCanUnloadNow)
fi
ld.lld -m i386pep --stack 8388608 -L"$lib" -o "$dir/dist/$out" "${files[@]/%.ll/.o}" "${args[@]}" -lole32 -lmingw32 -lmingwex -lmsvcrt -lkernel32 -lsynchronization -lbcrypt -lws2_32 -lucrtbase $gcc -Xlink=/alternatename:__chkstk=___chkstk_ms -Xlink=/alternatename:_fltused=___chkstk_ms

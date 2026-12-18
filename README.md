# exe_check

学校PCで、C などでコンパイルした実行ファイルが動くかを調べる。

## 構成

| ファイル | 役割 |
|---|---|
| `hello.c` | `HELLO_OK` と出力して終わるだけの C プログラム |
| `hello.exe` | `hello.c` を Windows 向けにビルドしたもの（x86_64, 静的リンク） |
| `check.bat` | `hello.exe` を複数のフォルダで起動し、結果を `result.txt` に書く |

## 使い方

1. `hello.exe` と `check.bat` を同じフォルダに置く（USB でもよい）。
2. `check.bat` をダブルクリックする。
3. 画面の結果と、同じフォルダにできる `result.txt` を見る。フォルダに書き込めないときは `%TEMP%\exe_check_result.txt` に書く。

自分でコンパイルした exe を調べるときは、`check.bat` に exe をドラッグする。判定は出力に `HELLO_OK` があるかで行うので、別のプログラムでは `[NG]` と終了コードが表示される。起動自体はできている。

## 結果の読み方

| 表示 | 意味 |
|---|---|
| `[OK]` | その場所で exe が起動し、`HELLO_OK` を出力した |
| `[NG] cannot copy` | その場所に書き込めない |
| `[NG] file disappeared` | コピー直後にウイルス対策ソフトが消した可能性がある |
| `[NG] no HELLO_OK` | 起動を止められた。`out:` の行にエラー文が出る |
| `[FOUND] gcc` など | そのコマンドが PATH 上にある |

「script folder (in place)」が `[NG]` で `TEMP` などが `[OK]` なら、USB など特定の場所だけ禁止されている。全部 `[NG]` なら、exe の実行自体が AppLocker などで禁止されている可能性が高い。

## ビルド

```bash
# Linux 上で Windows 用にビルド（mingw-w64 が必要）
x86_64-w64-mingw32-gcc -O2 -static -o hello.exe hello.c

# Windows 上（MinGW の gcc がある場合）
gcc -O2 -static -o hello.exe hello.c
```

## 未検証の点

`check.bat` は Linux 上で作ったため、Windows での実行は未確認。

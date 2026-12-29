# CS50 Library for C

[![Build Status](https://travis-ci.org/cs50/libcs50.svg?branch=master)](https://travis-ci.org/cs50/libcs50)

## Development

`make`: builds dynamic library

`make deb`: builds deb (requires [fpm](https://fpm.readthedocs.io/))

`make rpm`: builds rpm (requires [fpm](https://fpm.readthedocs.io/) and `rpmbuild`)

`make install`: installs the library under `/usr/local` by default (set `DESTDIR` to change that)

`make test`: compiles the interactive example programs in `tests/` into `build/tests/`.

`make check`: checks what the functions print and return, including when they ask again after invalid input

### Running the examples

From the repository root, run `make test` to compile the examples, then run one of the resulting programs and enter a value when prompted. For example:

```sh
build/tests/get_int
```

Examples are available for `get_char`, `get_double`, `get_float`, `get_int`, `get_long`, `get_long_long`, and `get_string`. These programs demonstrate interactive use; `make test` compiles them but does not run them automatically.

## Installation

### Ubuntu

```
$ curl -s https://packagecloud.io/install/repositories/cs50/repo/script.deb.sh | sudo bash
$ sudo apt-get install libcs50
```

### Fedora

```
$ curl -s https://packagecloud.io/install/repositories/cs50/repo/script.rpm.sh | sudo bash
$ yum install libcs50
```

### From Source (Linux and Mac)

1. Download the latest release from https://github.com/cs50/libcs50/releases
1. Extract `libcs50-*.*`
1. `cd libcs50-*/`
1. `sudo make install`

By default, we install to `/usr/local`. If you'd like to change the installation location, run
`sudo DESTDIR=/path/to/install make install` as desired. To use your own `CFLAGS` or `LDFLAGS`, set them the same way.

To install without root, run `DESTDIR=$HOME/.local make install`, then add these lines to your `.bashrc` (or `.zshrc` on a Mac):

```
export CPATH=$HOME/.local/include
export LIBRARY_PATH=$HOME/.local/lib
export LD_LIBRARY_PATH=$HOME/.local/lib
```

### Windows

Native Windows isn't officially supported. Use https://cs50.dev instead, or install [WSL](https://learn.microsoft.com/en-us/windows/wsl/install) with Ubuntu and follow the steps for Ubuntu above.

If you have MinGW-w64 ([how to install it](https://code.visualstudio.com/docs/cpp/config-mingw#_installing-the-mingw-w64-toolchain)), you can also compile the library along with your program:

1. Download the latest release from https://github.com/cs50/libcs50/releases
1. Copy `cs50.c` and `cs50.h` from its `src` folder to the folder with your program
1. `gcc -I. program.c cs50.c -o program`
1. `.\program`

On Windows, a `long` has only 32 bits, so use `get_long_long` for larger numbers.

## Troubleshooting
1. If, when compiling a program, you see `/usr/bin/ld: cannot find -lcs50`:
Add `export LIBRARY_PATH=/usr/local/lib` to your `.bashrc`.
1. If, when compiling a program, you see `fatal error: 'cs50.h' file not found`:
Add `export C_INCLUDE_PATH=/usr/local/include` to your `.bashrc`.
1. If, when executing a program, you see `error while loading shared libraries: libcs50.so.11: cannot open shared object file: No such file or directory`:
Add `export LD_LIBRARY_PATH=/usr/local/lib` to your `.bashrc`.
1. If, when compiling a program, you see ``undefined reference to `get_string'`` (or, on a Mac, `"_get_string", referenced from:`):
Add `export LDLIBS=-lcs50` to your `.bashrc` and compile with `make`, or put `-lcs50` at the end of your `gcc` or `clang` command.

On a Mac, use `.zshrc` instead of `.bashrc`. Close and reopen any terminal windows.

## Usage

Include the header, and put `-lcs50` after your source files when you compile:

```bash
gcc program.c -o program -lcs50
```

    #include <cs50.h>

    ...
    char c = get_char("Prompt: ");
    double d = get_double("Prompt: ");
    float f = get_float("Prompt: ");
    int i = get_int("Prompt: ");
    long l = get_long("Prompt: ");
    string s = get_string("Prompt: ");

    // deprecated as of fall 2017
    long long ll = get_long_long("Prompt: ");

### Example

```c
#include <cs50.h>
#include <stdio.h>

int main(void)
{
    string name = get_string("What is your name? ");
    int age = get_int("How old are you? ");

    printf("Hello, %s! You are %i years old.\n", name, age);
}
```

## Documentation

See `man get_*` after installation, or [CS50 Reference](https://reference.cs50.net/cs50/)!

## Contributors

*   [Chad Sharp](https://github.com/crossroads1112)
*   [Emrul Hasan Zawad](https://github.com/ehzShelter)
*   [Ivan Jasenov](https://github.com/IvanJasenov)
*   [Kareem Zidane](https://github.com/kzidane)

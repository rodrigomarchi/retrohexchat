# ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
defmodule RetroHexChat.Dos.Content.Programming do
  @moduledoc "The DOS PC's programming languages, compilers, assemblers and IDEs, as the catalogue (`RetroHexChat.Dos.Catalog`) shows them."
  # ex_dna:disable-for-next-line a category's own texts: literal gettext data, one module per category
  use Gettext, backend: RetroHexChat.Gettext

  @doc "The programs, in the order they are shown."
  @spec programs() :: [map()]
  def programs do
    [
      %{
        id: "fp",
        command: "FP",
        name: "Free Pascal IDE",
        tagline: dgettext("dos", "A full-screen editor that compiles and runs Pascal"),
        about: [
          dgettext(
            "dos",
            "The Free Pascal IDE is a full-screen workplace for the Pascal language. You type your program in an editor window with coloured code, then compile and run it with one key. It also has menus, a debugger and a window for the compiler's messages."
          ),
          dgettext(
            "dos",
            "It is part of Free Pascal, a compiler project started by Florian Klaempfl in 1993 and first released on the Internet in 1996. The IDE is modelled on the Turbo Pascal IDE, and many of its keys are the same."
          )
        ],
        open: %{
          lines: ["FP"],
          note:
            dgettext(
              "dos",
              "Press F10 to reach the menus, or hold Alt and press the highlighted letter."
            )
        },
        keys: [
          {"F10", dgettext("dos", "Open the menu bar")},
          {"F3", dgettext("dos", "Open a file")},
          {"F2", dgettext("dos", "Save the file")},
          {"F9", dgettext("dos", "Make (compile the program and what it needs)")},
          {"Alt+F9", dgettext("dos", "Compile the file in the active window")},
          {"Ctrl+F9", dgettext("dos", "Compile if needed, then run the program")},
          {"Alt+F5", dgettext("dos", "Show the screen your program left behind")},
          {"F5", dgettext("dos", "Zoom or unzoom the window")},
          {"F6", dgettext("dos", "Go to the next window")},
          {"Alt+F3", dgettext("dos", "Close the active window")},
          {"F1", dgettext("dos", "Help")},
          {"Alt+X", dgettext("dos", "Exit the IDE")}
        ],
        quit: %{
          key: "Alt+X",
          action: dgettext("dos", "Exit to the prompt (it asks to save unsaved files)")
        },
        tips: [
          dgettext(
            "dos",
            "Start a new program with File, New, then save it with F2 and a name ending in .PAS."
          ),
          dgettext("dos", "A first program: program Hello; begin WriteLn('Hello'); end."),
          dgettext(
            "dos",
            "After Ctrl+F9 the program runs and the IDE comes back. Press Alt+F5 to see what it printed."
          ),
          dgettext(
            "dos",
            "Nothing is saved when the PC restarts, so keep a copy of code you want to keep."
          )
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "rhide",
        command: "RHIDE",
        name: "RHIDE",
        tagline: dgettext("dos", "A full-screen editor that builds C and C++ programs"),
        about: [
          dgettext(
            "dos",
            "RHIDE is a full-screen workplace for writing C and C++ programs with the DJGPP compiler. You edit your code in windows with coloured syntax, then compile, link and run it with one key. It has menus, a project manager and a built-in debugger."
          ),
          dgettext(
            "dos",
            "Robert Hoehne wrote it and released version 1.0 in December 1996. The name comes from his initials, RH, plus IDE. It works like the Borland Turbo C++ 3.1 environment."
          )
        ],
        open: %{
          lines: ["RHIDE"],
          note: dgettext("dos", "An About box appears first. Press Enter to close it.")
        },
        keys: [
          {"F10", dgettext("dos", "Open the menu bar")},
          {"F3", dgettext("dos", "Open a file")},
          {"F2", dgettext("dos", "Save the file")},
          {"Alt+F9", dgettext("dos", "Compile the current file")},
          {"F9", dgettext("dos", "Make the program")},
          {"Ctrl+F9", dgettext("dos", "Compile, link and run the program")},
          {"Alt+F5", dgettext("dos", "Show the program's screen; any key comes back")},
          {"F5", dgettext("dos", "Zoom a window")},
          {"F6", dgettext("dos", "Go to the next window")},
          {"F1", dgettext("dos", "Help")},
          {"Alt+X", dgettext("dos", "Exit RHIDE")}
        ],
        quit: %{
          key: "Alt+X",
          action: dgettext("dos", "Exit to the prompt (it asks to save unsaved files)")
        },
        tips: [
          dgettext(
            "dos",
            "With no project, RHIDE names the program after the one open source file, for example hello.c makes hello.exe."
          ),
          dgettext(
            "dos",
            "In a project window, press Ins to add a file such as hello.c, then Enter on it to edit it."
          ),
          dgettext(
            "dos",
            "The Open dialog lists *.cc files at first. Type *.c in the name line to see C files."
          ),
          dgettext(
            "dos",
            "After a run, a box shows the program's exit code. Close it with Enter, then press Alt+F5 to see the output."
          ),
          dgettext(
            "dos",
            "If Ctrl+F9 builds the program but does not run it, press Ctrl+F9 again: with nothing left to build, it runs."
          ),
          dgettext(
            "dos",
            "After Alt+X, RHIDE's menu bar and status line stay on the screen. Type CLS to clear it."
          ),
          dgettext(
            "dos",
            "Ctrl+C or Ctrl+Break stops a running compiler or program, not RHIDE itself."
          )
        ],
        license: "GNU General Public License"
      },
      %{
        id: "fpc",
        command: "FPC HELLO.PAS",
        name: "Free Pascal compiler",
        tagline: dgettext("dos", "Turns a Pascal program into a DOS program"),
        about: [
          dgettext(
            "dos",
            "FPC is the Free Pascal compiler. You write a program in the Pascal language in a text file, and FPC turns it into a program you can run. Its language is almost compatible with Turbo Pascal 7.0 and with Delphi."
          ),
          dgettext(
            "dos",
            "Florian Klaempfl started the project in 1993, under the name FPK-Pascal. It was released on the Internet in 1996, and version 1.0 came in 2000. This PC has version 3.2.2."
          )
        ],
        open: %{
          lines: ["FPC HELLO.PAS", "HELLO"],
          note: dgettext("dos", "First write HELLO.PAS, for example with EDIT HELLO.PAS.")
        },
        keys: [
          {"EDIT HELLO.PAS", dgettext("dos", "Write or change the source file")},
          {"FPC HELLO.PAS", dgettext("dos", "Compile it into HELLO.EXE")},
          {"HELLO", dgettext("dos", "Run the program you made")},
          {"FPC -oNAME.EXE HELLO.PAS", dgettext("dos", "Choose the name of the program file")},
          {"FP", dgettext("dos", "Open the full-screen Free Pascal IDE instead")}
        ],
        quit: %{
          key: nil,
          action: dgettext("dos", "Returns to the prompt by itself")
        },
        tips: [
          dgettext("dos", "A first program: program Hello; begin WriteLn('Hello'); end."),
          dgettext(
            "dos",
            "If there is a mistake, FPC prints the line and column. Fix it and compile again."
          ),
          dgettext(
            "dos",
            "The compiler and its IDE use the same language. FP is easier for longer programs."
          ),
          dgettext(
            "dos",
            "Nothing is saved when the PC restarts, so keep a copy of code you want to keep."
          )
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "gcc",
        command: "GCC -o hello.exe hello.c",
        name: "GCC (C and C++, DJGPP)",
        tagline: dgettext("dos", "The GNU C and C++ compiler for DOS"),
        about: [
          dgettext(
            "dos",
            "GCC turns programs written in C into programs you can run on this PC. Its partner GPP does the same for C++. The programs it makes are 32-bit protected-mode programs that look like normal DOS programs."
          ),
          dgettext(
            "dos",
            "This is DJGPP, a port of the GNU tools to DOS started by DJ Delorie; the DJ in the name comes from him. A group of volunteers maintains it. This PC has GCC 4.7.1."
          )
        ],
        open: %{
          lines: ["GCC -o hello.exe hello.c", "hello"],
          note:
            dgettext(
              "dos",
              "First write hello.c, for example with EDIT hello.c. Keep .c in small letters: GCC reads a name ending in a capital .C as C++."
            )
        },
        keys: [
          {"EDIT hello.c", dgettext("dos", "Write or change the source file")},
          {"GCC -o hello.exe hello.c", dgettext("dos", "Compile a C program")},
          {"hello", dgettext("dos", "Run the program you made")},
          {"GPP -o hello.exe hello.cpp", dgettext("dos", "Compile a C++ program")},
          {"GCC hello.c -o hello.exe -lm",
           dgettext("dos", "Add the math library (always at the end)")},
          {"RHIDE", dgettext("dos", "Open the full-screen RHIDE editor instead")}
        ],
        quit: %{
          key: nil,
          action: dgettext("dos", "Returns to the prompt by itself")
        },
        tips: [
          dgettext(
            "dos",
            "A first program: #include <stdio.h> int main(void) { printf(\"Hello\\n\"); return 0; }"
          ),
          dgettext("dos", "Use -o to name the program file, and end the name with .EXE."),
          dgettext(
            "dos",
            "Put -lm at the end of the line when your program uses math functions like sin or sqrt."
          ),
          dgettext(
            "dos",
            "Nothing is saved when the PC restarts, so keep a copy of code you want to keep."
          )
        ],
        license: "GNU General Public License"
      },
      %{
        id: "gwbasic",
        command: "GWBASIC",
        name: "GW-BASIC",
        tagline: dgettext("dos", "The BASIC that came with the PCs of the 1980s"),
        about: [
          dgettext(
            "dos",
            "GW-BASIC is the BASIC that millions of people met first on an IBM-compatible PC. You type numbered lines like 10 PRINT \"HELLO\", then RUN them. It draws with SCREEN, LINE and CIRCLE, plays tunes with PLAY and SOUND, and many books and magazines printed games for it."
          ),
          dgettext(
            "dos",
            "Microsoft shipped GW-BASIC with MS-DOS from 1983 and released its source code under the MIT License in 2020. This copy is built from that source by TK Chia."
          )
        ],
        open: %{
          lines: ["GWBASIC"],
          note: dgettext("dos", "It shows Ok when it is ready for your program.")
        },
        keys: [
          {"F1", dgettext("dos", "LIST: show your program")},
          {"F2", dgettext("dos", "RUN: start your program")},
          {"Ctrl+Shift+B", dgettext("dos", "Stop a running program (the Ctrl+Break of this PC)")},
          {"NEW", dgettext("dos", "Erase the program in memory")},
          {"SYSTEM", dgettext("dos", "Leave GW-BASIC")}
        ],
        quit: %{
          key: "SYSTEM ⏎",
          action: dgettext("dos", "Type SYSTEM and press Enter")
        },
        tips: [
          dgettext(
            "dos",
            "Try 10 PRINT \"HELLO\" then 20 GOTO 10, then RUN. Ctrl+Shift+B stops it."
          ),
          dgettext("dos", "SCREEN 1 then CIRCLE (160,100),50 draws a circle."),
          dgettext("dos", "PLAY \"CDEFGAB\" plays a scale on the PC speaker."),
          dgettext("dos", "Number your lines by tens, so you can add lines between them later.")
        ],
        license: "MIT License (Microsoft)"
      },
      %{
        id: "fbc",
        command: "FBC HELLO.BAS",
        name: "FreeBASIC",
        tagline: dgettext("dos", "A BASIC compiler that makes DOS programs"),
        about: [
          dgettext(
            "dos",
            "FreeBASIC turns programs written in BASIC into programs you can run. You write the code in a text file, compile it with FBC, and get an .EXE file. With the -lang option it can follow other dialects of the language."
          ),
          dgettext(
            "dos",
            "Andre Victor T. Vicentini founded the project in 2004 and led it until 2010. A team of developers keeps it going, and Daniel Verkamp made the DOS port. This PC has version 1.10.1."
          )
        ],
        open: %{
          lines: ["FBC HELLO.BAS", "HELLO"],
          note: dgettext("dos", "First write HELLO.BAS, for example with EDIT HELLO.BAS.")
        },
        keys: [
          {"EDIT HELLO.BAS", dgettext("dos", "Write or change the source file")},
          {"FBC HELLO.BAS", dgettext("dos", "Compile it into HELLO.EXE")},
          {"HELLO", dgettext("dos", "Run the program you made")},
          {"FBC -lang qb HELLO.BAS", dgettext("dos", "Compile using the qb dialect")},
          {"CD C:\\DEVEL\\FBC\\EXAMPLES", dgettext("dos", "Go to the example programs")}
        ],
        quit: %{
          key: nil,
          action: dgettext("dos", "Returns to the prompt by itself")
        },
        tips: [
          dgettext("dos", "A first program is one line: PRINT \"Hello\""),
          dgettext("dos", "FBC is only a compiler. Write your code in an editor such as EDIT."),
          dgettext(
            "dos",
            "The examples folder has many small programs. Copy one and compile it to learn."
          ),
          dgettext(
            "dos",
            "Nothing is saved when the PC restarts, so keep a copy of code you want to keep."
          )
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "bwbasic",
        command: "BWBASIC",
        name: "Bywater BASIC",
        tagline: dgettext("dos", "A classic BASIC you type in line by line"),
        about: [
          dgettext(
            "dos",
            "Bywater BASIC is an interpreter: you type BASIC lines and it runs them right away. Give a line a number to store it in a program, then type RUN. You can list, save and load programs, as on early home computers."
          ),
          dgettext(
            "dos",
            "Ted A. Campbell released version 2.10 in 1993. Jon B. Volkoff, Paul Edwards and Howard Wulf extended it later. It follows the ANSI Minimal BASIC standard and can imitate many classic BASIC dialects."
          )
        ],
        open: %{
          lines: ["BWBASIC"],
          note:
            dgettext(
              "dos",
              "Add a file name, as in BWBASIC PROG.BAS, to run a program and return to the prompt."
            )
        },
        keys: [
          {"Enter", dgettext("dos", "Run a line, or store it if it starts with a number")},
          {"RUN", dgettext("dos", "Run the program in memory")},
          {"LIST", dgettext("dos", "Show the program lines")},
          {"NEW", dgettext("dos", "Delete the program in memory")},
          {"SAVE \"PROG.BAS\"", dgettext("dos", "Save the program as a text file")},
          {"LOAD \"PROG.BAS\"", dgettext("dos", "Load a program from a file")},
          {"HELP PRINT", dgettext("dos", "Show help for a command or function")},
          {"SYSTEM", dgettext("dos", "Exit to the prompt")}
        ],
        quit: %{
          key: "SYSTEM",
          action: dgettext("dos", "Type SYSTEM (or QUIT) and press Enter")
        },
        tips: [
          dgettext("dos", "Try: 10 FOR I = 1 TO 5, then 20 PRINT I, then 30 NEXT I, then RUN."),
          dgettext(
            "dos",
            "Line numbers are optional in files, but they make editing at the prompt easy."
          ),
          dgettext("dos", "Commands are not case sensitive: run and RUN are the same."),
          dgettext("dos", "Programs are plain text files, so you can also write them with EDIT.")
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "bcc",
        command: "BCC -Md -o hello.com hello.c",
        name: "Bruce's C Compiler",
        tagline: dgettext("dos", "A small C compiler for classic 8086 programs"),
        about: [
          dgettext(
            "dos",
            "BCC is a simple C compiler that makes small programs for the 8086, the processor of the first IBM PCs. It understands the older K&R style of C. With the -Md option it makes DOS .COM files."
          ),
          dgettext(
            "dos",
            "Bruce Evans wrote it, and Robert de Bath packaged it for DOS. It can also make programs for Linux-86. This PC has version 0.16.10a."
          )
        ],
        open: %{
          lines: ["BCC -Md -o hello.com hello.c", "hello"],
          note: dgettext("dos", "BCC wants its file names in small letters, as here.")
        },
        keys: [
          {"EDIT hello.c", dgettext("dos", "Write or change the source file")},
          {"BCC -Md -o hello.com hello.c", dgettext("dos", "Compile into a DOS .COM program")},
          {"hello", dgettext("dos", "Run the program you made")},
          {"BCC -ansi -Md -o hello.com hello.c", dgettext("dos", "Accept some ANSI C")},
          {"BCC -E hello.c", dgettext("dos", "Show the source after the preprocessor")}
        ],
        quit: %{
          key: nil,
          action: dgettext("dos", "Returns to the prompt by itself")
        },
        tips: [
          dgettext("dos", "A first program: main() { printf(\"Hello\\n\"); }"),
          dgettext("dos", "It is not a full ANSI C compiler. Keep the code simple."),
          dgettext("dos", "A .COM file must stay under 63 KB, or DOS will not run it."),
          dgettext("dos", "For bigger or modern C programs, use GCC instead.")
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "logo",
        command: "LOGO",
        name: "Berkeley Logo",
        tagline:
          dgettext("dos", "Teach the turtle to draw: the language of school computer rooms"),
        about: [
          dgettext(
            "dos",
            "Logo is the language where you steer a turtle with commands like FORWARD 100 and RIGHT 90, and it draws as it goes. With REPEAT and your own procedures, squares become stars and spirals, and schools all over the world, Brazil included, taught children programming with it."
          ),
          dgettext(
            "dos",
            "Seymour Papert, Wally Feurzeig and Cynthia Solomon created Logo in 1967. Brian Harvey wrote Berkeley Logo at the University of California for his books on computer science, and released it under the GNU GPL."
          )
        ],
        open: %{
          lines: ["LOGO"],
          note: dgettext("dos", "It shows a question mark when it is ready for a command.")
        },
        keys: [
          {"FD 50", dgettext("dos", "Move the turtle forward 50 steps")},
          {"RT 90", dgettext("dos", "Turn right 90 degrees (LT turns left)")},
          {"REPEAT 4 [...]", dgettext("dos", "Repeat the commands in brackets")},
          {"PU / PD", dgettext("dos", "Lift the pen or put it down")},
          {"CS", dgettext("dos", "Clear the screen and bring the turtle home")},
          {"BYE", dgettext("dos", "Leave Logo")}
        ],
        quit: %{
          key: "BYE ⏎",
          action: dgettext("dos", "Type BYE and press Enter")
        },
        tips: [
          dgettext(
            "dos",
            "Try REPEAT 36 [RT 10 REPEAT 4 [FD 90 RT 90]] for a flower of squares."
          ),
          dgettext("dos", "TO SQUARE, then the commands, then END teaches Logo a new word."),
          dgettext("dos", "HELP lists every command, and HELP \"FD explains one."),
          dgettext("dos", "Nothing is saved when you close the tab, so copy what you write.")
        ],
        license: "GNU General Public License, Version 2"
      },
      %{
        id: "lua",
        command: "LUA",
        name: "Lua",
        tagline: dgettext("dos", "A small, fast scripting language"),
        about: [
          dgettext(
            "dos",
            "Lua is a light scripting language. Type LUA to get a prompt where each line you type runs at once, or give it a .LUA file to run a whole script. It has tables, functions and automatic memory management."
          ),
          dgettext(
            "dos",
            "A team at PUC-Rio, the Pontifical Catholic University of Rio de Janeiro in Brazil, develops Lua. Its authors are Roberto Ierusalimschy, Luiz Henrique de Figueiredo and Waldemar Celes. This DOS edition of Lua 5.5.1 was built with DJGPP by Alexander Walz."
          )
        ],
        open: %{
          lines: ["LUA"],
          note: dgettext("dos", "Add a file name, as in LUA HELLO.LUA, to run a script.")
        },
        keys: [
          {"Enter", dgettext("dos", "Run the line you typed")},
          {"print(\"Hello\")", dgettext("dos", "Show text on the screen")},
          {"2 + 3", dgettext("dos", "Type an expression to see its value")},
          {"dofile(\"HELLO.LUA\")", dgettext("dos", "Run a script file from the prompt")},
          {"os.exit()", dgettext("dos", "Exit to the prompt")}
        ],
        quit: %{
          key: "os.exit()",
          action: dgettext("dos", "Type os.exit() and press Enter")
        },
        tips: [
          dgettext(
            "dos",
            "If a line is not complete, Lua shows a second prompt and waits for the rest."
          ),
          dgettext(
            "dos",
            "Write longer scripts with EDIT HELLO.LUA, then run them with LUA HELLO.LUA."
          ),
          dgettext(
            "dos",
            "Lua is free software, used in many products and projects around the world."
          )
        ],
        license: "MIT license"
      },
      %{
        id: "euphoria",
        command: "EX HELLO.EX",
        name: "Euphoria",
        tagline: dgettext("dos", "A simple, fast language for DOS programs and games"),
        about: [
          dgettext(
            "dos",
            "Euphoria is an easy programming language. You write a program in a .EX file and run it with EX, with no compile step. It checks for errors as it runs and gives clear messages when something goes wrong."
          ),
          dgettext(
            "dos",
            "Rapid Deployment Software released version 1.0 in July 1993. On DOS it was used for many action games with Sound Blaster sound. This PC has version 3.2, which adds the Lib2 library by Shian Lee to Euphoria 3.1.1."
          )
        ],
        open: %{
          lines: ["EX HELLO.EX"],
          note: dgettext("dos", "First write HELLO.EX, for example with EDIT HELLO.EX.")
        },
        keys: [
          {"EDIT HELLO.EX", dgettext("dos", "Write or change the program")},
          {"EX HELLO.EX", dgettext("dos", "Run the program")},
          {"EX HELLO", dgettext("dos", "Run it; EX adds .EX for you")},
          {"CD C:\\DEVEL\\EUPHORIA\\DEMO", dgettext("dos", "Go to the demo programs")},
          {"EX ALLSORTS", dgettext("dos", "Run a demo that times sorting methods")}
        ],
        quit: %{
          key: nil,
          action: dgettext("dos", "Returns to the prompt by itself")
        },
        tips: [
          dgettext("dos", "A first program: puts(1, \"Hello\\n\")"),
          dgettext(
            "dos",
            "The name stands for End User Programming with Hierarchical Objects for Robust Interpreted Applications."
          ),
          dgettext(
            "dos",
            "Lists in Euphoria are called sequences. They grow and shrink by themselves."
          ),
          dgettext("dos", "The DEMO folder has small programs to read and run.")
        ],
        license: "Modified MIT License"
      },
      %{
        id: "rexx",
        command: "REXX HELLO.REX",
        name: "Regina REXX",
        tagline: dgettext("dos", "A scripting language designed to be easy to use"),
        about: [
          dgettext(
            "dos",
            "REXX is a scripting language made to be easy for people new to programming. You write a script in a text file and run it with REXX. The SAY command shows text on the screen."
          ),
          dgettext(
            "dos",
            "Regina is a free REXX interpreter by Anders Christensen. Mark Hessling has maintained it since 1993. This PC has version 3.97."
          )
        ],
        open: %{
          lines: ["REXX HELLO.REX"],
          note: dgettext("dos", "First write HELLO.REX, for example with EDIT HELLO.REX.")
        },
        keys: [
          {"EDIT HELLO.REX", dgettext("dos", "Write or change the script")},
          {"REXX HELLO.REX", dgettext("dos", "Run the script")},
          {"say \"Hello\"", dgettext("dos", "In a script: show text")},
          {"SET REGINA_LANG=DE",
           dgettext("dos", "Show error messages in another language (see tips)")}
        ],
        quit: %{
          key: nil,
          action: dgettext("dos", "Returns to the prompt by itself")
        },
        tips: [
          dgettext("dos", "A first script is one line: say \"Hello\""),
          dgettext(
            "dos",
            "For error messages in your language, also type SET REGINA_LANG_DIR=C:\\DEVEL\\REGINA. The languages are DE, EN, ES, NO, PL, PT, SV and TR."
          )
        ],
        license: "GNU Library General Public License, Version 2"
      },
      %{
        id: "sqlite",
        command: "SQLITE3",
        name: "SQLite",
        tagline: dgettext("dos", "A database you query with SQL at a prompt"),
        about: [
          dgettext(
            "dos",
            "SQLite is a database in a single file. SQLITE3 gives you a prompt where you type SQL commands to create tables, add rows and ask questions about your data. Commands that start with a dot control the program itself."
          ),
          dgettext(
            "dos",
            "The SQLite project started in May 2000. Its source code is in the public domain, and it is the most widely deployed database in the world. This PC has version 3.46.1."
          )
        ],
        open: %{
          lines: ["SQLITE3"],
          note:
            dgettext(
              "dos",
              "Add a file name, as in SQLITE3 MY.DB, to open or create a database file."
            )
        },
        keys: [
          {"Enter", dgettext("dos", "Run the command; SQL must end with ;")},
          {".help", dgettext("dos", "List the dot commands")},
          {".tables", dgettext("dos", "List the tables")},
          {".schema", dgettext("dos", "Show how the tables are made")},
          {".open MY.DB", dgettext("dos", "Open or create a database file")},
          {".save MY.DB", dgettext("dos", "Save the database in memory to a file")},
          {".quit", dgettext("dos", "Exit to the prompt")}
        ],
        quit: %{
          key: ".quit",
          action: dgettext("dos", "Type .quit and press Enter")
        },
        tips: [
          dgettext(
            "dos",
            "End every SQL command with a semicolon. Without it, SQLite waits for more text."
          ),
          dgettext(
            "dos",
            "Try: CREATE TABLE t(name); INSERT INTO t VALUES('Ann'); SELECT * FROM t;"
          ),
          dgettext(
            "dos",
            "Started with no file name, the database lives only in memory and is gone when you quit."
          ),
          dgettext("dos", ".save overwrites a file with the same name without asking.")
        ],
        license: "Public Domain"
      },
      %{
        id: "nasm",
        command: "NASM -f bin -o HELLO.COM HELLO.ASM",
        name: "NASM",
        tagline: dgettext("dos", "The Netwide Assembler for x86 machine code"),
        about: [
          dgettext(
            "dos",
            "NASM is an assembler: it turns assembly language, the processor's own instructions written as text, into a program. With the bin format it makes small DOS .COM files directly. It can also make many other kinds of output files."
          ),
          dgettext(
            "dos",
            "NASM has been developed since 1996 by the NASM authors, with Peter Anvin as maintainer. Its syntax is simple and close to the Intel manuals. This PC has version 3.02."
          )
        ],
        open: %{
          lines: ["NASM -f bin -o HELLO.COM HELLO.ASM", "HELLO"],
          note: dgettext("dos", "First write HELLO.ASM, for example with EDIT HELLO.ASM.")
        },
        keys: [
          {"EDIT HELLO.ASM", dgettext("dos", "Write or change the source file")},
          {"NASM -f bin -o HELLO.COM HELLO.ASM", dgettext("dos", "Assemble into a .COM program")},
          {"HELLO", dgettext("dos", "Run the program you made")},
          {"NASM -h", dgettext("dos", "Show the options")}
        ],
        quit: %{
          key: nil,
          action: dgettext("dos", "Returns to the prompt by itself")
        },
        tips: [
          dgettext(
            "dos",
            "A .COM program starts at address 100h, so begin the source with org 100h."
          ),
          dgettext(
            "dos",
            "To print text, put the address in DX, 9 in AH, and call int 21h. End the text with $."
          ),
          dgettext("dos", "End the program with mov ax, 4C00h and int 21h to return to DOS."),
          dgettext(
            "dos",
            "Without -o, the bin format names the output after the source with no extension."
          )
        ],
        license: "Simplified (2-Clause) BSD License"
      },
      %{
        id: "fasm",
        command: "FASM HELLO.ASM HELLO.COM",
        name: "flat assembler",
        tagline: dgettext("dos", "A fast x86 assembler that builds itself"),
        about: [
          dgettext(
            "dos",
            "The flat assembler, or FASM, turns assembly language into a program. With no format line in the source it writes a flat binary file, which is what a DOS .COM program is. It makes several passes to keep the machine code small."
          ),
          dgettext(
            "dos",
            "Tomasz Grysztar wrote it. FASM is written in its own language and assembles itself, and its full source code is included. It runs on DOS, Windows and Linux."
          )
        ],
        open: %{
          lines: ["FASM HELLO.ASM HELLO.COM", "HELLO"],
          note: dgettext("dos", "First write HELLO.ASM, for example with EDIT HELLO.ASM.")
        },
        keys: [
          {"EDIT HELLO.ASM", dgettext("dos", "Write or change the source file")},
          {"FASM HELLO.ASM HELLO.COM", dgettext("dos", "Assemble into HELLO.COM")},
          {"HELLO", dgettext("dos", "Run the program you made")},
          {"FASM HELLO.ASM", dgettext("dos", "Assemble and let FASM choose the output name")}
        ],
        quit: %{
          key: nil,
          action: dgettext("dos", "Returns to the prompt by itself")
        },
        tips: [
          dgettext(
            "dos",
            "A .COM program starts at address 100h, so begin the source with org 100h."
          ),
          dgettext(
            "dos",
            "FASM has no options that change the output. The source file decides the format."
          ),
          dgettext("dos", "Code is 16-bit by default. Use use32 for 32-bit code."),
          dgettext("dos", "End the program with mov ax, 4C00h and int 21h to return to DOS.")
        ],
        license: "Modified (2-Clause) BSD License"
      },
      %{
        id: "jwasm",
        command: "JWASM -bin -FoHELLO.COM HELLO.ASM",
        name: "JWasm",
        tagline: dgettext("dos", "An assembler that reads MASM-style source"),
        about: [
          dgettext(
            "dos",
            "JWasm is an assembler that understands the MASM style of assembly language. You write the code in a text file, and JWasm turns it into an object file or, with -bin, straight into a .COM program. It supports 16-, 32- and 64-bit code."
          ),
          dgettext(
            "dos",
            "Andreas Grech, known as Japheth, wrote it. JWasm has its roots in Wasm, the assembler of Open Watcom. This PC runs JWASMR, the version that works in plain real mode, at version 2.18."
          )
        ],
        open: %{
          lines: ["JWASM -bin -FoHELLO.COM HELLO.ASM", "HELLO"],
          note: dgettext("dos", "First write HELLO.ASM, for example with EDIT HELLO.ASM.")
        },
        keys: [
          {"EDIT HELLO.ASM", dgettext("dos", "Write or change the source file")},
          {"JWASM -bin -FoHELLO.COM HELLO.ASM", dgettext("dos", "Assemble into HELLO.COM")},
          {"HELLO", dgettext("dos", "Run the program you made")},
          {"JWASM -h", dgettext("dos", "Show the options")}
        ],
        quit: %{
          key: nil,
          action: dgettext("dos", "Returns to the prompt by itself")
        },
        tips: [
          dgettext("dos", "With only -bin, the output is HELLO.BIN. Use -Fo to name it .COM."),
          dgettext(
            "dos",
            "Start a .COM source with .model tiny, .code and org 100h, and end it with end start."
          ),
          dgettext("dos", "End the program with mov ax, 4C00h and int 21h to return to DOS."),
          dgettext("dos", "Without -bin, JWasm makes an .OBJ file for a linker.")
        ],
        license: "Sybase Open Watcom Public License, Version 1.0"
      },
      %{
        id: "tinyasm",
        command: "TINYASM -f bin HELLO.ASM -o HELLO.COM",
        name: "TinyASM",
        tagline: dgettext("dos", "A tiny 8086 assembler with NASM-style syntax"),
        about: [
          dgettext(
            "dos",
            "TinyASM is a small assembler for 8086 and 8088 programs. It reads the same syntax as NASM for the features it has, and it can make .COM programs. It is small enough to run on an original PC XT."
          ),
          dgettext(
            "dos",
            "Oscar Toledo G. wrote it in 2019, in three days, so people could assemble his boot sector games on real PC XT machines. NASM does not run on those old processors."
          )
        ],
        open: %{
          lines: ["TINYASM -f bin HELLO.ASM -o HELLO.COM", "HELLO"],
          note: dgettext("dos", "First write HELLO.ASM, for example with EDIT HELLO.ASM.")
        },
        keys: [
          {"EDIT HELLO.ASM", dgettext("dos", "Write or change the source file")},
          {"TINYASM -f bin HELLO.ASM -o HELLO.COM", dgettext("dos", "Assemble into HELLO.COM")},
          {"HELLO", dgettext("dos", "Run the program you made")},
          {"-l HELLO.LST", dgettext("dos", "Add to the line to write a listing file")},
          {"-dNAME", dgettext("dos", "Add to the line to define a label")}
        ],
        quit: %{
          key: nil,
          action: dgettext("dos", "Returns to the prompt by itself")
        },
        tips: [
          dgettext(
            "dos",
            "A .COM program starts at address 0x100, so begin the source with org 0x100. Write hexadecimal numbers as 0x21, not 21h."
          ),
          dgettext(
            "dos",
            "Put text in double quotes, as in msg: db \"Hello\", 13, 10, \"$\"."
          ),
          dgettext("dos", "Only 8086 instructions and a few directives are supported."),
          dgettext(
            "dos",
            "Long jumps are not added for you. If a short jump is too far, rewrite it."
          ),
          dgettext(
            "dos",
            "The TEST folder has the sources of boot sector games such as INVADERS.ASM and ROGUE.ASM."
          )
        ],
        license: "Simplified (2-Clause) BSD License"
      }
    ]
  end
end
